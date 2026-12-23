import 'package:flutter/material.dart';
import '../../data/app_database.dart';
import '../../providers/tier_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../life_art.dart';
import '../money_mascot.dart';

class MoneyBalance extends StatelessWidget {
  const MoneyBalance({
    super.key,
    required this.today,
    required this.name,
    required this.balance,
  });
  final DateTime today;
  final String name;
  final int? balance;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        flex: 2,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '오늘',
                style: TextStyle(
                  fontSize: AppText.numXl,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
              Text(
                '${today.month}월 ${today.day}일 ${weekdayName(today.weekday)}요일',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: AppText.label,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: AppGap.sm),
      Expanded(
        flex: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$name의 잔액',
              style: const TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w800,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  const PixelIcon('coin'),
                  const SizedBox(width: AppGap.sm),
                  Text(
                    balance == null ? '…' : formatWon(balance!),
                    style: const TextStyle(
                      fontSize: AppText.numHero,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                      height: 1.2,
                    ),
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

class MoneyBudget extends StatelessWidget {
  const MoneyBudget({
    super.key,
    required this.txs,
    required this.budget,
    required this.isChild,
    required this.onEntry,
  });
  final List<TransactionEntry> txs;
  final int budget;
  final bool isChild;
  final VoidCallback onEntry;
  @override
  Widget build(BuildContext context) {
    final spent = weeklySpent(txs);
    final remaining = budget - spent;
    final over = remaining < 0;
    return Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(
        color: over
            ? const Color(0xff91442d)
            : Color.alphaBlend(Colors.black12, LifeColors.money),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '이번 주 용돈 ${formatWon(budget)} 중',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: AppText.body,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${formatWon(remaining.abs())}${over
                        ? " 초과"
                        : isChild
                        ? " 남았어"
                        : " 남음"}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: AppText.numMd,
                    ),
                  ),
                ),
                const SizedBox(height: AppGap.xs),
                LinearProgressIndicator(
                  value: budget == 0 ? 0 : (spent / budget).clamp(0.0, 1.0),
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                Text(
                  '지출 ${formatWon(spent)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppText.caption,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppGap.sm),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: LifeColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: AppGap.md),
            ),
            onPressed: onEntry,
            icon: Icon(
              isChild ? Icons.edit_outlined : Icons.add,
              size: AppText.heading,
            ),
            label: Text(isChild ? '쓴 돈 적기' : '추가'),
          ),
        ],
      ),
    );
  }
}

class MoneyPreview extends StatelessWidget {
  const MoneyPreview(this.icon, this.title, this.body, this.onTap, {super.key});
  final String icon, title, body;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppGap.cozy),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PixelIcon(icon, size: PixelSize.sm),
                const SizedBox(width: AppGap.xs),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, size: AppText.heading),
              ],
            ),
            const SizedBox(height: AppGap.snug),
            Text(
              body,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: AppText.body,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class MoneyQuizTile extends StatelessWidget {
  const MoneyQuizTile({
    super.key,
    required this.done,
    required this.empty,
    required this.left,
    required this.onPlay,
    required this.onReview,
  });
  final bool done, empty;
  final int left;
  final VoidCallback onPlay, onReview;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: AppGap.cozy),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppGap.md,
        vertical: AppGap.snug,
      ),
      child: Row(
        children: [
          const MoneyMascot(MascotPose.study, height: AppEmoji.lg),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '경제왕 퀴즈',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  empty
                      ? '문제를 모두 풀었어요'
                      : done
                      ? '이번 주 완료!'
                      : '이번 주 $left문제 남았어',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: AppText.body,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: done || empty ? onReview : onPlay,
            child: Text(done || empty ? '경제왕' : '풀어 볼래'),
          ),
        ],
      ),
    ),
  );
}
