import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/dday.dart';
import '../../data/heart_prompts.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/heart_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/life_art.dart';
import '../life_shell.dart';
import 'child_view.dart';
import 'dday_screen.dart';
import 'did_sheet.dart';
import 'heart_shell.dart';
import 'heart_widgets.dart';
import 'shop_screen.dart';
import 'story_screen.dart';

/// 아이 '오늘'. 일반 폰(360×740)에서 스크롤 없이 다 보여야 한다(DESIGN-BRIEF 2-1).
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  /// 고른 날. null이면 오늘(자정이 지나면 저절로 새 오늘을 따라간다).
  DateTime? _picked;

  /// 점검표에서 누르고 온 할 일(테를 둘러 준다). 체크하거나 날을 바꾸면 사라진다.
  String? _focusId;

  @override
  void initState() {
    super.initState();
    final focus = ref.read(todayFocusProvider);
    if (focus == null) return;
    _picked = focus.date == ref.read(todayProvider) ? null : focus.date;
    _focusId = focus.taskId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(todayFocusProvider.notifier).state = null;
    });
  }

  /// 여섯 가지 힘에서 고른 탭. null이면 전체 통계.
  HeartPower? _power;

  /// 본문 높이가 이만큼 되면 더 자세히 보여 준다.
  static const _storyRoom = 676.0;
  static const _powersRoom = 730.0;
  static const _lowRow = 40.0; // 낮은 칸 하나와 틈
  static const _twoRows = 122.0; // 보통 칸 두 줄

  String get _id => widget.child.id;

  /// 부모가 '아이 기록'으로 볼 때는 보기만 한다.
  bool get _isChild => ref.watch(settingsProvider.select((s) => s.isChild));

  void _goStory() => goChildTab(ref, heartStoryTab);

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final oldest = DateTime(today.year, today.month, today.day - 6);
    final picked = _picked;
    final date = picked == null || picked.isBefore(oldest) || picked.isAfter(today)
        ? today
        : picked;
    final day = ref.watch(heartDayViewProvider((childId: _id, date: date)));

    // 폰마다 화면 길이가 다르다. 길면 이야기 카드와 여섯 가지 힘을 더 자세히 보여 주고,
    // 그래도 남는 높이는 마지막 칸이 채운다.
    return LayoutBuilder(
      builder: (context, box) {
        final tight = box.maxHeight < 600;
        // 기본 할 일은 더 누르지 않아도 모두 보인다. 다섯 개부터는 칸을 낮추고,
        // 그래도 더 쓰는 높이만큼 다른 칸은 더 긴 폰에서만 펼친다.
        final rows = ((day?.basics.length ?? 0) + 1) ~/ 2;
        final more = rows > 2;
        final height = box.maxHeight - (more ? rows * _lowRow - _twoRows : 0);
        final powers = height >= _powersRoom;
        // 할 일이 세 줄이고 여섯 힘도 펼쳤으면, 이야기 카드는 자리가 더 남을 때만 펼친다.
        final story = height >= (more && powers ? _powersRoom + 50 : _storyRoom);
        return HeartBody(
          gap: tight ? AppGap.snug : AppGap.cozy,
          fillHeight: box.maxHeight,
          children: [
            _header(date, date == today),
            _week(today, date),
            _praise(small: tight),
            _story(today, roomy: story, thin: tight && more),
            if (day != null) _basics(day, date, date == today, small: tight, low: more),
            if (date == today) _challenge(today, thin: tight && more),
            if (day != null) _powers(day, date, roomy: powers) else const SizedBox.shrink(),
          ],
        );
      },
    );
  }

  Widget _header(DateTime date, bool isToday) {
    final balance = ref.watch(heartBalanceProvider(_id)).valueOrNull ?? 0;
    final money = ref.watch(summaryProvider(_id)).valueOrNull?['balance'];
    final caption = lifeText(AppText.caption, color: LifeColors.sub);
    return Row(
      children: [
        Text(
          isToday ? '오늘' : '${weekdayOf(date)}요일',
          style: lifeText(AppText.numMd, weight: FontWeight.w900),
        ),
        const SizedBox(width: AppGap.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _date(date),
              // 'D-123'처럼 세 자리면 좁은 폰에서 넘쳐서, 모자란 만큼만 줄인다.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: _dday(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppGap.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('내 하트', style: caption),
            HeartCount(balance, size: AppText.heading),
          ],
        ),
        // 하트와 돈은 다른 것이라 선을 그어 나눈다.
        Container(
          width: 1,
          height: 28,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          color: LifeColors.sub.withValues(alpha: 0.35),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => ref.read(appModeProvider.notifier).state = AppMode.money,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('내 돈 ›', style: caption),
              // 잔액이 길거나 글씨를 크게 키운 폰에서도 날짜 자리를 밀어내지 않게
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    money == null ? '…' : formatWon(money),
                    style: lifeText(AppText.heading, weight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 날짜. 가족 시간표를 이어 두었으면 누를 때 Time이 열린다.
  Widget _date(DateTime date) {
    final text = '${date.month}월 ${date.day}일';
    if (!ref.watch(scheduleOnProvider)) {
      return Text(text, maxLines: 1, style: lifeText(AppText.body, color: LifeColors.sub));
    }
    return Semantics(
      button: true,
      label: '$text, 가족 시간표 보기',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => ref.read(appModeProvider.notifier).state = AppMode.time,
        child: Text(
          '📅 $text ›',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: lifeText(AppText.body, weight: FontWeight.w800),
        ),
      ),
    );
  }

  /// 고른(없으면 가장 가까운) 기다리는 날. 누르면 모두 보고, 보여 줄 날을 고르거나 새로 넣는다.
  Widget _dday() {
    final today = ref.watch(todayProvider);
    final day = ref.watch(shownDDayProvider(_id));
    final style = lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () => openHeartPage(context, DDayPage(childId: _id)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              day?.title ?? '기다리는 날',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          Text(day == null ? ' ›' : ' ${ddayLabel(day.left(today))}', maxLines: 1, style: style),
        ],
      ),
    );
  }

  /// 오늘까지 7일. 달력 한 주(월~일)로 끊으면 월요일 아침에 어제 체크를 못 고친다.
  Widget _week(DateTime today, DateTime selected) => LifeCard(
    color: Colors.white.withValues(alpha: 0.65),
    padding: const EdgeInsets.all(AppGap.xs),
    child: Row(
      children: [
        for (var i = 6; i >= 0; i--)
          Expanded(
            child: _dayCell(DateTime(today.year, today.month, today.day - i), selected, today),
          ),
      ],
    ),
  );

  Widget _dayCell(DateTime d, DateTime selected, DateTime today) {
    final on = d == selected;
    return Semantics(
      selected: on,
      button: true,
      label: dayLabel(d),
      excludeSemantics: true,
      child: Material(
        color: on ? LifeColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => setState(() {
            _picked = d == today ? null : d;
            _focusId = null;
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Text(
                  weekdayOf(d),
                  style: lifeText(AppText.caption, color: on ? Colors.white : LifeColors.sub),
                ),
                Text(
                  '${d.day}',
                  style: lifeText(
                    AppText.title,
                    weight: FontWeight.w800,
                    color: on ? Colors.white : LifeColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 이루어진 소원이 있으면 그것부터(자리는 하나라 화면이 길어지지 않는다).
  Widget _praise({required bool small}) {
    // 새 카드인지는 아이 폰에만 남아 있어서, 부모에게는 가장 최근 카드를 보여 준다.
    final granted = _isChild ? ref.watch(grantedWishesProvider(_id)).firstOrNull : null;
    if (granted != null) return GrantedWishCard(granted);
    if (_isChild) {
      final opened = ref.watch(openedCardsProvider);
      final tickets = ref
          .watch(giftTicketsProvider(_id))
          .where((t) => !opened.contains(HeartService.giftBundle(t)))
          .toList();
      if (tickets.isNotEmpty) {
        final t = tickets.first, bundle = HeartService.giftBundle(t);
        final n = tickets.where((x) => HeartService.giftBundle(x) == bundle).length;
        final words = HeartService.giftWords(t);
        return CheerCard(
          small: '${t.author}가 특별 뽑기권 $n장을 줬어!',
          big: words.isEmpty ? '하트 게임에서 쓸 수 있어' : words,
          mark: bundle,
        );
      }
      final gift = ref.watch(
        weekendGiftProvider((childId: _id, monday: mondayOf(ref.watch(todayProvider)))),
      );
      final mark = '${gift?.id}_${gift?.items.join()}';
      if (gift != null && !ref.watch(openedCardsProvider).contains(mark)) {
        return CheerCard(small: '주말 선물이 정해졌어!', big: gift.items.join(', '), mark: mark);
      }
    }
    final fresh = _isChild ? ref.watch(newCardsProvider(_id)) : const <HeartNote>[];
    // 금요일 저녁부터는 가족회의 준비를 알린다. 새 칭찬 카드만 먼저 읽게 한다.
    if (_isChild && fresh.isEmpty && ref.watch(needsPitchProvider(_id))) {
      return _greeting(
        FoxFace.encourage,
        '가족회의 준비할 시간이야!',
        '이번 주에 뭘 했는지 돌아보자',
        small: small,
        onTap: () => goChildTab(ref, heartFamilyTab),
      );
    }
    final latest = fresh.firstOrNull ?? ref.watch(praiseCardsProvider(_id)).firstOrNull;
    // 기다리던 날이 오면 읽은 카드 대신 축하한다. 새 칭찬 카드가 있으면 그것이 먼저다.
    final today = ref.watch(todayProvider);
    final party = [
      for (final d in ref.watch(ddaysProvider(_id)))
        if (d.left(today) == 0) d.title,
    ];
    if (fresh.isEmpty && party.isNotEmpty) {
      return _greeting(
        FoxFace.cheer,
        '드디어 오늘!',
        '${party.join(', ')}!',
        small: small,
        onTap: () => openHeartPage(context, DDayPage(childId: _id)),
      );
    }
    final (top, bottom) = latest == null
        ? ('안녕!', '칭찬 카드가 오면 여기서 알려 줄게')
        : fresh.isNotEmpty
        ? ('새 칭찬 카드 ${fresh.length}장', '눌러서 펼쳐 봐!')
        : ('${latest.author}의 칭찬 카드', latest.message);
    return _greeting(
      fresh.isNotEmpty ? FoxFace.cheer : FoxFace.normal,
      top,
      bottom,
      small: small,
      onTap: latest == null ? _goStory : () => openPraiseCard(context, ref, latest),
    );
  }

  final _cast = FoxCast();
  static const _hello = ['안녕! 나 불렀어?', '오늘은 뭐 하고 놀았어?', '히히, 간지러워!', '네 이야기도 들려줘!'];

  /// 친구는 카드 위로 고개를 내민다. 친구를 누르면 크게 튀어나온다.
  Widget _greeting(
    FoxFace face,
    String top,
    String bottom, {
    required bool small,
    required VoidCallback onTap,
  }) {
    final height = small ? 40.0 : 48.0, big = height + 18;
    final card = LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(width: big, height: height),
          const SizedBox(width: AppGap.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  top,
                  style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                ),
                Text(
                  bottom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
        ],
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          left: 6,
          bottom: 2,
          child: Semantics(
            button: true,
            label: '친구 부르기',
            child: GestureDetector(
              onTap: () => popFox(context, _hello, face: face, cast: _cast),
              child: Fox(face, size: big, cast: _cast),
            ),
          ),
        ),
      ],
    );
  }

  Widget _basics(
    DayView day,
    DateTime date,
    bool isToday, {
    required bool small,
    required bool low,
  }) {
    final list = day.basics;
    final done = day.doneIn(list);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          '기본 할 일',
          trailing: InkWell(
            onTap: () => showHeartSheet(context, DaySheet(childId: _id, date: date)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  day.rest ? '쉼' : '$done / ${list.length}',
                  style: lifeText(AppText.body, weight: FontWeight.w800),
                ),
                if (list.isNotEmpty && !day.rest) ...[
                  const SizedBox(width: AppGap.snug),
                  SizedBox(width: 40, child: LifeBar(done / list.length)),
                ],
                const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
              ],
            ),
          ),
          action: _canAdd(date) ? _didButton(date) : null,
        ),
        const SizedBox(height: AppGap.xxs),
        if (day.rest)
          _note('푹 쉬는 날이에요.')
        else if (list.isEmpty)
          switch ((isToday, _isChild)) {
            (true, true) => _note('아직 할 일이 없어요. 엄마 아빠가 넣어 줄 거예요.'),
            (true, false) => _note('오늘 할 일이 없어요. 눌러서 넣어 주세요 ›', onTap: _goTasks),
            _ => _note('이날은 할 일이 없어요.'),
          }
        else
          for (var i = 0; i < list.length; i += 2) ...[
            if (i > 0) SizedBox(height: low ? AppGap.xs : AppGap.sm),
            Row(
              children: [
                Expanded(child: _task(list[i], day, date, small, low)),
                const SizedBox(width: AppGap.sm),
                Expanded(
                  child: i + 1 < list.length
                      ? _task(list[i + 1], day, date, small, low)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
      ],
    );
  }

  bool _canAdd(DateTime date) => _isChild && childCanEdit(date, DateTime.now());

  /// 정해 둔 할 일에 없는 일을 했을 때
  Widget _didButton(DateTime date) => LifeCard(
    color: LifeColors.lav,
    radius: AppRadius.xl,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    onTap: () => showDidSheet(context, _id, date, power: _power?.no),
    child: Text(
      '+ 또 한 일',
      maxLines: 1,
      style: lifeText(AppText.label, weight: FontWeight.w800, color: Colors.white),
    ),
  );

  List<HeartNote> _dids(DateTime date) => [
    for (final n in ref.watch(didsProvider(_id)))
      if (dayOf(n.date) == date) n,
  ];

  /// 부모의 '할 일·소원' 탭
  void _goTasks() => ref.read(heartTabIndexProvider.notifier).state = parentTasksTab;

  Widget _note(String text, {VoidCallback? onTap}) => LifeCard(
    onTap: onTap,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: lifeText(AppText.body, color: LifeColors.sub),
    ),
  );

  Widget _task(DayTask t, DayView day, DateTime date, bool small, bool low) {
    final done = day.done.contains(t.id);
    final time = (ref.watch(heartTasksProvider(_id)).valueOrNull ?? const <HeartTask>[])
        .where((x) => x.id == t.id)
        .firstOrNull
        ?.timeLabel;
    final focused = t.id == _focusId;
    final card = Semantics(
      checked: done,
      child: LifeCard(
        color: focused ? LifeColors.warm : Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: low ? 2 : 4),
        radius: AppRadius.md,
        onTap: () {
          if (focused) setState(() => _focusId = null);
          asChild(context, ref, () => toggleTask(context, ref, _id, date, t, day))();
        },
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: low ? 32 : small ? 40 : 46),
          child: Row(
            children: [
              PixelIcon(
                taskIcon(t.title, power: t.power),
                size: low ? PixelSize.sm : PixelSize.md,
              ),
              const SizedBox(width: AppGap.snug),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (time != null)
                      Text(time, style: lifeText(AppText.caption, color: LifeColors.sub)),
                    Text(
                      t.title,
                      maxLines: time == null ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: lifeText(AppText.body, weight: FontWeight.w700, height: low ? 1.2 : 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppGap.xs),
              TickMark(done),
            ],
          ),
        ),
      ),
    );
    if (!focused) return card;
    return DecoratedBox(
      key: const Key('focusedTask'),
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: LifeColors.fire, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: card,
    );
  }

  /// 오늘의 도전 하나. 해 봤으면 체크하고, 어땠는지는 쓰고 싶을 때만 쓴다.
  Widget _challenge(DateTime today, {required bool thin}) {
    final (power, text) = pickOfDay(dailyChallenges, today);
    final (tint, ink) = powerColors(power);
    final told = ref
        .watch(storiesProvider(_id))
        .any((s) => dayOf(s.date) == today && splitChallenge(s.text).challenge == text);
    final done = told || _dids(today).any((n) => n.message == text);
    Future<void> tick() async {
      final added = await toggleDidText(context, ref, _id, today, text, power.no);
      if (added && mounted) await askStory(context, _id, power: power.no, what: text);
    }

    return LifeCard(
      color: tint,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: thin ? 6 : 10),
      onTap: told ? _goStory : asChild(context, ref, tick),
      child: Row(
        children: [
          PixelIcon(power.icon, size: PixelSize.lg),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? '오늘의 도전 · 해냈어!' : '오늘의 도전 · 해 봤으면 체크',
                  style: lifeText(AppText.label, weight: FontWeight.w800, color: ink),
                ),
                Text(
                  keepWords(text),
                  semanticsLabel: text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.title, weight: FontWeight.w800, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppGap.sm),
          TickMark(done),
        ],
      ),
    );
  }

  /// 오늘의 이야기. 아이가 직접 하는 일 가운데 가장 중요해서 할 일보다 위에, 가장 진하게 둔다.
  Widget _story(DateTime today, {required bool roomy, required bool thin}) {
    final stories = ref.watch(storiesProvider(_id));
    final wrote = stories.where((s) => dayOf(s.date) == today).length;
    final question = pickOfDay(dailyQuestions, today);
    final answered = answeredQuestion(stories, today, question);
    final text = answered ? '오늘의 질문에 답했어!' : question;
    void write(StoryKind k, {String? question}) => asChild(
      context,
      ref,
      () => openHeartPage(context, StoryPage(childId: _id, kind: k, question: question)),
    )();
    return LifeCard(
      color: LifeColors.lav,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: thin ? 6 : 12),
      onTap: answered ? _goStory : () => write(StoryKind.mind, question: question),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PixelIcon('act_mind', size: PixelSize.lg),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wrote == 0 ? '오늘의 이야기 · 새 스티커 받기' : '오늘의 이야기 · $wrote개 남겼어',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: Colors.white),
                    ),
                    Text(
                      keepWords(text),
                      semanticsLabel: text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: lifeText(
                        AppText.titleLg,
                        weight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppGap.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Text(
                  answered ? '더 쓰기' : '답하기',
                  style: lifeText(AppText.body, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (roomy) ...[
            const SizedBox(height: AppGap.cozy),
            Row(
              children: [
                for (final (i, k) in const [
                  StoryKind.english,
                  StoryKind.reading,
                  StoryKind.mind,
                  StoryKind.brag,
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: AppGap.snug),
                  Expanded(
                    child: LifeCard(
                      radius: AppRadius.md,
                      color: LifeColors.heartBgTop,
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                      onTap: () => write(k),
                      child: Column(
                        children: [
                          PixelIcon(k.icon, size: PixelSize.sm),
                          Text(
                            k.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: lifeText(AppText.label, weight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 여섯 가지 힘. 처음에는 전체 통계, 탭을 누르면 그 힘의 할 일이나 이야기가 바로 나온다.
  /// 화면이 긴 폰에서는 이 칸이 바닥까지 늘어난다.
  Widget _powers(DayView day, DateTime date, {required bool roomy}) {
    final power = _power;
    return LifeCard(
      padding: const EdgeInsets.all(AppGap.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _powerTab(null, '전체'),
              for (final p in HeartPower.values) _powerTab(p, p.short),
            ],
          ),
          const SizedBox(height: AppGap.xs),
          Expanded(
            child: power == null
                ? (roomy ? _overview(day, date) : _overviewLine(day, date))
                : Padding(
                    padding: const EdgeInsets.all(AppGap.xs),
                    child: power.byStory
                        ? _powerStories(power, day, date)
                        : _powerTasks(power, day, date),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _powerTab(HeartPower? p, String label) {
    final on = p == _power;
    return Expanded(
      child: Semantics(
        selected: on,
        button: true,
        child: LifeCard(
          radius: AppRadius.sm,
          color: on ? LifeColors.ink : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 8),
          onTap: () => setState(() => _power = p),
          child: Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: lifeText(
              AppText.label,
              weight: FontWeight.w800,
              color: on ? Colors.white : LifeColors.ink,
            ),
          ),
        ),
      ),
    );
  }

  /// 힘 하나의 요약: 할 일은 '1/2'와 그 비율, 할 일이 없는 마음 셋은 이번 주 이야기 수(비율 없음)
  ({String text, bool some, double ratio}) _stat(HeartPower p, DayView day, DateTime date) {
    // 마음 셋에 부모가 넣은 할 일이 없으면 이야기 수를 보여 준다.
    if (p.byStory && day.ofPower(p).isEmpty) {
      final n = ref.watch(powerStoriesProvider((childId: _id, power: p.no))).length;
      return (text: n > 0 ? '$n개' : '들려줘', some: n > 0, ratio: 0);
    }
    return _ratio(day.ofPower(p), day, _dids(date).where((n) => n.power == p.no).length);
  }

  /// [extra]는 정해 둔 할 일 말고 더 한 일. '1/2 +1'로 보인다.
  ({String text, bool some, double ratio}) _ratio(List<DayTask> tasks, DayView day, int extra) {
    if (extra > 0) {
      final base = day.rest || tasks.isEmpty ? '' : '${day.doneIn(tasks)}/${tasks.length} ';
      return (
        text: '$base+$extra',
        some: true,
        ratio: base.isEmpty ? 1 : day.doneIn(tasks) / tasks.length,
      );
    }
    if (day.rest) return (text: '쉼', some: false, ratio: 0);
    if (tasks.isEmpty) return (text: '–', some: false, ratio: 0);
    final done = day.doneIn(tasks);
    return (text: '$done/${tasks.length}', some: done > 0, ratio: done / tasks.length);
  }

  TextStyle _statStyle(bool some) => lifeText(
    AppText.label,
    weight: FontWeight.w800,
    color: some ? LifeColors.lav : LifeColors.sub,
  );

  /// 짧은 화면의 전체 통계: 탭 바로 아래에 힘마다 아이콘과 숫자 한 줄
  Widget _overviewLine(DayView day, DateTime date) {
    final all = _ratio(
      [for (final p in HeartPower.values) ...day.ofPower(p)],
      day,
      _dids(date).length,
    );
    Widget cell(String icon, ({String text, bool some, double ratio}) s, [HeartPower? p]) =>
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: p == null ? null : () => setState(() => _power = p),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PixelIcon(icon, size: PixelSize.sm),
                Text(s.text, maxLines: 1, style: _statStyle(s.some)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        cell('day_record', all),
        for (final p in HeartPower.values) cell(p.icon, _stat(p, day, date), p),
      ],
    );
  }

  /// 긴 화면의 전체 통계: 이름과 막대까지. 왼쪽은 할 일 셋, 오른쪽은 마음 셋.
  Widget _overview(DayView day, DateTime date) => Column(
    children: [
      for (final (a, b) in const [
        (HeartPower.self, HeartPower.others),
        (HeartPower.first, HeartPower.challenge),
        (HeartPower.health, HeartPower.siblings),
      ])
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _overviewCell(a, day, date)),
              Expanded(child: _overviewCell(b, day, date)),
            ],
          ),
        ),
    ],
  );

  Widget _overviewCell(HeartPower p, DayView day, DateTime date) {
    final s = _stat(p, day, date);
    final stories = p.byStory && day.ofPower(p).isEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () => setState(() => _power = p),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            PixelIcon(p.icon, size: PixelSize.sm),
            const SizedBox(width: AppGap.sm),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.body, weight: FontWeight.w800),
                        ),
                      ),
                      if (!stories) Text(s.text, style: _statStyle(s.some)),
                    ],
                  ),
                  if (stories)
                    Text(s.some ? '이번 주 ${s.text}' : s.text, maxLines: 1, style: _statStyle(s.some))
                  else ...[
                    const SizedBox(height: AppGap.xs),
                    LifeBar(s.ratio),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 둘씩 나란히
  Widget _pairs(List<Widget> tiles) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < tiles.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppGap.snug),
        Row(
          children: [
            Expanded(child: tiles[i]),
            const SizedBox(width: AppGap.snug),
            Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink()),
          ],
        ),
      ],
    ],
  );

  Widget _powerTile(String title, Widget trailing, VoidCallback? onTap, {int lines = 1}) =>
      LifeCard(
        color: LifeColors.fog,
        radius: AppRadius.md,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: lines,
                overflow: TextOverflow.ellipsis,
                style: lifeText(AppText.body, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: AppGap.xs),
            trailing,
          ],
        ),
      );

  Widget _powerTasks(HeartPower p, DayView day, DateTime date) {
    final tasks = day.ofPower(p);
    final did = {for (final n in _dids(date)) n.message};
    final canAdd = _canAdd(date);
    // 전에 한 일은 두 개까지만 두고(한 번 누르면 적힌다), 그날 한 일은 모두 보여 준다.
    final recent = ref.watch(recentDidsProvider(_id)).where((n) => n.power == p.no).toList();
    final today = recent.where((n) => did.contains(n.message)).toList();
    final again = canAdd
        ? recent.where((n) => !did.contains(n.message)).take(2).toList()
        : const <HeartNote>[];
    if (day.rest || (tasks.isEmpty && day.none.isEmpty && !canAdd && today.isEmpty)) {
      final add = !day.rest && !_isChild;
      return InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: add ? _goTasks : null,
        child: Center(
          child: Text(
            day.rest
                ? '푹 쉬는 날이에요.'
                : add
                ? '‘${p.label}’에 정해 둔 할 일이 없어요.\n눌러서 넣어 주세요 ›'
                : '여기에는 정해 둔 할 일이 없어.',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.4),
          ),
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pairs([
          for (final t in tasks)
            Semantics(
              checked: day.done.contains(t.id),
              child: _powerTile(
                t.title,
                TickMark(day.done.contains(t.id)),
                asChild(context, ref, () => toggleTask(context, ref, _id, date, t, day)),
              ),
            ),
          for (final t in tasks)
            if (canAdd && canBeNone(t.title) && !day.done.contains(t.id))
              _powerTile(
                '숙제가 없었어',
                const TickMark(false),
                () => toggleNone(context, ref, _id, date, t, true),
              ),
          for (final t in day.none.where((t) => t.power == p.no))
            Semantics(
              checked: true,
              child: _powerTile(
                '숙제가 없었어',
                const TickMark(true),
                canAdd ? () => toggleNone(context, ref, _id, date, t, false) : null,
              ),
            ),
          if (canAdd)
            _powerTile(
              '+ 또 한 일 적기',
              const SizedBox(height: 22),
              () => showDidSheet(context, _id, date, power: p.no),
            ),
        ]),
        // 아이가 쓴 문장은 길어서 한 줄을 통째로 쓴다.
        for (final n in [...today, ...again]) ...[
          const SizedBox(height: AppGap.snug),
          Semantics(
            checked: did.contains(n.message),
            child: _powerTile(
              n.message,
              TickMark(did.contains(n.message)),
              canAdd ? () => toggleDid(context, ref, _id, date, n) : null,
              lines: 2,
            ),
          ),
        ],
      ],
    );
  }

  /// 마음 힘(마음 헤아리기·도전하기·사이좋게): 부모가 넣은 일은 체크하고, 어땠는지 이야기로 남긴다.
  /// 넣은 일이 없으면 이번 주 이야기를 보여 준다.
  Widget _powerStories(HeartPower p, DayView day, DateTime date) {
    final notes = ref.watch(powerStoriesProvider((childId: _id, power: p.no)));
    final tries = day.rest ? const <DayTask>[] : day.ofPower(p);
    final write = asChild(
      context,
      ref,
      () => openHeartPage(context, StoryPage(childId: _id, kind: StoryKind.brag, power: p.no)),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tries.isNotEmpty)
          _pairs([
            for (final t in tries)
              Semantics(
                checked: day.done.contains(t.id),
                child: _powerTile(
                  t.title,
                  TickMark(day.done.contains(t.id)),
                  asChild(context, ref, () => toggleTask(context, ref, _id, date, t, day)),
                ),
              ),
          ])
        else
          Text(
            notes.isEmpty
                ? '이번 주에는 아직 이야기가 없어. 작은 일도 좋아!'
                : splitChallenge(notes.first.message).text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: notes.isEmpty
                ? lifeText(AppText.body, color: LifeColors.sub)
                : lifeText(AppText.bodyLg, weight: FontWeight.w700),
          ),
        const SizedBox(height: AppGap.snug),
        Row(
          children: [
            if (notes.isNotEmpty) ...[
              Expanded(
                child: PillButton(
                  '이번 주 ${notes.length}개 보기',
                  small: true,
                  dark: false,
                  onPressed: () => showHeartSheet(context, _PowerStories(childId: _id, power: p)),
                ),
              ),
              const SizedBox(width: AppGap.sm),
            ],
            Expanded(child: PillButton('이야기 남기기', small: true, onPressed: write)),
          ],
        ),
      ],
    );
  }
}

