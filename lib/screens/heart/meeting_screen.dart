import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';
import 'praise_screen.dart';
import 'record_screen.dart';
import 'shop_screen.dart';
import 'story_screen.dart';
import 'tasks_screen.dart';
import 'week_pitch.dart';

/// 부모 '가족회의'. 주말에 아이와 한 화면을 같이 보며 위에서 아래로 이야기한다.
/// 순서: 좋았던 것 → 점검표 → 아이의 제안 → 하트 정리(잘한 이야기를 먼저 한다).
class MeetingScreen extends ConsumerStatefulWidget {
  const MeetingScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends ConsumerState<MeetingScreen> {
  /// 회의가 월요일로 밀려도 지난주를 볼 수 있게.
  bool _lastWeek = false;

  /// 하트만 보고 하게 되지는 않는지 아이에게 직접 묻는 말도 섞는다(EDU-REVIEW).
  static const _questions = [
    '이번 주에 가장 기분 좋았던 일은 뭐야?',
    '하트가 없어도 하고 싶은 일은 뭐야?',
    '이번 주에 서로 고마웠던 일을 하나씩 말해 보자.',
    '어려웠던 일은 어떻게 하면 쉬워질까?',
    '다음 주에 새로 해 보고 싶은 게 있어?',
    '엄마 아빠가 도와줬으면 하는 일이 있어?',
  ];

  String get _id => widget.child.id;

  @override
  Widget build(BuildContext context) {
    final thisMonday = mondayOf(ref.watch(todayProvider));
    final monday = _lastWeek
        ? DateTime(thisMonday.year, thisMonday.month, thisMonday.day - 7)
        : thisMonday;
    final end = DateTime(monday.year, monday.month, monday.day + 7);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    bool inWeek(DateTime d) => !d.isBefore(monday) && d.isBefore(end);

    final pitch = ref.watch(pitchProvider((childId: _id, monday: monday)));
    final cards = ref.watch(praiseCardsProvider(_id)).where((n) => inWeek(n.date)).toList();
    bool picked(HeartNote c) => pitch?.picks.contains(c.message) ?? false;
    final all = ref.watch(storiesProvider(_id));
    final stories = all.where((s) => s.kind != StoryKind.suggest && inWeek(s.date)).toList();
    // 아직 답을 안 했거나 '가족회의에서 이야기하자'고 미뤄 둔 제안은 몇 주가 지나도 남는다.
    final ideas = all
        .where(
          (s) =>
              s.kind == StoryKind.suggest &&
              (s.seen == null || s.seen!.message == suggestLaterReply),
        )
        .toList();
    final week =
        DateTime.utc(monday.year, monday.month, monday.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay ~/
        7;

    return HeartBody(
      children: [
        HeartParentHeader(title: '가족회의', child: widget.child),
        HeartTabs(
          labels: const ['지난주', '이번 주'],
          value: _lastWeek ? 0 : 1,
          onChanged: (i) => setState(() => _lastWeek = i == 0),
        ),
        LifeCard(
          color: LifeColors.warm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              const Fox(FoxFace.normal, size: 68),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${monday.month}월 ${monday.day}일 ~ ${sunday.month}월 ${sunday.day}일',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                    Text(
                      _questions[week % _questions.length],
                      style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionTitle('${widget.child.name}의 발표'),
        if (pitch == null || pitch.isEmpty)
          LifeCard(
            child: Text(
              '아이가 ‘내 기록 › 가족회의 준비하기’에서 자랑을 고르면 여기에 나와요.',
              style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
            ),
          )
        else
          PitchPicks(pitch),
        _section(
          '칭찬 카드 ${cards.length}장',
          cards.isEmpty ? '아직 칭찬 카드가 없어요. 이 자리에서 한 장 써 볼까요?' : null,
          [
            // 아이가 말하려고 골라 둔 카드를 위에 둔다.
            for (final c in cards)
              if (picked(c)) PraiseLine(c, picked: true),
            for (final c in cards)
              if (!picked(c)) PraiseLine(c),
          ],
        ),
        PillButton(
          '이 자리에서 칭찬 카드 쓰기',
          onPressed: () => openHeartPage(context, PraisePage(childId: _id)),
        ),
        _section('아이가 남긴 이야기 ${stories.length}개', stories.isEmpty ? '남긴 이야기가 없어요.' : null, [
          for (final s in stories)
            StoryLine(
              s,
              onTap: () => showHeartSheet(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${s.kind.label} · ${dayLabel(s.date)}',
                      style: lifeText(AppText.title, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppGap.md),
                    StoryText(s),
                  ],
                ),
              ),
            ),
        ]),
        WeekTable(childId: _id, monday: monday),
        _Missed(childId: _id, monday: monday),
        if (ideas.isNotEmpty) ...[
          const SectionTitle('같이 정할 제안'),
          for (final s in ideas) _Idea(childId: _id, story: s),
        ],
        _Hearts(childId: _id, inWeek: inWeek),
      ],
    );
  }

  Widget _section(String title, String? empty, List<Widget> lines) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionTitle(title),
      const SizedBox(height: AppGap.sm),
      LifeCard(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: empty == null ? 2 : 14),
        child: empty != null
            ? Text(empty, style: lifeText(AppText.body, color: LifeColors.sub))
            : Column(children: lines),
      ),
    ],
  );
}

