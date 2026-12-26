import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/playgrounds.dart';
import '../../providers/database_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import '../life_shell.dart';
import '../map_screen.dart';
import '../quiz_screen.dart';
import 'heart_shell.dart';
import 'heart_widgets.dart';

/// 하트 게임 맨 위: 뽑기권이 몇 장인지, 지금 무엇을 하면 받는지. 받을 수 있는 줄은 눌러서 바로 간다.
class TicketGuideCard extends ConsumerWidget {
  const TicketGuideCard(this.childId, {super.key});
  final String childId;

  void _mode(BuildContext context, WidgetRef ref, AppMode mode) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    ref.read(appModeProvider.notifier).state = mode;
  }

  void _open(BuildContext context, WidgetRef ref, TicketWay way) {
    switch (way) {
      case TicketWay.play || TicketWay.topic:
        showHeartSheet(
          context,
          _Where(
            way,
            childId,
            onPick: (s) => s == PlaySubject.economy
                ? Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => EconomyPlayScreen(childId: childId)),
                  )
                : _mode(context, ref, s == PlaySubject.math ? AppMode.math : AppMode.science),
          ),
        );
      case TicketWay.quiz:
        final child = (ref.read(childrenListProvider).valueOrNull ?? const <Child>[])
            .where((c) => c.id == childId)
            .firstOrNull;
        if (child == null) return;
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => QuizScreen(child: child)));
      case TicketWay.brilliant:
        ref.read(heartTabIndexProvider.notifier).state = 0;
        _mode(context, ref, AppMode.heart);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(ticketGuideProvider(childId));
    if (g == null) return const SizedBox.shrink();
    return LifeCard(
      color: LifeColors.warm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PixelIcon('ticket', size: PixelSize.md),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Text(
                  '뽑기권 ${g.left}장',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
              ),
              Semantics(
                label: '이번 주에 ${g.week}장 받음, ${HeartRules.ticketsPerWeek}장까지',
                excludeSemantics: true,
                child: Row(
                  children: [
                    Text('이번 주 ', style: lifeText(AppText.body, color: LifeColors.sub)),
                    for (var i = 0; i < HeartRules.ticketsPerWeek; i++)
                      Opacity(
                        opacity: i < g.week ? 1 : 0.25,
                        child: const PixelIcon('ticket', size: AppText.heading),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            g.headline,
            style: lifeText(AppText.bodyLg, weight: FontWeight.w800, color: warmInk),
          ),
          const SizedBox(height: AppGap.sm),
          for (final way in TicketWay.values)
            if (way != TicketWay.brilliant || g.brilliant)
              Padding(
                padding: const EdgeInsets.only(top: AppGap.xs),
                child: _row(context, ref, g, way),
              ),
          const SizedBox(height: AppGap.sm),
          Text(
            '엄마 아빠가 준 특별 뽑기권은 따로 세. 안 쓴 뽑기권은 계속 남아 있어.',
            style: lifeText(AppText.label, color: LifeColors.sub, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, TicketGuide g, TicketWay way) {
    final can = g.can(way);
    return LifeCard(
      color: can ? Colors.white : Colors.white54,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      onTap: can ? asChild(context, ref, () => _open(context, ref, way)) : null,
      child: Row(
        children: [
          Opacity(opacity: can ? 1 : 0.4, child: PixelIcon(way.icon, size: PixelSize.sm)),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  way.title,
                  style: lifeText(
                    AppText.bodyLg,
                    weight: FontWeight.w800,
                    color: can ? LifeColors.ink : LifeColors.sub,
                  ),
                ),
                Text(way.how, style: lifeText(AppText.label, color: LifeColors.sub)),
              ],
            ),
          ),
          Text(
            g.note(way),
            style: lifeText(
              AppText.body,
              weight: FontWeight.w800,
              color: can ? LifeColors.over : LifeColors.sub,
            ),
          ),
          if (can) const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
        ],
      ),
    );
  }
}

/// 어느 과목으로 갈지
class _Where extends ConsumerWidget {
  const _Where(this.way, this.childId, {required this.onPick});
  final TicketWay way;
  final String childId;
  final ValueChanged<PlaySubject> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fresh = ref.watch(ticketGuideProvider(childId))?.fresh ?? const {};
    final play = way == TicketWay.play;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('어디로 갈까?', style: lifeText(AppText.heading, weight: FontWeight.w900)),
        const SizedBox(height: AppGap.xs),
        Text(
          play ? '한 번 받은 놀이로는 또 받을 수 없어. 새 놀이를 골라 봐!' : '지도에서 주제를 열고 심화 문제를 풀면 돼.',
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
        const SizedBox(height: AppGap.md),
        for (final s in PlaySubject.values)
          if (play || s != PlaySubject.economy)
            Padding(
              padding: const EdgeInsets.only(bottom: AppGap.sm),
              child: LifeCard(
                color: LifeColors.fog,
                onTap: play && (fresh[s] ?? 0) == 0
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        onPick(s);
                      },
                child: Row(
                  children: [
                    PixelIcon(switch (s) {
                      PlaySubject.math => 'mode_math',
                      PlaySubject.science => 'mode_science',
                      PlaySubject.economy => 'coin',
                    }, size: PixelSize.sm),
                    const SizedBox(width: AppGap.cozy),
                    Expanded(
                      child: Text(
                        play ? '${s.label} 놀이터' : '${s.label} 지도',
                        style: lifeText(AppText.title, weight: FontWeight.w800),
                      ),
                    ),
                    if (play)
                      Text(
                        (fresh[s] ?? 0) == 0 ? '다 받았어' : '새 놀이 ${fresh[s]}개',
                        style: lifeText(AppText.body, color: LifeColors.sub),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
