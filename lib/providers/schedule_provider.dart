import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/schedule_sample.dart';
import '../demo.dart';
import '../practice.dart';
import 'settings_provider.dart';

/// 가족 시간표 앱의 문서. 이 앱은 읽기만 하고, 쓰는 것은 부모의 시간표 붙여넣기(`PasteWriter`) 하나뿐이다.
DocumentReference<Map<String, dynamic>> _family(String code) =>
    FirebaseFirestore.instance.collection('timetable_families').doc(code);

Future<void> _signIn() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) await auth.signInAnonymously();
}

/// 그런 가족 코드가 있는지
final scheduleLookupProvider = Provider<Future<bool> Function(String code)>(
  (_) => (code) async {
    await _signIn();
    // 끊긴 채로 두면 끝없이 기다리므로 시간을 정해 둔다.
    final doc = await _family(
      code,
    ).get(const GetOptions(source: Source.server)).timeout(const Duration(seconds: 15));
    return doc.exists;
  },
);

/// 예시만 보여 주는 때(부모 체험·시험용 앱)
final scheduleSampleProvider = Provider<bool>(
  (ref) => kDemo || ref.watch(practiceProvider) != null,
);

/// 가족 시간표 앱의 가족 코드. 폰마다 한 번 넣고 이 폰에만 둔다(동기화·내보내기 안 함).
class ScheduleCode extends Notifier<String?> {
  static const _pref = 'scheduleCode';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_pref);

  /// 연결했으면 true, 없는 코드면 false. 인터넷이 안 되면 예외를 던진다.
  Future<bool> connect(String raw) async {
    final code = raw.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) return false;
    if (!await ref.read(scheduleLookupProvider)(code)) return false;
    await ref.read(sharedPreferencesProvider).setString(_pref, code);
    state = code;
    return true;
  }

  Future<void> disconnect() async {
    await ref.read(sharedPreferencesProvider).remove(_pref);
    state = null;
  }
}

final scheduleCodeProvider = NotifierProvider<ScheduleCode, String?>(ScheduleCode.new);

/// 가족 시간표가 이 폰에 이어져 있는지
final scheduleOnProvider = Provider<bool>(
  (ref) => ref.watch(scheduleSampleProvider) || ref.watch(scheduleCodeProvider) != null,
);

/// 붙여넣기가 쓰는 저장소. 시험에서는 메모리로 바꾼다.
abstract class ScheduleStore {
  Future<int> schemaVersion();
  Future<Map<String, Map<String, dynamic>>> read(String collection);

  /// 준 칸만 바꾼다(없던 문서면 만든다)
  Future<void> merge(String collection, String id, Map<String, dynamic> fields);
  Future<void> remove(String collection, String id);
}

class _FirestoreSchedule implements ScheduleStore {
  _FirestoreSchedule(this._code);
  final String _code;

  @override
  Future<int> schemaVersion() async {
    await _signIn();
    final v = (await _family(_code).get()).data()?['schemaVersion'];
    return v is num ? v.toInt() : 0;
  }

  @override
  Future<Map<String, Map<String, dynamic>>> read(String collection) async {
    await _signIn();
    final q = await _family(_code).collection(collection).get();
    return {
      for (final d in q.docs) d.id: {...d.data(), 'id': d.id},
    };
  }

  /// 인터넷이 끊겨 있으면 서버의 답이 오지 않는다. 폰에는 이미 담겼고 이어지면 올라가므로 오래 기다리지 않는다.
  Future<void> _settle(Future<void> write) =>
      write.timeout(const Duration(seconds: 8), onTimeout: () {});

  @override
  Future<void> merge(String collection, String id, Map<String, dynamic> fields) =>
      _settle(_family(_code).collection(collection).doc(id).set(fields, SetOptions(merge: true)));

  @override
  Future<void> remove(String collection, String id) =>
      _settle(_family(_code).collection(collection).doc(id).delete());
}

final scheduleStoreProvider = Provider<ScheduleStore>(
  (ref) => _FirestoreSchedule(ref.watch(scheduleCodeProvider)!),
);

/// 가족 시간표 앱의 문서 묶음(children·versions·members·comments).
/// 그 앱에서 고치면 바로 바뀌고, 인터넷이 끊기면 마지막으로 받은 것이 보인다.
final scheduleDocsProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((
  ref,
  name,
) async* {
  if (ref.watch(scheduleSampleProvider)) {
    yield sampleSchedule[name] ?? const [];
    return;
  }
  final code = ref.watch(scheduleCodeProvider);
  if (code == null) {
    yield const [];
    return;
  }
  await _signIn();
  yield* _family(code)
      .collection(name)
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs) {...d.data(), 'id': d.id},
        ],
      );
});
