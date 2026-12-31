import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/heart_prompts.dart';
import '../../data/praise_lines.dart';
import '../../providers/database_provider.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'ask_screen.dart';
import 'coupon_box.dart';
import 'heart_widgets.dart';
import 'key_share.dart';
import 'play_status.dart';
import 'story_book.dart';
import 'story_screen.dart';
import 'tasks_screen.dart';

/// 부모 '칭찬하기'. 아이가 한 일과 이야기를 보고 바로 답한다.
/// 하트는 여기서만 생긴다(PLAN 1장).
///
/// 위아래로 길어지지 않게 오늘 | 어제 | 이야기 | 보낸 카드 가운데 하나만 보여 준다.
/// 아이가 부탁한 것만 늘 맨 위에 나온다.
class PraiseScreen extends ConsumerStatefulWidget {
  const PraiseScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<PraiseScreen> createState() => _PraiseScreenState();
}

class _PraiseScreenState extends ConsumerState<PraiseScreen> {
  int _tab = 0;

  Child get child => widget.child;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final cards = ref.watch(praiseCardsProvider(child.id));
    final stories = ref.watch(storiesProvider(child.id));
    final talks = ref.watch(newCommentsProvider(child.id));
    final box = ref.watch(couponBoxProvider(child.id));
    final waiting = stories.where((s) => s.seen == null || talks.containsKey(s.id)).toList();

    return HeartBody(
      gap: AppGap.cozy,
      children: [
        HeartParentHeader(title: '칭찬하기', child: child),
        for (final o in ref.watch(waitingWishesProvider(child.id)))
          GiftCard(order: o, isChild: false),
        if (ref.watch(waitingKeyAskProvider(child.id)) != null) KeyAskCard(childId: child.id),
        for (final a in ref.watch(waitingAsksProvider(child.id))) WishAskCard(a),
        _week(context, ref, cards, today),
        Row(
          children: [
            Expanded(
              child: MiniCard(
                icon: 'ticket',
                title: '쿠폰함 ${box.length}',
                note: box.isEmpty ? '비었어요' : box.map((o) => o.titleAtOrder).join(', '),
                onTap: () => openHeartPage(context, CouponBoxPage(childId: child.id)),
              ),
            ),
            const SizedBox(width: AppGap.sm),
            Expanded(child: PlayStatusCard(childId: child.id)),
          ],
        ),
        HeartTabs(
          labels: ['오늘', '어제', waiting.isEmpty ? '이야기' : '이야기 ${waiting.length}', '보낸 카드'],
          value: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        ...switch (_tab) {
          0 => [_DayRecord(childId: child.id, date: today, label: '오늘')],
          1 => [_DayRecord(childId: child.id, date: yesterday, label: '어제')],
          2 => _stories(stories, waiting),
          _ => [
            LifeCard(
              child: cards.isEmpty
                  ? Text('아직 보낸 카드가 없어요.', style: lifeText(AppText.body, color: LifeColors.sub))
                  : PraiseByPeriod(cards: cards, builder: _sent),
            ),
          ],
        },
      ],
    );
  }

