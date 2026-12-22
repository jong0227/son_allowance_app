import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/heart_prompts.dart';
import '../../providers/database_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/life_art.dart';
import '../life_shell.dart';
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

  String get _id => widget.child.id;

  void _goStory() => ref.read(heartTabIndexProvider.notifier).state = heartStoryTab;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final oldest = DateTime(today.year, today.month, today.day - 6);
    final picked = _picked;
    final date = picked == null || picked.isBefore(oldest) || picked.isAfter(today)
        ? today
        : picked;
    final day = ref.watch(heartDayViewProvider((childId: _id, date: date)));

    return HeartBody(
      gap: AppGap.cozy,
      children: [
        _header(date, date == today),
        _week(today, date),
        _praise(),
        if (day != null) _basics(day, date, date == today),
        if (date == today) _challenge(today),
        if (day != null) _powers(day, date),
        _bottom(today),
      ],
    );
  }

  Widget _header(DateTime date, bool isToday) {
    final balance = ref.watch(heartBalanceProvider(_id)).valueOrNull ?? 0;
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    return Row(
      children: [
        Text(
          isToday ? '오늘' : '${weekdayOf(date)}요일',
          style: lifeText(AppText.numMd, weight: FontWeight.w900),
        ),
        const SizedBox(width: AppGap.sm),
        Expanded(child: Text('${date.month}월 ${date.day}일', maxLines: 1, style: sub)),
        Text('내 하트', style: sub),
        const SizedBox(width: AppGap.snug),
        HeartCount(balance, size: AppText.numLg, icon: PixelSize.sm),
      ],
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
          onTap: () => setState(() => _picked = d == today ? null : d),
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
  Widget _praise() {
    final granted = ref.watch(grantedWishesProvider(_id)).firstOrNull;
    if (granted != null) return GrantedWishCard(granted);
    final fresh = ref.watch(newCardsProvider(_id));
    final latest = fresh.firstOrNull ?? ref.watch(praiseCardsProvider(_id)).firstOrNull;
    final (top, bottom) = latest == null
        ? ('안녕!', '오늘 있었던 일을 들려줘')
        : fresh.isNotEmpty
        ? ('새 칭찬 카드 ${fresh.length}장', '눌러서 펼쳐 봐!')
        : ('${latest.author}의 칭찬 카드', latest.message);
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      onTap: latest == null ? _goStory : () => openPraiseCard(context, ref, latest),
      child: Row(
        children: [
          Fox(fresh.isNotEmpty ? FoxFace.cheer : FoxFace.normal, size: 48),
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
  }

  Widget _basics(DayView day, DateTime date, bool isToday) {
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
                if (list.length > 4)
                  Text('전체 보기  ', style: lifeText(AppText.label, color: LifeColors.sub)),
                Text(
                  day.rest ? '쉼' : '$done / ${list.length}',
                  style: lifeText(AppText.body, weight: FontWeight.w800),
                ),
                if (list.isNotEmpty && !day.rest) ...[
                  const SizedBox(width: AppGap.snug),
                  SizedBox(width: 56, child: LifeBar(done / list.length)),
                ],
                const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppGap.snug),
        if (day.rest)
          _note('푹 쉬는 날이에요.')
        else if (list.isEmpty)
          _note(isToday ? '아직 할 일이 없어요. 엄마 아빠가 넣어 줄 거예요.' : '이날은 할 일이 없어요.')
        else
          for (var i = 0; i < list.length && i < 4; i += 2) ...[
            if (i > 0) const SizedBox(height: AppGap.sm),
            Row(
              children: [
                Expanded(child: _task(list[i], day, date)),
                const SizedBox(width: AppGap.sm),
                Expanded(
                  child: i + 1 < list.length
                      ? _task(list[i + 1], day, date)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
      ],
    );
  }

  Widget _note(String text) => LifeCard(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: lifeText(AppText.body, color: LifeColors.sub),
    ),
  );

  Widget _task(DayTask t, DayView day, DateTime date) {
    final done = day.done.contains(t.id);
    final time = (ref.watch(heartTasksProvider(_id)).valueOrNull ?? const <HeartTask>[])
        .where((x) => x.id == t.id)
        .firstOrNull
        ?.timeLabel;
    return Semantics(
      checked: done,
      child: LifeCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        radius: AppRadius.md,
        onTap: () => toggleTask(context, ref, _id, date, t, day),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Row(
            children: [
              PixelIcon(taskIcon(t.title, power: t.power), size: PixelSize.md),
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
      ),
    );
  }

  /// 오늘의 도전 하나. 체크가 아니라 초대다: 해 봤으면 이야기로, 안 해도 표시가 없다.
  Widget _challenge(DateTime today) {
    final (power, text) = pickOfDay(dailyChallenges, today);
    final (tint, ink) = powerColors(power);
    final told = ref
        .watch(storiesProvider(_id))
        .any((s) => dayOf(s.date) == today && splitChallenge(s.text).challenge == text);
    return LifeCard(
      color: tint,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: told
          ? _goStory
          : () => openHeartPage(
              context,
              StoryPage(childId: _id, kind: StoryKind.brag, power: power.no, challenge: text),
            ),
      child: Row(
        children: [
          PixelIcon(power.icon, size: PixelSize.lg),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오늘의 도전',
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
          Text(
            told ? '들려줬어' : '해 봤어 ›',
            style: lifeText(AppText.body, weight: FontWeight.w800, color: ink),
          ),
        ],
      ),
    );
  }

  /// 여섯 가지 힘은 한 줄로. 자세한 것은 눌러서 본다.
  Widget _powers(DayView day, DateTime date) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: Row(
      children: [for (final p in HeartPower.values) Expanded(child: _power(p, day, date))],
    ),
  );

  Widget _power(HeartPower p, DayView day, DateTime date) {
    final String status;
    final bool some;
    if (p.byStory) {
      final n = ref.watch(powerStoriesProvider((childId: _id, power: p.no))).length;
      some = n > 0;
      status = some ? '$n개' : '들려줘';
    } else {
      final tasks = day.ofPower(p);
      final done = day.doneIn(tasks);
      some = done > 0;
      status = tasks.isEmpty || day.rest ? '–' : '$done/${tasks.length}';
    }
    return Semantics(
      button: true,
      label: '${p.label} $status',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => showHeartSheet(
          context,
          p.byStory
              ? _PowerStories(childId: _id, power: p)
              : DaySheet(childId: _id, date: date, only: p),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              PixelIcon(p.icon, size: PixelSize.sm),
              const SizedBox(height: AppGap.xxs),
              Text(p.short, maxLines: 1, style: lifeText(AppText.label, weight: FontWeight.w800)),
              Text(
                status,
                maxLines: 1,
                style: lifeText(
                  AppText.caption,
                  weight: FontWeight.w700,
                  color: some ? LifeColors.lav : LifeColors.sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// [오늘의 이야기 | 내 돈]
  Widget _bottom(DateTime today) {
    final wrote = ref.watch(storiesProvider(_id)).where((s) => dayOf(s.date) == today).length;
    final money = ref.watch(summaryProvider(_id)).valueOrNull?['balance'];
    return Row(
      children: [
        Expanded(
          child: _tile('act_english', '오늘의 이야기', wrote == 0 ? '써 볼까?' : '$wrote개 남겼어', _goStory),
        ),
        const SizedBox(width: AppGap.sm),
        Expanded(
          child: _tile(
            'coin',
            '내 돈',
            money == null ? '…' : formatWon(money),
            () => ref.read(appModeProvider.notifier).state = AppMode.money,
          ),
        ),
      ],
    );
  }

  Widget _tile(String icon, String top, String bottom, VoidCallback onTap) => LifeCard(
    onTap: onTap,
    radius: AppRadius.md,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      children: [
        PixelIcon(icon, size: PixelSize.sm),
        const SizedBox(width: AppGap.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(top, style: lifeText(AppText.caption, color: LifeColors.sub)),
              Text(
                bottom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 마음 힘(마음 헤아리기·도전하기·사이좋게): 체크 대신 이번 주 이야기와 칭찬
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
        PillButton(
          '이야기 남기기',
          onPressed: () {
            final nav = Navigator.of(context);
            nav.pop();
            nav.push(
              MaterialPageRoute<void>(
                builder: (_) => StoryPage(childId: childId, kind: StoryKind.brag, power: power.no),
              ),
            );
          },
        ),
      ],
    );
  }
}
