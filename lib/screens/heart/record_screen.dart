import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'child_view.dart';
import 'growth_card.dart';
import 'heart_shell.dart';
import 'heart_widgets.dart';
import 'week_pitch.dart';

/// 아이 '내 기록': 가족회의 준비 → 그래프 → 칭찬 모음 → 이번 달 → 이번 주 점검표 → 졸업한 습관.
/// '가장 많이 빠진 할 일'은 여기 없다. 가족회의에서만 본다(PLAN 1-1장).
class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key, required this.child});
  final Child child;

  /// 가족회의에서 받은 한마디와 주말 선물. 이번 주 것이 없으면 지난주 것.
  List<Widget> _answer(WidgetRef ref) {
    final now = mondayOf(ref.watch(todayProvider));
    for (final monday in [now, DateTime(now.year, now.month, now.day - 7)]) {
      final key = (childId: child.id, monday: monday);
      if (ref.watch(feedbackProvider(key)).isNotEmpty ||
          ref.watch(weekendGiftProvider(key)) != null) {
        return [FamilyAnswer(childId: child.id, monday: monday)];
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeartBody(
    children: [
      Text('내 기록', style: lifeText(AppText.numMd, weight: FontWeight.w900)),
      PitchEntry(childId: child.id),
      ..._answer(ref),
      GrowthCard(childId: child.id),
      _PraiseBook(childId: child.id),
      _MonthCard(childId: child.id),
      WeekTable(
        childId: child.id,
        onOpen: (date, taskId) {
          ref.read(todayFocusProvider.notifier).state = (date: date, taskId: taskId);
          goChildTab(ref, 0);
        },
      ),
      _Blocks(childId: child.id),
    ],
  );
}

/// 받은 칭찬 카드를 기간별·힘별로 모아 본다.
class _PraiseBook extends ConsumerStatefulWidget {
  const _PraiseBook({required this.childId});
  final String childId;

  @override
  ConsumerState<_PraiseBook> createState() => _PraiseBookState();
}

class _PraiseBookState extends ConsumerState<_PraiseBook> {
  int? _power;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(praiseCardsProvider(widget.childId));
    if (all.isEmpty) {
      return const FoxNote(FoxFace.normal, '칭찬 카드가 오면 여기에 모여요', body: '받은 카드는 언제든 다시 펼쳐 볼 수 있어요.');
    }
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PixelIcon('praise_card', size: PixelSize.lg),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: Text('받은 칭찬 카드', style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
              ),
              Text(
                '모두 ${all.length}장',
                style: lifeText(AppText.body, weight: FontWeight.w700, color: LifeColors.sub),
              ),
            ],
          ),
          const SizedBox(height: AppGap.cozy),
          PraiseByPeriod(cards: all, builder: _cards),
        ],
      ),
    );
  }

  Widget _cards(BuildContext context, String label, List<HeartNote> inPeriod) {
    if (inPeriod.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          '$label에 받은 카드는 없어.\n전에 받은 카드는 위에서 골라 볼 수 있어.',
          textAlign: TextAlign.center,
          style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
        ),
      );
    }
    final cards = inPeriod.where((n) => _power == null || n.power == _power).toList();
    final power = HeartPower.of(_power);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PowerPicker(
          value: _power,
          counts: {
            for (final p in HeartPower.values) p.no: inPeriod.where((n) => n.power == p.no).length,
          },
          onChanged: (v) => setState(() => _power = v),
        ),
        const SizedBox(height: AppGap.md),
        SectionTitle(
          power?.title ?? '$label 받은 카드',
          trailing: Text(
            '${cards.length}장',
            style: lifeText(AppText.titleLg, weight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: AppGap.sm),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '이 힘으로 받은 카드는 아직 없어.',
              textAlign: TextAlign.center,
              style: lifeText(AppText.body, color: LifeColors.sub),
            ),
          ),
        PraiseAlbum(cards.take(4).toList()),
        if (cards.length > 4) ...[
          const SizedBox(height: AppGap.cozy),
          PillButton(
            '${cards.length}장 모두 보기',
            small: true,
            dark: false,
            onPressed: () => showHeartSheet(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '$label · ${power?.label ?? '받은 칭찬 카드'}',
                    style: lifeText(AppText.heading, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: AppGap.md),
                  PraiseAlbum(cards.take(200).toList()),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 습관 졸업: 어떻게 하는지, 졸업에 가까운 습관, 쌓인 블록. 하트 수나 순위와는 연결하지 않는다.
class _Blocks extends ConsumerWidget {
  const _Blocks({required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(heartTasksProvider(childId)).valueOrNull ?? const <HeartTask>[];
    if (all.isEmpty) return const SizedBox.shrink();
    final done = all.where((t) => t.graduatedAt != null).toList()
      ..sort((a, b) => a.graduatedAt!.compareTo(b.graduatedAt!));
    final scores = ref.watch(habitScoresProvider(childId));
    double rate(HeartTask t) => switch (scores[t.id]) {
      final s? when s.total > 0 => s.done / s.total,
      _ => 0,
    };
    final near = all.where((t) => t.graduatedAt == null && rate(t) > 0).toList()
      ..sort((a, b) => rate(b).compareTo(rate(a)));
    final today = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          '습관 졸업',
          trailing: Text(
            '블록 ${done.length}개',
            style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: AppGap.sm),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '같은 일을 8주쯤 꾸준히 하면 엄마 아빠가 졸업시켜 줘. 졸업하면 매일 목록에서 빠지고 블록이 하나 쌓여!',
                style: lifeText(AppText.body, height: 1.5),
              ),
              if (near.isNotEmpty) ...[
                const SizedBox(height: AppGap.md),
                Text(
                  '요즘 가장 꾸준한 습관',
                  style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                ),
              ],
              for (final t in near.take(3)) _habit(t, scores[t.id]!, today),
            ],
          ),
        ),
        if (done.isNotEmpty) const SizedBox(height: AppGap.sm),
        if (done.isNotEmpty)
          LifeCard(
            child: Wrap(
              spacing: AppGap.md,
              runSpacing: AppGap.md,
              children: [
                for (final t in done)
                  SizedBox(
                    width: 84,
                    child: Column(
                      children: [
                        const PixelIcon('tier_grass', size: 48),
                        const SizedBox(height: AppGap.xs),
                        Text(
                          t.title,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.label, weight: FontWeight.w700),
                        ),
                        Text(
                          '${t.graduatedAt!.month}월 ${t.graduatedAt!.day}일',
                          style: lifeText(AppText.caption, color: LifeColors.sub),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _habit(HeartTask t, HabitScore s, DateTime today) {
    final weeks = today.difference(dayOf(t.startedAt)).inDays ~/ 7;
    final goal = HeartRules.graduationAskAfter.inDays ~/ 7;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          PixelIcon(taskIcon(t.title, power: t.power), size: PixelSize.sm),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                ),
                const SizedBox(height: AppGap.xs),
                LifeBar(weeks / goal, color: LifeColors.lav),
                const SizedBox(height: AppGap.xxs),
                Text(
                  '${weeks >= goal
                      ? '8주를 채웠어!'
                      : weeks == 0
                      ? '첫 주'
                      : '$weeks주 지남 · 졸업까지 ${goal - weeks}주'} · 최근 ${s.total}일 중 ${s.done}일 했어',
                  style: lifeText(AppText.label, color: LifeColors.sub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

DayMark markOf(DayView day) => markDay(tasks: day.tasks, doneTaskIds: day.done, rest: day.rest);

/// 달력. 날짜를 누르면 그날 무엇을 했는지 나온다.
class _MonthCard extends ConsumerStatefulWidget {
  const _MonthCard({required this.childId});
  final String childId;

  @override
  ConsumerState<_MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends ConsumerState<_MonthCard> {
  /// 이번 달에서 몇 달 뒤로 갔는지
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final first = DateTime(today.year, today.month - _back);
    final next = DateTime(first.year, first.month + 1);
    final days =
        ref
            .watch(heartRangeProvider((childId: widget.childId, from: first, to: next)))
            .valueOrNull ??
        const {};
    final full = days.values.where((d) => markOf(d) == DayMark.full).length;
    final count = DateTime(next.year, next.month, 0).day;
    final lead = first.weekday - 1;
    final rows = ((lead + count) / 7).ceil();
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '지난달',
                onPressed: () => setState(() => _back++),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                first.year == today.year ? '${first.month}월' : '${first.year}년 ${first.month}월',
                style: lifeText(AppText.titleLg, weight: FontWeight.w800),
              ),
              IconButton(
                tooltip: '다음 달',
                onPressed: _back == 0 ? null : () => setState(() => _back--),
                icon: const Icon(Icons.chevron_right),
              ),
              Expanded(
                child: Text(
                  '해낸 날 $full일',
                  textAlign: TextAlign.end,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
          Row(
            children: [
              for (final w in weekdayNames)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppGap.xs),
          for (var r = 0; r < rows; r++)
            Row(
              children: [
                for (var i = r * 7 - lead + 1; i <= r * 7 - lead + 7; i++)
                  Expanded(
                    child: i < 1 || i > count
                        ? const SizedBox.shrink()
                        : _cell(DateTime(first.year, first.month, i), days),
                  ),
              ],
            ),
          const SizedBox(height: AppGap.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppGap.md,
            children: [
              for (final (mark, name) in const [
                (DayMark.full, '다 함'),
                (DayMark.partial, '일부 함'),
                (DayMark.none, '안 함'),
                (DayMark.rest, '쉼'),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _fill(mark),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                    const SizedBox(width: AppGap.xs),
                    Text(name, style: lifeText(AppText.label, color: LifeColors.sub)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// 안 한 날도 빨간색으로 혼내지 않는다. 그냥 회색이다.
  static Color _fill(DayMark? mark) => switch (mark) {
    DayMark.full => LifeColors.fire,
    DayMark.partial => const Color(0xFFFFDDBE),
    DayMark.none => LifeColors.line,
    DayMark.rest => const Color(0xFFD5CEF3),
    _ => Colors.transparent,
  };

  Widget _cell(DateTime date, Map<DateTime, DayView> days) {
    final day = days[date];
    final mark = day == null ? null : markOf(day);
    return Padding(
      padding: const EdgeInsets.all(AppGap.xxs),
      child: Material(
        color: _fill(mark),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: day == null
              ? null
              : () => showHeartSheet(context, DaySheet(childId: widget.childId, date: date)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${date.day}',
              textAlign: TextAlign.center,
              style: lifeText(
                AppText.body,
                weight: FontWeight.w700,
                color: day == null ? const Color(0xFFA9ABBC) : LifeColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 한 주의 요일별 점검표(기본 할 일). 요일이나 칸을 누르면 [onOpen], 없으면 그날의 모든 할 일이 나온다.
class WeekTable extends ConsumerWidget {
  const WeekTable({super.key, required this.childId, this.monday, this.onOpen});
  final String childId;

  /// 누른 날과 할 일로 가기(아이 '내 기록')
  final void Function(DateTime date, String? taskId)? onOpen;

  /// 볼 주의 월요일. 없으면 이번 주.
  final DateTime? monday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final monday = this.monday ?? mondayOf(today);
    final dates = [for (var i = 0; i < 7; i++) DateTime(monday.year, monday.month, monday.day + i)];
    final days = ref.watch(heartRangeProvider(weekRange(childId, monday))).valueOrNull ?? const {};
    final titles = {
      for (final d in days.values)
        for (final t in d.basics) t.id: t.title,
    };
    final full = days.values.where((d) => markOf(d) == DayMark.full).length;
    final go = onOpen;
    void open(DateTime d, [String? taskId]) =>
        go != null ? go(d, taskId) : showHeartSheet(context, DaySheet(childId: childId, date: d));
    bool has(DateTime d, String id) =>
        !d.isAfter(today) && (days[d]?.tasks.any((t) => t.id == id) ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          monday == mondayOf(today) ? '이번 주 점검표' : '지난주 점검표',
          trailing: Text('해낸 날 $full일', style: lifeText(AppText.bodyLg, weight: FontWeight.w800)),
        ),
        const SizedBox(height: AppGap.sm),
        LifeCard(
          padding: const EdgeInsets.fromLTRB(12, 4, 6, 8),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: SizedBox.shrink()),
                  for (final d in dates)
                    SizedBox(
                      width: 30,
                      child: InkWell(
                        onTap: d.isAfter(today) ? null : () => open(d),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            weekdayOf(d),
                            textAlign: TextAlign.center,
                            style: lifeText(
                              AppText.body,
                              weight: FontWeight.w800,
                              color: d == today ? LifeColors.lav : LifeColors.sub,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (titles.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    '이 주에는 기본 할 일이 없어요.',
                    style: lifeText(AppText.body, color: LifeColors.sub),
                  ),
                ),
              for (final MapEntry(key: id, value: title) in titles.entries)
                Row(
                  children: [
                    Expanded(
                      // 이름을 누르면 그 할 일이 있는 가장 가까운 날로(보통 오늘)
                      child: InkWell(
                        onTap: switch (dates.where((d) => has(d, id)).lastOrNull) {
                          final d? => () => open(d, id),
                          null => null,
                        },
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 40),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: lifeText(AppText.body, height: 1.3),
                          ),
                        ),
                      ),
                    ),
                    for (final d in dates)
                      InkWell(
                        onTap: has(d, id) ? () => open(d, id) : null,
                        child: SizedBox(
                          width: 30,
                          height: 40,
                          child: Center(child: _mark(days[d], id)),
                        ),
                      ),
                  ],
                ),
              if (go != null && titles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '칸을 누르면 그날 할 일로 가',
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mark(DayView? day, String id) {
    if (day == null || !day.tasks.any((t) => t.id == id)) return const SizedBox.shrink();
    if (day.rest) return Text('쉼', style: lifeText(AppText.caption, color: LifeColors.lav));
    return day.done.contains(id)
        ? const Icon(Icons.check_circle, size: 18, color: LifeColors.fire, semanticLabel: '했음')
        : Text('–', style: lifeText(AppText.bodyLg, color: LifeColors.sub));
  }
}