  /// 답을 기다리는 이야기를 한 줄씩. 누르면 다 읽고 댓글이나 칭찬 카드로 답한다.
  List<Widget> _stories(List<Story> stories, List<Story> waiting) => [
    if (waiting.isEmpty)
      LifeCard(
        child: Text(
          stories.isEmpty ? '아직 남긴 이야기가 없어요.' : '새 이야기를 모두 봤어요.',
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
      )
    else
      LifeCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Column(
          children: [
            for (final (i, s) in waiting.take(6).indexed)
              StoryLine(
                s,
                childId: child.id,
                onTap: () => openHeartPage(
                  context,
                  StoryReadPage(childId: child.id, ids: [for (final x in waiting) x.id], start: i),
                ),
              ),
            if (waiting.length > 6)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '답하면 다음 이야기가 나와요 (${waiting.length - 6}개 더)',
                  style: lifeText(AppText.body, color: LifeColors.sub),
                ),
              ),
          ],
        ),
      ),
    if (stories.isNotEmpty) StoryBookCard(childId: child.id),
  ];

  static Widget _sent(BuildContext context, String label, List<HeartNote> cards) {
    if (cards.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          '$label에 보낸 카드는 없어요.',
          textAlign: TextAlign.center,
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$label ${cards.length}장',
          style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
        ),
        for (final c in cards.take(10)) PraiseLine(c),
        if (cards.length > 10)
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
                    '$label 보낸 칭찬 카드',
                    style: lifeText(AppText.heading, weight: FontWeight.w800),
                  ),
                  for (final c in cards.take(200)) PraiseLine(c),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// 이번 주 칭찬과 쓰기 단추. 하트 수는 막지 않고 알려 주기만 한다. 아이 화면에는 없다.
  Widget _week(BuildContext context, WidgetRef ref, List<HeartNote> cards, DateTime today) {
    final hearts = ref.watch(weeklyPraiseHeartsProvider(child.id));
    final monday = mondayOf(today);
    final count = cards.where((n) => !n.date.isBefore(monday)).length;
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 0 ? '이번 주 칭찬이 아직 없어요' : '이번 주 칭찬 카드 $count장',
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                ),
                Text(
                  '준 하트 $hearts개 · 한 주 ${HeartRules.weeklyGuide}개쯤',
                  style: lifeText(AppText.label, color: LifeColors.sub),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppGap.sm),
          PillButton(
            '칭찬 카드 쓰기',
            small: true,
            onPressed: () => openHeartPage(context, PraisePage(childId: child.id)),
          ),
        ],
      ),
    );
  }
}

/// 부모 화면 제목 + 아이 고르기(하트 모드를 켠 아이가 둘 이상일 때만)
class HeartParentHeader extends ConsumerWidget {
  const HeartParentHeader({super.key, required this.title, required this.child, this.note});
  final String title;

  /// 제목 옆 작은 설명
  final String? note;
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kids = (ref.watch(childrenListProvider).valueOrNull ?? const <Child>[])
        .where((c) => c.heartEnabled)
        .toList();
    return Wrap(
      spacing: AppGap.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(title, style: lifeText(AppText.numMd, weight: FontWeight.w900)),
        if (note != null) Text(note!, style: lifeText(AppText.body, color: LifeColors.sub)),
        if (kids.length > 1)
          for (final k in kids)
            ChoiceChip(
              label: Text(k.name),
              selected: k.id == child.id,
              onSelected: (_) => ref.read(selectedChildIdProvider.notifier).state = k.id,
            ),
      ],
    );
  }
}

