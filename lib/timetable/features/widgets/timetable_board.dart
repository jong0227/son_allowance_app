import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design/design.dart';
import '../../domain/models.dart';
import '../entry_detail_screen.dart';
import '../week_view_mode.dart';
import 'time_scale_grid.dart';
import 'week_grid.dart';

/// 시간표 한 벌(버전 하나)을 보여주고 고치는 판. 시간표 탭(현재 버전)과
/// 지난 버전 보기 화면이 같은 판을 쓴다 — 보는 곳마다 모양·동작이 달라지지 않게.
/// Lifecraft에서는 보기와 붙여넣기만 한다.
class TimetableBoard extends ConsumerStatefulWidget {
  final Child child;
  final TimetableVersion version;

  /// 카드 위에 놓을 것(시간표 탭의 아이 탭).
  final Widget? leading;

  /// 카드 머리 오른쪽 끝(부모의 붙여넣기 단추)
  final Widget? headerAction;

  const TimetableBoard({super.key, required this.child, required this.version, this.leading, this.headerAction});

  @override
  ConsumerState<TimetableBoard> createState() => _TimetableBoardState();
}

class _TimetableBoardState extends ConsumerState<TimetableBoard> {
  bool? _showWeekendOverride;

  /// 보는 동안 주말 일정이 새로 생기면 주말을 연다. 방금 토요일 수영을 넣었는데 안 보이면 저장이 안 된 줄 안다.
  @override
  void didUpdateWidget(TimetableBoard old) {
    super.didUpdateWidget(old);
    if (old.version.id != widget.version.id) return;
    Set<String> weekend(TimetableVersion v) => {
      for (final e in v.entries)
        if (e.weekday >= 6) e.id,
    };
    if (weekend(widget.version).difference(weekend(old.version)).isNotEmpty) _showWeekendOverride = true;
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(weekViewModeProvider);
    final v = widget.version;
    // 기본: 평일엔 월~금, 토·일엔 주말까지(실사용 요청). "주말 보기/숨기기"로 바꾼 건 이 화면에서 유지.
    final isWeekendToday = ref.watch(todayProvider).weekday >= 6;
    final showWeekend = _showWeekendOverride ?? isWeekendToday;
    final weekdays = showWeekend ? const [1, 2, 3, 4, 5, 6, 7] : const [1, 2, 3, 4, 5];
    // 칸을 누르면 누구든(보기만 하는 가족·아이도) 상세 + 댓글로. 고치는 건 상세의 "편집"에서만.
    void onTapEntry(Entry e) =>
        Navigator.of(context).push(timeRoute(EntryDetailScreen(versionId: v.id, entryId: e.id)));
    final commentCounts = ref.watch(commentCountsProvider);
    final foldSchool = ref.watch(foldSchoolProvider);
    final zoom = ref.watch(timeScaleZoomProvider);
    final hasSchoolPeriods = v.entries.any((e) => e.kind == EntryKind.school && e.period != null);
    final isTimeScale = mode == WeekViewMode.timeScale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.leading case final leading?) ...[
          Align(alignment: Alignment.centerLeft, child: leading),
          const SizedBox(height: AppGap.md),
        ],
        DashCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 카드 머리 = 보기 방식 + 학교 교시 + 수정 기록. 예전엔 "주간 시간표 · 일정 N개" 제목 줄이 따로 있었다.
              Row(
                children: [
                  // 좁은 폰이나 큰 글씨에서는 칩이 다음 줄로 내려간다.
                  Expanded(
                    child: Wrap(
                      spacing: AppGap.sm,
                      runSpacing: AppGap.xs,
                      children: [
                        // 보기 방식은 "간단히" 칩 하나: 켜면 간단히, 끄면 시간 비례(기본). 탭 두 개(간단히|시간 비례)는
                        // 자리만 차지했다(실사용 요청).
                        ToggleChip(
                          label: WeekViewMode.compact.label,
                          selected: mode == WeekViewMode.compact,
                          onChanged: (on) => ref
                              .read(weekViewModeProvider.notifier)
                              .set(on ? WeekViewMode.compact : WeekViewMode.timeScale),
                        ),
                        // 학교 다니는 아이면 교시가 아직 없어도 칩을 둔다(없으면 누를 때 교시 입력으로 안내).
                        // 교시가 있을 때만 보였더니 "교시 보기가 어딨냐"는 질문이 나왔다(실사용).
                        if (isTimeScale && (hasSchoolPeriods || widget.child.institution.hasPeriods))
                          ToggleChip(
                            label: '학교 교시',
                            selected: hasSchoolPeriods && !foldSchool,
                            onChanged: (_) {
                              if (hasSchoolPeriods) {
                                ref.read(foldSchoolProvider.notifier).toggle();
                              } else {
                                showToast(context, '이 시간표엔 아직 교시가 없어요');
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  ?widget.headerAction,
                ],
              ),
              const SizedBox(height: AppGap.md),
              if (!showWeekend)
                HiddenWeekendNotice(entries: v.entries, onShow: () => setState(() => _showWeekendOverride = true)),
              if (v.entries.isEmpty)
                const EmptyState(emoji: '🗓️', title: '아직 일정이 없어요')
              else if (isTimeScale)
                // 두 손가락으로 벌리면 세로로 늘고 오므리면 줄어든다(이 폰에 기억).
                PinchZoom(
                  zoom: zoom,
                  onZoom: (z) => ref.read(timeScaleZoomProvider.notifier).preview(z),
                  onZoomEnd: () => ref.read(timeScaleZoomProvider.notifier).commit(),
                  child: TimeScaleGrid(
                    entries: v.entries,
                    weekdays: weekdays,
                    onTapEntry: onTapEntry,
                    commentCounts: commentCounts,
                    foldSchool: foldSchool,
                    zoom: zoom,
                    onToggleSchool: () => ref.read(foldSchoolProvider.notifier).toggle(),
                  ),
                )
              else
                WeekGrid(entries: v.entries, weekdays: weekdays, onTapEntry: onTapEntry),
              // 바닥 줄 = 범례 + 주말 보기/숨기기(제목 줄에 있던 것).
              Row(
                children: [
                  Expanded(child: KindLegend(entries: v.entries)),
                  TextButton(
                    onPressed: () => setState(() => _showWeekendOverride = !showWeekend),
                    child: Text(showWeekend ? '주말 숨기기' : '주말 보기'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
