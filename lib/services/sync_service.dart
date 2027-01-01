import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/app_database.dart';
import 'export_import_service.dart';
import 'heart_sync.dart';
import 'photo_store.dart';
import '../providers/settings_provider.dart' show AppSettings;

enum SyncStatus { idle, syncing, error }

/// 가족 코드로 묶인 Firestore 문서 하나를 통해 실시간으로 데이터를 주고받는다.
/// 기존 파일 Export/Import의 id+updatedAt 스마트 병합 로직을 그대로 재사용하고,
/// 전송 수단만 "카톡으로 보낸 파일"에서 "Firestore 문서"로 바꾼 것.
///
/// - 로컬 변경: drift의 tableUpdates() 스트림을 구독해 자동으로 업로드(디바운스).
/// - 원격 변경: Firestore 문서 snapshots()를 구독해 자동으로 병합.
/// - 내용이 바뀌지 않았으면 업로드/병합을 생략해 자기 자신이 올린 변경을 다시
///   받아 무한 반복하는 것을 막는다(신호값 비교).
class FamilySyncService implements PhotoCloud {
  final AppDatabase db;
  final ExportImportService _io = const ExportImportService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  StreamSubscription? _localSub;
  StreamSubscription? _remoteSub;
  Timer? _pushDebounce;
  String? _lastSignature;
  String? _familyCode;
  String _editedBy = '';

  final _statusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get statusStream => _statusController.stream;
  DateTime? lastSyncedAt;

  /// 부모 암호(해시)를 가족 문서에 실어 다른 기기에도 전파하기 위한 연결고리.
  /// - readPasscode: 이 기기가 아는 부모 암호를 (hash, salt)로 반환(없으면 null).
  /// - onRemotePasscode: 원격 문서에서 받은 부모 암호를 이 기기에 반영.
  (String hash, String salt)? Function()? readPasscode;
  Future<void> Function(String hash, String salt)? onRemotePasscode;

  /// 하트 동기화 범위. 부모 폰은 (false, null) = 모든 아이.
  /// 아이 폰은 (true, 자기 아이 id). 아직 아이를 안 골랐으면 (true, null) = 하트 동기화 안 함.
  ({bool isChild, String? childId}) Function()? readHeartScope;

  /// 하트가 이어졌을 때(못 보낸 사진을 마저 보낸다)
  void Function()? onHeartReady;

  // ----- 하트(아이별·월별 문서) -----
  StreamSubscription? _heartSub;
  StreamSubscription? _heartOnSub;

  /// 하트를 켠 아이가 있는지. 아무도 안 켰으면 하트 문서는 읽지도 쓰지도 않는다
  /// (Firestore 규칙을 아직 안 바꿨어도 지금 쓰는 폰에 오류가 뜨지 않게).
  bool _heartOn = false;
  bool _heartFailed = false;

  /// 원격 문서마다 들어 있는 줄들의 시각(HeartSync.versions).
  final Map<String, Map<String, DateTime>> _heartRemote = {};

  /// 받기와 올리기가 겹치지 않게 한 줄로 세운다. 구독을 다시 잡으면 [_heartGen]이 올라가
  /// 예전 구독에서 밀려 온 일은 버린다.
  Future<void> _heartQueue = Future.value();
  int _heartGen = 0;

  /// 첫 원격 목록을 받기 전에는 하트를 올리지 않는다. 안 그러면 이 폰이 가진 일부만으로
  /// 원격 문서를 덮어써서, 다른 폰이 다시 올릴 때까지 그 줄들이 원격에서 빠져 보인다.
  bool _heartReady = false;

  FamilySyncService(this.db);

  String? get familyCode => _familyCode;
  bool get isActive => _familyCode != null;

  /// 용돈은 되는데 하트 기록만 막힌 상태(보통 Firestore 규칙)
  bool get heartFailed => _heartFailed;