/// 하루 기록 한 장: 안 한 일과 한 일을 나눠 모두 보여 준다. 한 일을 누르면 그 일로 칭찬 카드를 쓴다.
class _DayRecord extends ConsumerWidget {
  const _DayRecord({required this.childId, required this.date, required this.label});
  final String childId;
  final DateTime date;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(heartDayViewProvider((childId: childId, date: date)));
    if (day == null) return const SizedBox(height: 80);
    final target = HeartService.dayId(childId, date);
    final seen = ref.watch(seenProvider(childId))[target];
    // 기본 할 일 다음에 힘 순서로 모아, 같은 분류끼리 붙어 있게 한다.
    final tasks = [...day.basics, for (final p in HeartPower.values) ...day.ofPower(p)];
    final done = tasks.where((t) => day.done.contains(t.id)).toList();
    final left = day.rest
        ? const <DayTask>[]
        : tasks.where((t) => !day.done.contains(t.id)).toList();
    final dids = ref.watch(didsProvider(childId)).where((n) => dayOf(n.date) == date).toList()
      ..sort((a, b) => (a.power ?? 9).compareTo(b.power ?? 9));
    int? powerOf(DayTask t) => t.group == 'power' ? t.power : null;
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    void praise(String what, int? power) => openHeartPage(
      context,
      PraisePage(childId: childId, about: '$label · $what', power: power, replyTo: target),
    );
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => showHeartSheet(context, DaySheet(childId: childId, date: date)),
            child: Row(
              children: [
                Text(label, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                const SizedBox(width: AppGap.sm),
                Expanded(
                  child: Text(
                    day.rest
                        ? '쉬는 날'
                        : day.tasks.isEmpty
                        ? ''
                        : '${day.tasks.length}개 중 ${done.length}개 했어요'
                              '${day.none.isEmpty ? '' : ' · 숙제 없는 날'}',
                    style: sub,
                  ),
                ),
                Text('자세히', style: sub),
                const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          if (left.isNotEmpty) ...[
            _head(label == '오늘' ? '아직 안 한 일' : '안 한 일', left.length),
            _grid([
              for (final t in left)
                _item(
                  taskIcon(t.title, power: t.power),
                  t.title,
                  tag: PowerTag(powerOf(t), other: '기본'),
                  done: false,
                ),
            ]),
          ],
          if (done.isEmpty && dids.isEmpty) ...[
            if (left.isEmpty) Text(day.rest ? '푹 쉬었어요.' : '정해 둔 할 일이 없어요.', style: sub),
          ] else ...[
            if (left.isNotEmpty) const SizedBox(height: AppGap.md),
            _head('한 일', done.length + dids.length),
            _grid([
              for (final t in done)
                _item(
                  taskIcon(t.title, power: t.power),
                  t.title,
                  tag: PowerTag(powerOf(t), other: '기본'),
                  done: true,
                  onTap: () => praise(t.title, t.power),
                ),
              // 정해 둔 할 일 말고 아이가 따로 적은 일. 칭찬할 거리가 가장 많은 곳이라 색을 준다.
              for (final n in dids)
                _item(
                  HeartPower.of(n.power)?.icon ?? 'day_record',
                  n.message,
                  tag: PowerTag(n.power),
                  extra: true,
                  done: true,
                  color: LifeColors.warm,
                  onTap: () => praise(n.message, n.power),
                ),
            ]),
            const SizedBox(height: AppGap.sm),
            Row(
              children: [
                Expanded(child: Text('누르면 그 일로 칭찬 카드를 써요', style: sub)),
                if (seen != null)
                  Text(
                    '${seen.author}가 ${seen.message.isEmpty ? '봤어요' : '칭찬했어요'}',
                    style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                  )
                else
                  PillButton(
                    '봤어요',
                    small: true,
                    dark: false,
                    onPressed: () => ref
                        .read(heartServiceProvider)
                        .markSeen(childId, target, by: editorName(ref)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _head(String title, int count) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      '$title $count',
      style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
    ),
  );

  /// 둘씩 나란히
  Widget _grid(List<Widget> items) => Column(
    children: [
      for (var i = 0; i < items.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppGap.snug),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: items[i]),
              const SizedBox(width: AppGap.snug),
              Expanded(child: i + 1 < items.length ? items[i + 1] : const SizedBox.shrink()),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _item(
    String icon,
    String title, {
    required Widget tag,
    bool extra = false,
    required bool done,
    Color color = LifeColors.fog,
    VoidCallback? onTap,
  }) => Semantics(
    checked: done,
    child: LifeCard(
      color: color,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      onTap: onTap,
      child: Row(
        children: [
          PixelIcon(icon, size: PixelSize.sm),
          const SizedBox(width: AppGap.snug),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    tag,
                    if (extra) ...[
                      const SizedBox(width: AppGap.xs),
                      Flexible(
                        child: Text(
                          '또 한 일',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.caption, color: warmInk),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppGap.xxs),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.body, weight: FontWeight.w700, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppGap.xs),
          TickMark(done),
        ],
      ),
    ),
  );
}

/// 부모가 이야기에 답하는 버튼 두 개
class StoryReply extends ConsumerWidget {
  const StoryReply({super.key, required this.childId, required this.story});
  final String childId;
  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = story;
    Future<void> seen([String reply = '']) =>
        ref.read(heartServiceProvider).markSeen(childId, s.id, reply: reply, by: editorName(ref));
    return s.kind == StoryKind.suggest
        ? Row(
            children: [
              Expanded(
                child: PillButton(
                  '나중에',
                  small: true,
                  dark: false,
                  onPressed: () => seen(suggestLaterReply),
                ),
              ),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: PillButton(
                  '할 일에 넣기',
                  small: true,
                  onPressed: () => openHeartPage(
                    context,
                    TaskPage(childId: childId, title: s.text, suggestionId: s.id),
                  ),
                ),
              ),
            ],
          )
        : Row(
            children: [
              Expanded(child: PillButton('봤어요', small: true, dark: false, onPressed: seen)),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: PillButton(
                  '칭찬하기',
                  small: true,
                  onPressed: () => openHeartPage(context, PraisePage.of(childId, s)),
                ),
              ),
            ],
          );
  }
}

/// 이미 칭찬한 이야기: 단추가 왜 없는지 궁금하지 않게 누가 칭찬했는지 적는다.
class PraisedAlready extends ConsumerWidget {
  const PraisedAlready({super.key, required this.childId, required this.story});
  final String childId;
  final Story story;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = story.seen!;
    final mine = seen.author == editorName(ref);
    // 옛 버전에서는 칭찬 카드가 아닌 답장도 남길 수 있었다.
    final card = ref.watch(praiseCardsProvider(childId)).any((c) => c.message == seen.message);
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${mine ? '내가' : '${seen.author}가'} 이미 ${card ? '칭찬했어요' : '답장했어요'}',
              style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
            ),
          ),
          PillButton(
            mine ? '한 장 더 쓰기' : '나도 칭찬하기',
            small: true,
            dark: false,
            onPressed: () => openHeartPage(context, PraisePage.also(childId, story)),
          ),
        ],
      ),
    );
  }
}

