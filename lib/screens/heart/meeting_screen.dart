import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import '../../widgets/photos.dart';
import 'heart_widgets.dart';
import 'praise_screen.dart';
import 'record_screen.dart';
import 'shop_screen.dart';
import 'story_screen.dart';
import 'story_talk.dart';
import 'tasks_screen.dart';
import 'week_pitch.dart';
import 'week_report.dart';

/// 부모 '가족회의'. 주말에 다 같이 모여 왼쪽 탭부터 차례로 한다.
/// 발표(아이의 발표 → 엄마·아빠 한마디 → 주말 선물) → 한 주 기록 → 같이 정하기.
class MeetingScreen extends ConsumerStatefulWidget {
  const MeetingScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends ConsumerState<MeetingScreen> {
  /// 회의가 월요일로 밀려도 지난주를 볼 수 있게.
  bool _lastWeek = false;
  int _tab = 0;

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

    final texts = WeekFacts.watch(ref, _id, monday)?.texts ?? const <String, String>{};
    final pitch = ref.watch(pitchProvider((childId: _id, monday: monday)))?.renew(texts);
    final report = ref.watch(weekReportProvider((childId: _id, monday: monday)));
    final cards = ref.watch(praiseCardsProvider(_id)).where((n) => inWeek(n.date)).toList();
    bool picked(HeartNote c) => pitch?.cards.contains(c.id) ?? false;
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
        HeartTabs(
          labels: ['발표', '한 주 기록', ideas.isEmpty ? '같이 정하기' : '같이 정하기 ${ideas.length}'],
          value: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        if (_tab == 0) ...[
          SectionTitle('${widget.child.name}의 발표'),
          if (pitch == null || pitch.isEmpty)
            LifeCard(
              child: Text(
                '아이가 ‘가족회의’에서 자랑을 고르면 여기에 나와요.',
                style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
              ),
            )
          else ...[
            PillButton(
              '발표 화면 같이 보기',
              onPressed: () =>
                  openHeartPage(context, PitchShowPage(childId: _id, monday: monday)),
            ),
            PitchPicks(pitch),
          ],
          if (pitch != null)
            if (pickedCards(ref, _id, pitch) case final got when got.isNotEmpty) ...[
              const SectionTitle('아이가 보여 준 칭찬 카드'),
              GotCards(got),
            ],
          if (report != null) ReportCard(report),
          _Feedback(key: ValueKey(('say', _id, monday)), childId: _id, monday: monday),
          _WeekendGift(key: ValueKey(('gift', _id, monday)), childId: _id, monday: monday),
        ],
        if (_tab == 1) ...[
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
                childId: _id,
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
                      PhotoRow(childId: _id, targetId: s.id),
                    ],
                  ),
                ),
              ),
          ]),
          WeekTable(childId: _id, monday: monday),
          _Missed(childId: _id, monday: monday),
        ],
        if (_tab == 2) ...[
          if (ideas.isNotEmpty) ...[
            const SectionTitle('같이 정할 제안'),
            for (final s in ideas) _Idea(childId: _id, story: s),
          ],
          _Hearts(childId: _id, inWeek: inWeek),
        ],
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

/// 발표를 들은 내 한마디. 아빠와 엄마가 각자 폰에서 하나씩 남긴다.
class _Feedback extends ConsumerStatefulWidget {
  const _Feedback({super.key, required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  @override
  ConsumerState<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends ConsumerState<_Feedback> {
  late final _text = TextEditingController(text: _mine?.message);
  late bool _open = _mine == null;

  HeartNote? get _mine => ref
      .read(feedbackProvider((childId: widget.childId, monday: widget.monday)))
      .where((n) => n.author == editorName(ref))
      .firstOrNull;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(heartServiceProvider)
        .saveFeedback(widget.childId, widget.monday, _text.text, by: editorName(ref));
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _open = false);
    heartToast(context, '한마디를 보냈어요. 아이 발표 화면 끝에 나와요.');
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(feedbackProvider((childId: widget.childId, monday: widget.monday)));
    final me = editorName(ref);
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('발표를 듣고 한마디'),
          for (final n in notes)
            if (n.author != me || !_open)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    TalkFace(childId: widget.childId, who: n.author, size: 32),
                    const SizedBox(width: AppGap.cozy),
                    Expanded(child: Text(n.message, style: lifeText(AppText.title, height: 1.45))),
                    if (n.author == me)
                      TextButton(
                        onPressed: () => setState(() => _open = true),
                        child: Text('고치기', style: lifeText(AppText.body, color: LifeColors.sub)),
                      ),
                  ],
                ),
              ),
          if (_open) ...[
            const SizedBox(height: AppGap.sm),
            TextField(
              key: const Key('feedback'),
              controller: _text,
              minLines: 2,
              maxLines: 5,
              maxLength: 300,
              style: lifeText(AppText.title, height: 1.5),
              decoration: const InputDecoration(
                hintText: '잘 자란 점과, 다음 주에 응원할 점을 적어 주세요.',
                counterText: '',
              ),
            ),
            const SizedBox(height: AppGap.sm),
            StarterChips(
              const ['지난주보다 자란 점은 …', '듣고 기뻤던 건 …', '다음 주에는 이걸 응원할게 …'],
              controller: _text,
              color: LifeColors.heartBgTop,
            ),
            const SizedBox(height: AppGap.sm),
            PillButton('보내기', small: true, onPressed: _text.text.trim().isEmpty ? null : _save),
          ],
        ],
      ),
    );
  }
}

/// 아주 잘한 주에 부모가 정하는 주말 선물. 고르는 대로 저장된다.
class _WeekendGift extends ConsumerWidget {
  const _WeekendGift({super.key, required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  static const _ideas = ['마인크래프트 하기', '앱 만들기', '영화 보기', '보드게임 하기', '늦게까지 놀기'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items =
        ref.watch(weekendGiftProvider((childId: childId, monday: monday)))?.items ??
        const <String>[];
    Future<void> put(List<String> next) =>
        ref.read(heartServiceProvider).saveWeekendGift(childId, monday, next, by: editorName(ref));
    return LifeCard(
      color: LifeColors.warm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('이번 주말 선물'),
          Text(
            '아주 잘한 주에 같이 정해요. 안 정하고 넘어가도 괜찮아요.',
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          const SizedBox(height: AppGap.sm),
          Wrap(
            spacing: AppGap.snug,
            runSpacing: AppGap.snug,
            children: [
              for (final t in {..._ideas, ...items})
                FilterChip(
                  label: Text(t),
                  selected: items.contains(t),
                  onSelected: (on) => put([
                    for (final x in items)
                      if (x != t) x,
                    if (on) t,
                  ]),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('직접 적기'),
                onPressed: () async {
                  final text = await _askGift(context);
                  if (text != null && !items.contains(text)) await put([...items, text]);
                },
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: AppGap.sm),
            Text(
              '아이 폰에 선물로 나와요: ${items.join(', ')}',
              style: lifeText(AppText.body, weight: FontWeight.w800, color: warmInk),
            ),
          ],
        ],
      ),
    );
  }
}

Future<String?> _askGift(BuildContext context) async {
  var text = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => Theme(
      data: heartTheme,
      child: AlertDialog(
        title: const Text('어떤 선물인가요?'),
        content: TextField(
          autofocus: true,
          maxLength: 40,
          onChanged: (v) => text = v,
          decoration: const InputDecoration(hintText: '예: 마인크래프트 한 시간 더'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('넣기')),
        ],
      ),
    ),
  );
  return ok == true && text.trim().isNotEmpty ? text.trim() : null;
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
      PhotoRow(childId: childId, targetId: story.id),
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
