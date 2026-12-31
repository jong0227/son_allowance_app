import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/family_schedule.dart';
import '../demo.dart';
import '../practice.dart';
import 'settings_provider.dart';

/// 가족 시간표 앱의 문서. 이 앱은 **읽기만** 한다(쓰는 코드를 넣지 말 것).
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
final scheduleSampleProvider = Provider<bool>((ref) => kDemo || ref.watch(practiceProvider) != null);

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

/// '오늘' 화면에 일정 단추를 보여 줄지
final scheduleOnProvider = Provider<bool>(
  (ref) => ref.watch(scheduleSampleProvider) || ref.watch(scheduleCodeProvider) != null,
);

/// 아이마다의 시간표. 그 앱에서 고치면 바로 바뀌고, 인터넷이 끊기면 마지막으로 받은 것이 보인다.
final scheduleProvider = StreamProvider.autoDispose<List<ScheduleChild>>((ref) {
  if (ref.watch(scheduleSampleProvider)) return Stream.value(sampleSchedule);
  final code = ref.watch(scheduleCodeProvider);
  if (code == null) return Stream.value(const []);
  final out = StreamController<List<ScheduleChild>>();
  final subs = <StreamSubscription<Object?>>[];
  Docs? kids, versions;
  var closed = false;
  ref.onDispose(() {
    closed = true;
    for (final s in subs) {
      s.cancel();
    }
    out.close();
  });
  void fail(Object e, StackTrace s) {
    if (!closed) out.addError(e, s);
  }

  void emit() {
    final (k, v) = (kids, versions);
    if (!closed && k != null && v != null) out.add(readSchedule(k, v));
  }

  Docs docs(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) {...d.data(), 'id': d.id},
  ];
  _signIn().then((_) {
    if (closed) return;
    subs
      ..add(
        _family(code).collection('children').snapshots().listen((q) {
          kids = docs(q);
          emit();
        }, onError: fail),
      )
      ..add(
        _family(code).collection('versions').snapshots().listen((q) {
          versions = docs(q);
          emit();
        }, onError: fail),
      );
  }, onError: fail);
  return out.stream;
});

/// 지금 몇 시인지(자정부터 분). 1분마다 바뀐다.
final minuteProvider = StreamProvider.autoDispose<int>((ref) async* {
  int now() {
    final t = DateTime.now();
    return t.hour * 60 + t.minute;
  }

  yield now();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => now());
});