/// 가장 많이 빠진 기본 할 일. 혼내는 말이 아니라 '어떻게 하면 쉬울까'로 꺼낸다.
class _Missed extends ConsumerWidget {
  const _Missed({required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final days = ref.watch(heartRangeProvider(weekRange(childId, monday))).valueOrNull;
    if (days == null) return const SizedBox.shrink();
    // 오늘은 아직 안 끝났으니 세지 않는다.
    final missed = mostMissed([
      for (final MapEntry(key: date, value: day) in days.entries)
        if (date != today && !day.rest) (day.basics, day.done),
    ]);
    if (missed.count == 0) return const SizedBox.shrink();
    return LifeCard(
      child: Row(
        children: [
          const Fox(FoxFace.thinking, size: 48),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '가장 많이 빠진 할 일 · ${missed.count}일',
                  style: lifeText(AppText.label, color: LifeColors.sub),
                ),
                Text(
                  missed.titles.join(', '),
                  style: lifeText(AppText.title, weight: FontWeight.w800),
                ),
                Text('어떻게 하면 더 쉬워질까요?', style: lifeText(AppText.body, color: LifeColors.lav)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Idea extends StatelessWidget {
  const _Idea({required this.childId, required this.story});
  final String childId;
  final Story story;

  @override
  Widget build(BuildContext context) => LifeCard(
    child: Row(
      children: [
        const PixelIcon('day_record', size: PixelSize.sm),
        const SizedBox(width: AppGap.cozy),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${story.date.month}월 ${story.date.day}일 제안',
                style: lifeText(AppText.label, color: LifeColors.sub),
              ),
              Text(story.text, style: lifeText(AppText.title, weight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(width: AppGap.sm),
        PillButton(
          '정하기',
          small: true,
          onPressed: () => showHeartSheet(context, _DecideIdea(childId: childId, story: story)),
        ),
      ],
    ),
  );
}

class _DecideIdea extends ConsumerWidget {
  const _DecideIdea({required this.childId, required this.story});
  final String childId;
  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('왜 해 보고 싶은지 먼저 들어 보세요', style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
      const SizedBox(height: AppGap.md),
      StoryText(story),
      const SizedBox(height: AppGap.lg),
      Row(
        children: [
          Expanded(
            child: PillButton(
              '이번엔 안 하기',
              dark: false,
              onPressed: () async {
                await ref
                    .read(heartServiceProvider)
                    .markSeen(
                      childId,
                      story.id,
                      reply: '같이 이야기하고 이번엔 안 하기로 했어. 또 제안해 줘!',
                      by: editorName(ref),
                    );
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(width: AppGap.sm),
          Expanded(
            child: PillButton(
              '할 일에 넣기',
              onPressed: () {
                final nav = Navigator.of(context);
                nav.pop();
                nav.push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        TaskPage(childId: childId, title: story.text, suggestionId: story.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ],
  );
}

/// 그 주에 오간 하트와 지금 잔액
class _Hearts extends ConsumerWidget {
  const _Hearts({required this.childId, required this.inWeek});
  final String childId;
  final bool Function(DateTime) inWeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = (ref.watch(heartLedgerProvider(childId)).valueOrNull ?? const []).where(
      (e) => inWeek(e.date),
    );
    int sum(String source) => rows.where((e) => e.source == source).fold(0, (a, e) => a + e.amount);
    final fixed = sum('fix');
    final balance = ref.watch(heartBalanceProvider(childId)).valueOrNull ?? 0;
    Widget line(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: lifeText(AppText.bodyLg))),
          value,
        ],
      ),
    );
    Text count(int n) => Text('$n개', style: lifeText(AppText.bodyLg, weight: FontWeight.w800));
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            '하트 정리',
            trailing: PillButton(
              '바로잡기',
              small: true,
              dark: false,
              onPressed: () => openHeartPage(context, FixPage(childId: childId)),
            ),
          ),
          line('칭찬으로 받은 하트', count(sum('praise'))),
          line('소원에 쓴 하트', count(-sum('wish'))),
          if (sum('spin') != 0) line('게임에 쓴 하트', count(-sum('spin'))),
          if (fixed != 0) line('바로잡은 하트', count(fixed)),
          const Divider(color: LifeColors.line),
          line('지금 가진 하트', HeartCount(balance, size: AppText.titleLg)),
        ],
      ),
    );
  }
}
