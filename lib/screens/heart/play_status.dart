import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import 'heart_widgets.dart';

/// 부모 '칭찬하기'의 놀이터 칸. 누르면 과목마다 무엇을 했는지 나온다.
class PlayStatusCard extends ConsumerWidget {
  const PlayStatusCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(playStatusProvider(childId));
    return MiniCard(
      icon: 'mode_math',
      title: '놀이터',
      note: [
        for (final MapEntry(key: s, value: games) in all.entries)
          '${s.label} ${games.where((g) => g.done).length}/${games.length}',
      ].join(' · '),
      onTap: () => showHeartSheet(context, _Status(childId: childId)),
    );
  }
}

class _Status extends ConsumerWidget {
  const _Status({required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(playStatusProvider(childId));
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('놀이터 현황', style: lifeText(AppText.heading, weight: FontWeight.w800)),
        const SizedBox(height: AppGap.xs),
        Text('과목마다 하루에 놀이 하나씩 할 수 있어요.', style: sub),
        for (final MapEntry(key: s, value: games) in all.entries) ...[
          const SizedBox(height: AppGap.lg),
          SectionTitle(s.label, trailing: Text(playLeft(games), style: sub)),
          for (final g in games)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.title, style: lifeText(AppText.title, weight: FontWeight.w700)),
                        Text(switch (g) {
                          _ when g.done && g.on != null =>
                            '${int.parse(g.on!.substring(4, 6))}월 '
                                '${int.parse(g.on!.substring(6, 8))}일에 다 했어요',
                          _ when g.done => '다 했어요',
                          _ when g.scenes == 0 => '아직 안 했어요',
                          _ => '장면 ${g.total}개 중 ${g.scenes}개를 해 봤어요',
                        }, style: sub),
                      ],
                    ),
                  ),
                  TickMark(g.done),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// 새 놀이를 언제 넣어 줄지 알 수 있는 한마디
String playLeft(List<PlayGame> games) {
  final left = games.where((g) => !g.done).length;
  return left == 0 ? '다 했어요. 새 놀이가 필요해요' : '남은 놀이 $left개';
}