  Future<void> _ensureSignedIn() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  String _generateCode() {
    // 0/O, 1/I/L처럼 헷갈리는 문자는 제외
    const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    return List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  /// 새 가족 코드를 발급하고 지금 데이터를 초기 업로드한다.
  Future<String> createFamily(String editedBy) async {
    await _ensureSignedIn();
    _editedBy = editedBy;
    String code;
    while (true) {
      code = _generateCode();
      final snap = await _firestore.collection('families').doc(code).get();
      if (!snap.exists) break;
    }
    _familyCode = code;
    await db.reconcileToSingleChild(editedBy);
    await _pushNow(force: true);
    _startListening();
    return code;
  }

  /// 상대가 발급한 코드로 참여. 존재하지 않는 코드면 예외.
  /// 가족이 이미 쓰던 아이 가운데 화면에 보여 줄 아이의 id를 돌려준다.
  Future<String?> joinFamily(String code, String editedBy) async {
    await _ensureSignedIn();
    final upper = code.trim().toUpperCase();
    final snap = await _firestore.collection('families').doc(upper).get();
    if (!snap.exists) {
      throw Exception('존재하지 않는 코드예요. 상대방에게 코드를 다시 확인해주세요.');
    }
    _editedBy = editedBy;
    _familyCode = upper;
    final family = childIdsIn(snap.data());
    await _applyRemote(snap.data(), family: family);
    // 이 기기가 온보딩 때 만든 "내 아이" 프로필과, 방금 받아온 상대방의 프로필이
    // 서로 다른 id로 공존하게 된다. 데이터가 없는 쪽(보통 방금 참여한 이 기기)을
    // 정리해 하나로 합치지 않으면 화면이 빈 프로필을 계속 보여준다.
    final primary = await db.reconcileToSingleChild(editedBy, family: family);
    await _pushNow(force: true);
    _startListening();
    return primary;
  }

  /// 가족 문서에 들어 있는(지워지지 않은) 아이들
  static Set<String> childIdsIn(Map<String, dynamic>? doc) {
    final data = doc?['data'];
    final kids = data is Map ? data['children'] : null;
    return {
      if (kids is List)
        for (final k in kids)
          if (k is Map && k['id'] is String && k['deletedAt'] == null) k['id'] as String,
    };
  }

  /// 앱을 다시 켰을 때, 이미 저장된 코드로 조용히 재연결. 안 되면 스스로 다시 해 본다.
  Future<void> resume(String code, String editedBy) async {
    _editedBy = editedBy;
    _familyCode = code;
    await reconnect();
  }

  Timer? _retry;
  bool _connecting = false;

  /// 끊긴 연결을 다시 잡는다. 잘 되고 있으면 아무것도 하지 않는다.
  /// 앱으로 돌아올 때와, 실패한 뒤 2~4분마다(무작위) 부른다.
  Future<void> reconnect() async {
    final code = _familyCode;
    if (code == null || _connecting) return;
    if (_remoteSub != null) {
      if (_heartFailed) restartHeart();
      return;
    }
    _connecting = true;
    _retry?.cancel();
    try {
      await _ensureSignedIn();
      if (_familyCode == code && _remoteSub == null) _startListening();
    } catch (_) {
      _lostConnection();
    } finally {
      _connecting = false;
    }
  }

  void _lostConnection() {
    _remoteSub?.cancel();
    _remoteSub = null;
    if (_familyCode == null || _statusController.isClosed) return;
    _statusController.add(SyncStatus.error);
    _retry?.cancel();
    _retry = Timer(Duration(seconds: 120 + Random().nextInt(121)), reconnect);
  }

  void _startListening() {
    _localSub?.cancel();
    _remoteSub?.cancel();
    _localSub = db.tableUpdates().listen((_) => _schedulePush());
    _remoteSub = _firestore
        .collection('families')
        .doc(_familyCode)
        .snapshots()
        .listen((snap) => _applyRemote(snap.data()), onError: (_) => _lostConnection());
    _heartOnSub?.cancel();
    _heartOnSub = db
        .watchChildren()
        .map((kids) => kids.any((c) => c.heartEnabled))
        .distinct()
        .listen((on) {
      _heartOn = on;
      on ? _startHeart() : _stopHeart();
    });
  }

  ({bool isChild, String? childId}) get _heartScope =>
      heartScopeFor(_editedBy, readHeartScope?.call());

  /// 온보딩에서는 가족에 먼저 들어온 뒤 "아이 폰"으로 저장한다. 그 사이 설정만 믿으면
  /// 아이 폰이 부모로 보여 형제 하트까지 받는다. 들어올 때 쓴 역할이 아이면 아이로 본다.
  static ({bool isChild, String? childId}) heartScopeFor(
      String editedBy, ({bool isChild, String? childId})? fromSettings) {
    final s = fromSettings ?? (isChild: false, childId: null);
    if (s.isChild || editedBy != AppSettings.childRole) return s;
    return (isChild: true, childId: null);
  }

  /// 이 폰의 역할이나 "누구 폰인지"가 바뀌었을 때 하트 구독 범위를 다시 잡는다.
  void restartHeart({String? role}) {
    if (role != null) _editedBy = role;
    if (_familyCode != null && _heartOn) _startHeart();
  }

  void _stopHeart() {
    _heartSub?.cancel();
    _heartSub = null;
    _heartReady = false;
    _heartFailed = false;
    _heartRemote.clear();
    _heartGen++;
    _heartQueue = Future.value();
  }

  void _startHeart() {
    _stopHeart();
    final scope = _heartScope;
    if (scope.isChild && scope.childId == null) return;
    Query<Map<String, dynamic>> q = _heartDocs();
    if (scope.isChild) {
      // 아이 폰은 자기 문서와 가족 공통(소원 목록)만 받는다. 형제 기록은 내려오지 않는다.
      q = q.where('childId', whereIn: [scope.childId, HeartSync.familyScope]);
    } else {
      // 사진 문서는 볼 때 한 장씩 받는다([getPhoto]).
      q = q.where('month', isNotEqualTo: _photo);
    }
    final gen = _heartGen;
    // 메타데이터 변화도 받는다: 캐시 내용이 서버와 같으면 '서버 확인됨'은 메타데이터로만 온다.
    _heartSub = q.snapshots(includeMetadataChanges: true).listen(
      (snap) => _heartQueue = _heartQueue.then((_) => _applyHeartRemote(snap, gen)),
      onError: (_) {
        // 보통 Firestore 규칙이 heart 칸을 막은 경우. 돈 동기화는 계속된다.
        _heartFailed = true;
        _statusController.add(SyncStatus.error);
      },
    );
  }

  Future<void> _applyHeartRemote(QuerySnapshot<Map<String, dynamic>> snap, int gen) async {
    if (gen != _heartGen) return;
    try {
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.removed) continue;
        if (change.doc.metadata.hasPendingWrites) continue; // 내가 방금 올린 것의 반향
        final raw = change.doc.data()?['data'];
        if (raw is! Map) continue;
        final data = Map<String, dynamic>.from(raw);
        await HeartSync.applyBucket(db, data);
        if (gen != _heartGen) return;
        _heartRemote[change.doc.id] = HeartSync.versions(data);
      }
      // 폰에 저장된 옛 내용(캐시)만 보고 올리면 그 사이 다른 폰이 올린 줄을 덮어쓴다.
      // 서버 내용을 한 번 받은 뒤부터 올린다.
      if (snap.metadata.isFromCache && !_heartReady) return;
      if (!_heartReady) onHeartReady?.call();
      _heartReady = true;
      // 받은 문서에 이 폰의 줄이 빠져 있으면(두 폰이 같은 달을 동시에 올린 경우) 다시 올린다.
      // 합칠 것이 없으면 DB가 안 바뀌어 저절로는 올라가지 않으므로 여기서 꼭 확인한다.
      _schedulePush();
    } catch (_) {
      _statusController.add(SyncStatus.error);
    }
  }

  /// 원격보다 새로운 줄이 있는 하트 문서만 올린다.
  Future<void> _pushHeart(String code, int gen) async {
    if (!_heartOn || !_heartReady || gen != _heartGen) return;
    final scope = _heartScope;
    if (scope.isChild && scope.childId == null) return;
    final buckets =
        await HeartSync.buildBuckets(db, onlyChildId: scope.isChild ? scope.childId : null);
    var tooBig = false;
    for (final e in buckets.entries) {
      final data = e.value['data'] as Map<String, dynamic>;
      if (!HeartSync.needsUpload(data, _heartRemote[e.key])) continue;
      // 문서 하나는 1MiB까지. 한 달 치가 이걸 넘을 일은 거의 없지만 넘으면 올리지 않고 알린다.
      if (utf8.encode(jsonEncode(data)).length > 900 * 1024) {
        tooBig = true;
        continue;
      }
      await _firestore.collection('families').doc(code).collection('heart').doc(e.key).set({
        'childId': e.value['childId'],
        'month': e.value['month'],
        'data': data,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': _editedBy,
      });
      if (gen != _heartGen) return;
      _heartRemote[e.key] = HeartSync.versions(data);
    }
    if (tooBig) throw StateError('하트 문서가 너무 커요');
  }

  // ----- 붙인 사진: 한 장에 문서 하나(heart/ph_{이름}) -----
  // childId와 month가 'photo'라 기록을 받는 구독에는 걸리지 않고, 'data' 칸이 없어 옛 앱은 건너뛴다.
  static const _photo = 'photo';

  CollectionReference<Map<String, dynamic>> _heartDocs() =>
      _firestore.collection('families').doc(_familyCode).collection('heart');

  Future<DocumentReference<Map<String, dynamic>>> _photoDoc(String key) async {
    await _ensureSignedIn();
    if (_familyCode == null) throw StateError('아직 이어지지 않았어요');
    return _heartDocs().doc('ph_$key');
  }

  @override
  Future<void> sendPhoto(String key, Uint8List jpg) async => (await _photoDoc(
    key,
  )).set({'childId': _photo, 'month': _photo, 'jpg': Blob(jpg)});

  @override
  Future<Uint8List?> getPhoto(String key) async {
    final jpg = (await (await _photoDoc(key)).get()).data()?['jpg'];
    return jpg is Blob ? jpg.bytes : null;
  }

  @override
  Future<void> dropPhoto(String key) async => (await _photoDoc(key)).delete();

  void _schedulePush() {
    _pushDebounce?.cancel();
    _pushDebounce = Timer(const Duration(milliseconds: 1200), () => _pushNow());
  }

  /// 부모 암호를 방금 설정/변경했을 때 등, 데이터 외 변경을 즉시 전파하기 위한 공개 훅.
  Future<void> pushNow() => _pushNow(force: true);

  Future<void> _pushNow({bool force = false}) async {
    final code = _familyCode;
    if (code == null) return;
    _statusController.add(SyncStatus.syncing);
    // 돈 먼저, 하트는 그다음에 따로. 하트가 실패해도 용돈 동기화는 멈추지 않는다.
    var ok = true;
    try {
      await _pushFamily(code, force: force);
    } catch (_) {
      ok = false;
    }
    try {
      final gen = _heartGen;
      final job = _heartQueue.then((_) => _pushHeart(code, gen));
      _heartQueue = job.catchError((_) {});
      await job;
    } catch (_) {
      ok = false;
    }
    if (_statusController.isClosed) return;
    _statusController.add(ok && !_heartFailed ? SyncStatus.idle : SyncStatus.error);
  }

  Future<void> _pushFamily(String code, {required bool force}) async {
    // 하트는 가족 문서에 넣지 않는다(아이별·월별 문서로 따로 동기화 — [_pushHeart]).
    final data = await _io.serializeAll(db, _editedBy, includeHeart: false);
    // 자녀 기기는 자녀 설정(기본 용돈/지급 요일/보너스·이자 규칙 등)을 올리지 않는다.
    // 아이 폰의 오래된 값이 부모가 방금 바꾼 설정을 덮어쓰던 문제 방지.
    // (지출 내역·요청 등 나머지는 그대로 올라간다)
    if (_editedBy == AppSettings.childRole) data.remove('children');
    final signature = _signatureOf(data);
    final pass = readPasscode?.call();
    if (!force && signature == _lastSignature) return;
    await _firestore.collection('families').doc(code).set({
      'data': data,
      // 부모 암호(해시)를 아는 기기만 실어 보낸다. 모르면 필드를 건드리지 않아
      // (merge) 기존 암호를 지우지 않는다.
      if (pass != null) 'parentPasscode': {'hash': pass.$1, 'salt': pass.$2},
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': _editedBy,
    }, SetOptions(merge: true));
    _lastSignature = signature;
    lastSyncedAt = DateTime.now();
  }

  Future<void> _applyRemote(Map<String, dynamic>? doc, {Set<String> family = const {}}) async {
    if (doc == null) return;
    // 부모 암호는 데이터 변경과 무관하게 항상 먼저 반영(데이터 신호가 같아도 놓치지 않도록).
    final pass = doc['parentPasscode'];
    if (pass is Map && pass['hash'] is String && pass['salt'] is String) {
      await onRemotePasscode?.call(pass['hash'] as String, pass['salt'] as String);
    }
    final raw = doc['data'];
    if (raw is! Map) return;
    final map = Map<String, dynamic>.from(raw);
    final signature = _signatureOf(map);
    if (signature == _lastSignature) return; // 내가 방금 올린 것의 반향이면 무시
    try {
      _statusController.add(SyncStatus.syncing);
      final preview = await _io.previewImportData(map, db);
      await _io.applyImport(preview, db);
      // 매 원격 병합마다 중복 프로필 정리를 재확인한다(온보딩을 다시 하거나
      // 여러 기기가 거의 동시에 참여하는 경우에도 계속 하나로 수렴하도록).
      await db.reconcileToSingleChild(_editedBy, family: family);
      // 다른 폰(특히 예전 버전)이 만든 같은 날 용돈 일정이 들어왔으면 바로 하나로 정리한다.
      // 전에는 앱을 다시 켜거나 지급을 눌러야 정리돼서 그 사이 카드가 두 장 보였다.
      await db.tidySchedulesAfterSync(_editedBy);
      _lastSignature = signature;
      lastSyncedAt = DateTime.now();
      _statusController.add(SyncStatus.idle);
    } catch (_) {
      _statusController.add(SyncStatus.error);
    }
  }

  /// Map 키 순서를 정렬해 같은 내용이면 항상 같은 문자열이 되도록 한다.
  /// (Firestore를 거치면 map 키 순서가 보존된다는 보장이 없어, 방금 올린 데이터를
  /// 그대로 되받았을 때도 다른 신호값이 나와 불필요한 재처리를 하는 걸 막기 위함)
  dynamic _canonicalize(dynamic v) {
    if (v is Map) {
      final keys = v.keys.map((k) => k.toString()).toList()..sort();
      return {for (final k in keys) k: _canonicalize(v[k])};
    }
    if (v is List) return v.map(_canonicalize).toList();
    return v;
  }

  String _signatureOf(Map<String, dynamic> data) => jsonEncode(_canonicalize(data));

  /// 동기화 중단 (Firestore의 가족 데이터 자체는 지우지 않음. 로컬 연결만 끊음).
  Future<void> leaveFamily() async {
    await _localSub?.cancel();
    await _remoteSub?.cancel();
    await _heartOnSub?.cancel();
    _heartOnSub = null;
    _heartOn = false;
    _stopHeart();
    _pushDebounce?.cancel();
    _retry?.cancel();
    _localSub = null;
    _remoteSub = null;
    _familyCode = null;
    _lastSignature = null;
  }

  void dispose() {
    _localSub?.cancel();
    _remoteSub?.cancel();
    _heartOnSub?.cancel();
    _heartSub?.cancel();
    _pushDebounce?.cancel();
    _retry?.cancel();
    _statusController.close();
  }
}