/// 마음 힘 하나의 이번 주 이야기와 칭찬 전부
class _PowerStories extends ConsumerWidget {
  const _PowerStories({required this.childId, required this.power});
  final String childId;
  final HeartPower power;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(powerStoriesProvider((childId: childId, power: power.no)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PixelIcon(power.icon, size: PixelSize.lg),
            const SizedBox(width: AppGap.sm),
            Expanded(
              child: Text(power.title, style: lifeText(AppText.heading, weight: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: AppGap.md),
        if (notes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '이번 주에는 아직 이야기가 없어. 작은 일도 좋아!',
              style: lifeText(AppText.bodyLg, color: LifeColors.sub),
            ),
          ),
        for (final n in notes)
          if (n.kind == 'praise')
            PraiseLine(n)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  PixelIcon(power.icon, size: PixelSize.sm),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(
                    child: Text(
                      n.message,
                      style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                    ),
                  ),
                  Text('내 이야기', style: lifeText(AppText.label, color: LifeColors.sub)),
                ],
              ),
            ),
        const SizedBox(height: AppGap.lg),
        if (ref.watch(settingsProvider.select((s) => s.isChild)))
          PillButton(
            '이야기 남기기',
            onPressed: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      StoryPage(childId: childId, kind: StoryKind.brag, power: power.no),
                ),
              );
            },
          ),
      ],
    );
  }
}
