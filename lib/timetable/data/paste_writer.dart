import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../providers/schedule_provider.dart';
import '../../providers/settings_provider.dart';
import '../domain/models.dart';
import '../domain/timetable_text.dart';

/// 시간표를 붙여넣어도 되는 폰인지. 부모만, 진짜 가족 시간표에 이어져 있을 때만.
final canPasteProvider = Provider<bool>(
  (ref) =>
      !ref.watch(scheduleSampleProvider) &&
      ref.watch(scheduleCodeProvider) != null &&
      !ref.watch(settingsProvider.select((s) => s.isChild)),
);

final pasteWriterProvider = Provider<PasteWriter>(
  (ref) => PasteWriter(ref.watch(scheduleStoreProvider), actorName: ref.watch(settingsProvider).deviceOwner ?? ''),
);

/// 가족 시간표에 **붙여넣기 하나만** 쓴다. 가족 시간표 앱의 `TimetableRepository.applyPaste`와
/// 같은 문서를 같은 차례로 쓰므로(수정 기록까지), 그 앱에서 되돌릴 수 있다.
class PasteWriter {
  const PasteWriter(this.store, {required this.actorName});
  final ScheduleStore store;
  final String actorName;

  /// 이 앱이 아는 저장 형식. 가족 시간표 앱의 `kSchemaVersion`과 같다.
  static const schema = 3;
  static const maxRevisions = 50;
  static String _id() => const Uuid().v4();

  Future<void> applyPaste(
    Child child,
    PastedTable table, {
    TimetableVersion? target,
    required String versionName,
    bool removeMissing = true,
    bool makeCurrent = false,
  }) async {
    final docs = await store.read('versions');
    if (await store.schemaVersion() > schema) {
      throw const PasteFormatError('가족 시간표 앱이 더 새 버전이에요. Lifecraft를 업데이트하거나 그 앱에서 붙여넣어 주세요.');
    }
    final now = DateTime.now();
    final stamp = now.toIso8601String();
    Future<void> current(String id) => store.merge('children', child.id, {'currentVersionId': id, 'updatedAt': stamp});

    if (target == null) {
      final v = TimetableVersion(
        id: _id(),
        childId: child.id,
        name: versionName,
        kind: VersionKind.parse(null, name: versionName),
        startDate: table.start,
        endDate: table.end,
        entries: [for (final e in table.entries) e.copyWith(id: _id())],
        createdAt: now,
        updatedAt: now,
      );
      await store.merge('versions', v.id, v.toJson());
      await _revision(v, '"$versionName" 만듦');
      if (makeCurrent) await current(v.id);
      return;
    }

    // 미리보기를 연 사이 다른 가족이 고쳤을 수 있어 지금 저장된 것에 다시 맞춘다.
    final latest = docs[target.id];
    final v = latest == null ? target : TimetableVersion.fromJson(latest);
    if (v.deleted) throw const PasteFormatError('그사이 지워진 시간표예요. 화면을 다시 열어 주세요.');
    final diff = diffPaste(v.entries, table.entries, removeMissing: removeMissing, newId: _id);
    if (!diff.isSame) {
      await store.merge('versions', v.id, {
        'entries': [for (final e in diff.result) e.toJson()],
        'updatedAt': stamp,
      });
      await _revision(v.copyWith(entries: diff.result), '붙여넣기: ${diff.summary}');
    }
    if (table.hasPeriod && (v.startDate != table.start || v.endDate != table.end)) {
      final j = v.copyWith(startDate: table.start, endDate: table.end).toJson();
      await store.merge('versions', v.id, {'startDate': j['startDate'], 'endDate': j['endDate'], 'updatedAt': stamp});
      // 기간이 끝나면 학기로 돌아오도록, 방학이 골라져 있었으면 가장 최근 학기로 돌려 둔다.
      final kid = (await store.read('children'))[child.id];
      if (kid?['currentVersionId'] == v.id) {
        final terms = [
          for (final d in docs.values)
            if (TimetableVersion.fromJson(d) case final t when t.childId == child.id && !t.deleted && !t.isVacation) t,
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (terms.isNotEmpty) await current(terms.first.id);
      }
    }
    if (makeCurrent) await current(v.id);
  }

  Future<void> _revision(TimetableVersion v, String summary) async {
    final old = [
      for (final d in (await store.read('revisions')).values)
        if (Revision.fromJson(d) case final r when r.versionId == v.id) r,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    var at = DateTime.now();
    if (old.isNotEmpty && !at.isAfter(old.first.createdAt)) {
      at = old.first.createdAt.add(const Duration(milliseconds: 1));
    }
    final r = Revision(
      id: _id(),
      versionId: v.id,
      childId: v.childId,
      entries: v.entries,
      summary: summary,
      by: actorName,
      createdAt: at,
    );
    await store.merge('revisions', r.id, r.toJson());
    for (final x in old.skip(maxRevisions - 1)) {
      await store.remove('revisions', x.id);
    }
  }
}
