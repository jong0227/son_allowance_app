import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/heart_provider.dart' as heart;
import '../../providers/schedule_provider.dart';
import '../core/design/app_theme.dart';
import '../domain/models.dart';
import '../domain/timetable_logic.dart';

/// 가족 시간표 앱(family_timetable)의 `app/providers.dart`에서 **읽는 것만** 옮겼다.
/// 문서는 [scheduleDocsProvider]가 가져온다. 쓰는 것은 붙여넣기(`data/paste_writer.dart`) 하나뿐이다.

/// 모양이 이상한 문서 하나 때문에 목록 전체가 비지 않게 그 문서만 건너뛴다.
AsyncValue<List<T>> _all<T>(Ref ref, String collection, T Function(Map<String, dynamic>) read) =>
    ref.watch(scheduleDocsProvider(collection)).whenData((docs) {
      final out = <T>[];
      for (final d in docs) {
        try {
          out.add(read(d));
        } catch (_) {}
      }
      return out;
    });

final membersProvider = Provider<AsyncValue<List<Member>>>((ref) => _all(ref, 'members', Member.fromJson));

final childrenProvider = Provider<AsyncValue<List<Child>>>(
  (ref) => _all(
    ref,
    'children',
    Child.fromJson,
  ).whenData((l) => l.where((c) => !c.deleted).toList()..sort((a, b) => a.order.compareTo(b.order))),
);

final versionsProvider = Provider<AsyncValue<List<TimetableVersion>>>(
  (ref) => _all(
    ref,
    'versions',
    TimetableVersion.fromJson,
  ).whenData((l) => l.where((v) => !v.deleted).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
);

final commentsProvider = Provider<AsyncValue<List<Comment>>>(
  (ref) =>
      _all(ref, 'comments', Comment.fromJson).whenData((l) => l..sort((a, b) => a.createdAt.compareTo(b.createdAt))),
);

/// 일정 하나의 댓글(오래된 것부터)
final entryCommentsProvider = Provider.family<List<Comment>, String>(
  (ref, entryId) => (ref.watch(commentsProvider).valueOrNull ?? const []).where((c) => c.entryId == entryId).toList(),
);

/// 일정 id → 댓글 수
final commentCountsProvider = Provider<Map<String, int>>((ref) {
  final counts = <String, int>{};
  for (final c in ref.watch(commentsProvider).valueOrNull ?? const <Comment>[]) {
    counts[c.entryId] = (counts[c.entryId] ?? 0) + 1;
  }
  return counts;
});

/// 30초마다 지금 시각. 화면을 볼 때만 센다.
final clockProvider = StreamProvider.autoDispose<DateTime>(
  (_) => Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now()),
);

/// 오늘 날짜. 자정이 지나면 바뀐다.
final todayProvider = Provider<DateTime>((ref) => ref.watch(heart.todayProvider));

/// 자녀별 "오늘 쓰는 시간표". 방학 기간이면 방학 시간표, 아니면 고른 시간표([effectiveVersion]).
final currentVersionProvider = Provider.family<TimetableVersion?, String>((ref, childId) {
  final child = ref.watch(childProvider(childId));
  if (child == null) return null;
  return effectiveVersion(child, ref.watch(versionsProvider).valueOrNull ?? const [], ref.watch(todayProvider));
});

final versionProvider = Provider.family<TimetableVersion?, String>(
  (ref, id) => (ref.watch(versionsProvider).valueOrNull ?? const []).where((v) => v.id == id).firstOrNull,
);

final childProvider = Provider.family<Child?, String>(
  (ref, id) => (ref.watch(childrenProvider).valueOrNull ?? const []).where((c) => c.id == id).firstOrNull,
);

/// 새로 띄우는 화면에도 시간표 앱의 모양을 입힌다. 짧은 알림이 뒤의 화면에 겹쳐 뜨지 않게 자리를 따로 준다.
Route<T> timeRoute<T>(Widget page) => MaterialPageRoute<T>(
  builder: (_) => TimeLook(child: ScaffoldMessenger(child: page)),
);

/// 시간표 앱의 색과 글씨. 밝고 어두움은 Lifecraft를 따른다.
class TimeLook extends StatelessWidget {
  const TimeLook({super.key, required this.child});
  final Widget child;

  static final _light = buildLightTheme(), _dark = buildDarkTheme();

  @override
  Widget build(BuildContext context) =>
      Theme(data: Theme.of(context).brightness == Brightness.dark ? _dark : _light, child: child);
}
