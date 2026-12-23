import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

AppPalette appPalette(BuildContext context) =>
    Theme.of(context).extension<AppPalette>()!;

/// 파스텔 배경의 작은 태그(카테고리/증여자 등).
class TagChip extends StatelessWidget {
  final String label;
  final PastelPair? pair;
  final IconData? icon;

  const TagChip({super.key, required this.label, this.pair, this.icon});

  @override
  Widget build(BuildContext context) {
    final p = pair ?? appPalette(context).tagFor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: p.fg),
            const SizedBox(width: AppGap.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: p.fg,
                fontSize: AppText.label,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 섹션 제목 (좌측 정렬, 살짝 작은 굵은 글씨).
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: AppText.titleLg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// 홈 카드가 "이미 끝난 일"이 되었을 때 접히는 작은 한 줄 카드.
/// 절약보너스·이자·용돈 카드가 공유한다(예전엔 파일마다 같은 걸 따로 갖고 있었음).
class MiniBar extends StatelessWidget {
  final PastelPair pair;
  final String text;
  final VoidCallback onTap;
  final IconData icon;

  /// 있으면 [text] 아래에 작은 글씨로 한 줄 더 붙는다(예: "다음 달엔 약 341원").
  /// 한 줄에 다 밀어넣으면 폴드를 접거나 플립에서 잘리므로 줄을 나눈다.
  final String? subtext;

  const MiniBar({
    super.key,
    required this.pair,
    required this.text,
    required this.onTap,
    this.icon = Icons.check_circle,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pair.bg,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 19, color: pair.fg),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppText.body,
                        fontWeight: FontWeight.w600,
                        color: pair.fg,
                      ),
                    ),
                    if (subtext != null)
                      Text(
                        subtext!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppText.caption,
                          color: pair.fg.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.expand_more,
                size: 18,
                color: pair.fg.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 파스텔 배경의 통계 타일 (총수입/총소비/저축 등).
class StatTile extends StatelessWidget {
  final String label;
  final String value;
  final PastelPair pair;
  final IconData icon;

  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.pair,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(
        color: pair.bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: pair.fg),
          const SizedBox(height: AppGap.cozy),
          Text(
            label,
            style: TextStyle(
              fontSize: AppText.label,
              fontWeight: FontWeight.w600,
              color: pair.fg,
            ),
          ),
          const SizedBox(height: AppGap.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppText.titleLg,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: pair.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MoneyTitle extends StatelessWidget {
  const MoneyTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppGap.cozy),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: AppText.numMd,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.6,
      ),
    ),
  );
}