/// 칭찬 카드 쓰기. 글이 먼저, 하트는 맨 마지막.
class PraisePage extends ConsumerStatefulWidget {
  const PraisePage({
    super.key,
    required this.childId,
    this.about,
    this.power,
    this.replyTo,
    this.hearts = true,
  });

  /// 이야기에 칭찬 카드로 답하기
  PraisePage.of(String childId, Story s, {Key? key})
    : this(
        key: key,
        childId: childId,
        about: '${s.kind.label} · ${s.text}',
        power: s.power,
        replyTo: s.id,
        // 자랑에 하트를 붙이면 하트를 받으려고 자랑하게 된다(PLAN 1-1장).
        hearts: s.kind != StoryKind.brag,
      );

  /// 다른 부모가 이미 답한 이야기에 카드를 한 장 더. 먼저 보낸 답을 덮지 않게 잇지 않는다.
  PraisePage.also(String childId, Story s, {Key? key})
    : this(
        key: key,
        childId: childId,
        about: '${s.kind.label} · ${s.text}',
        power: s.power,
        hearts: s.kind != StoryKind.brag,
      );
  final String childId;

  /// 무엇에 대한 칭찬인지(위에 보여 준다)
  final String? about;
  final int? power;
  final String? replyTo;
  final bool hearts;

  @override
  ConsumerState<PraisePage> createState() => _PraisePageState();
}

class _PraisePageState extends ConsumerState<PraisePage> {
  final _message = TextEditingController();
  late int? _power = widget.power;
  int _hearts = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// 예시 문구를 골라 그대로 넣는다. 직접 쓴 글이 있으면 지우지 않고 이어 붙인다.
  Future<void> _pick() async {
    FocusManager.instance.primaryFocus?.unfocus();
    (HeartPower?, String)? chosen;
    await showHeartSheet(
      context,
      _PraiseLines(
        childId: widget.childId,
        power: HeartPower.of(_power),
        onPick: (power, line) => chosen = (power, line),
      ),
    );
    if (!mounted) return;
    final (power, line) = chosen ?? (null, null);
    if (line == null) return;
    final now = _message.text;
    if (now.trim().isEmpty || isBareStarter(now) || isPraiseLine(now)) _message.clear();
    insertText(_message, line);
    if (power != null) setState(() => _power = power.no);
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .praise(
            widget.childId,
            message: _message.text,
            hearts: _hearts,
            power: _power,
            replyTo: widget.replyTo,
            by: editorName(ref),
          ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    popFox(context, const ['칭찬 카드를 보냈어요', '제가 잘 전해 줄게요!', '받으면 정말 좋아할 거예요']);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => HeartFormPage(
    title: '칭찬 카드',
    gap: AppGap.md, // 하트 고르는 칸까지 한 화면에
    action: _hearts == 0 ? '카드 보내기' : '하트 $_hearts개와 보내기',
    dirty: _message.text.trim().isNotEmpty,
    onAction: _busy || _message.text.trim().isEmpty || isBareStarter(_message.text) ? null : _send,
    children: [
      if (widget.about != null)
        LifeCard(
          color: LifeColors.fog,
          child: Text(
            widget.about!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: lifeText(AppText.bodyLg),
          ),
        ),
      TextField(
        controller: _message,
        minLines: 2,
        maxLines: 6,
        maxLength: 300,
        style: lifeText(AppText.titleLg, height: 1.5),
        decoration: const InputDecoration(
          hintText: '눈으로 본 것을 그대로 적어 주세요.\n아래에서 골라 넣어도 돼요.',
          counterText: '',
        ),
      ),
      StarterChips(
        praiseStarters(HeartPower.of(_power)),
        controller: _message,
        color: LifeColors.heartBgTop,
        leading: ActionChip(
          label: Text('예시 ${praiseLines(HeartPower.of(_power)).length}개'),
          labelStyle: lifeText(AppText.body, weight: FontWeight.w800, color: Colors.white),
          backgroundColor: LifeColors.ink,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onPressed: _pick,
        ),
      ),
      Text('어떤 힘인가요? (안 골라도 돼요)', style: lifeText(AppText.title, weight: FontWeight.w800)),
      PowerPicker(value: _power, onChanged: (v) => setState(() => _power = v)),
      if (widget.hearts) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                '특별히 칭찬하고 싶을 때 하트',
                style: lifeText(AppText.title, weight: FontWeight.w800),
              ),
            ),
            IconButton.filledTonal(
              tooltip: '하트 빼기',
              onPressed: _hearts == 0 ? null : () => setState(() => _hearts--),
              icon: const Icon(Icons.remove),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 76),
              child: Center(
                child: HeartCount(_hearts, size: AppText.numLg, icon: PixelSize.md),
              ),
            ),
            IconButton.filledTonal(
              tooltip: '하트 더하기',
              onPressed: () => setState(() => _hearts++),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppGap.sm,
          children: [
            for (final n in const [0, 3, 5, 10])
              ChoiceChip(
                label: Text(n == 0 ? '글만' : '$n개'),
                selected: _hearts == n,
                onSelected: (_) => setState(() => _hearts = n),
              ),
          ],
        ),
      ],
    ],
  );
}

/// 예시 문구 고르기. 힘을 고르면 그 힘의 문구가 나온다. 이미 보낸 문구는 맨 아래로 간다.
class _PraiseLines extends ConsumerStatefulWidget {
  const _PraiseLines({required this.childId, required this.power, required this.onPick});
  final String childId;
  final HeartPower? power;
  final void Function(HeartPower? power, String line) onPick;

  @override
  ConsumerState<_PraiseLines> createState() => _PraiseLinesState();
}

class _PraiseLinesState extends ConsumerState<_PraiseLines> {
  late HeartPower? _power = widget.power;

  @override
  Widget build(BuildContext context) {
    final sent = {for (final c in ref.watch(praiseCardsProvider(widget.childId))) c.message};
    final all = praiseLines(_power);
    final lines = [...all.where((l) => !sent.contains(l)), ...all.where(sent.contains)];
    final sub = lifeText(AppText.label, color: LifeColors.sub);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('예시 문구', style: lifeText(AppText.heading, weight: FontWeight.w800)),
        const SizedBox(height: AppGap.sm),
        PowerPicker(value: _power?.no, onChanged: (v) => setState(() => _power = HeartPower.of(v))),
        const SizedBox(height: AppGap.sm),
        Text(
          _power == null
              ? '어디에나 어울리는 문구예요. 누르면 카드에 들어가요.'
              : '‘${_power!.title}’ 문구예요. 누르면 카드에 들어가요.',
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
        for (final l in lines)
          InkWell(
            onTap: () {
              widget.onPick(_power, l);
              Navigator.pop(context);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  Expanded(child: Text(l, style: lifeText(AppText.titleLg, height: 1.35))),
                  if (sent.contains(l)) Text('보냈어요', style: sub),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
