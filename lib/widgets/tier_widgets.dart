import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/database_provider.dart';
import '../providers/skin_provider.dart';
import '../providers/tier_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'tier_cinematic.dart';
import 'ui_kit.dart';

/// 이스터에그: 자기 등급(아이콘/칭호 영역)을 연속 7번 누르면 블럭이 터지는 애니메이션.
/// child를 감싸 그 영역 전체가 탭 대상이 되도록 한다.
class TierEasterEggTap extends StatefulWidget {
  final Tier tier;
  final Widget child;
  const TierEasterEggTap({super.key, required this.tier, required this.child});

  @override
  State<TierEasterEggTap> createState() => _TierEasterEggTapState();
}

class _TierEasterEggTapState extends State<TierEasterEggTap> {
  static const _need = 7;
  int _count = 0;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  void _onTap() {
    final now = DateTime.now();
    // 이전 탭 후 2초 안에 다음 탭이면 카운트 유지(천천히 눌러도 됨). 넘으면 리셋.
    if (now.difference(_last) > const Duration(seconds: 2)) _count = 0;
    _last = now;
    _count++;
    if (_count >= 3) HapticFeedback.selectionClick();
    if (_count >= _need) {
      _count = 0;
      showTierCelebration(context, widget.tier);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: widget.child,
    );
  }
}

/// 블럭 터짐 축하 애니메이션(풀스크린 오버레이) → 이어서 티어 시네마틱.
/// 처음 1초는 실수 탭으로 닫히지 않고, 이후 탭하거나 끝나면 닫힘.
Future<void> showTierCelebration(BuildContext context, Tier tier) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: false, // 실수 탭으로 바로 닫히지 않게
    barrierLabel: 'tier-celebrate',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, __, ___) => _TierBurst(tier: tier),
  );
  // 터짐이 끝나면 블럭 낙하 → 채굴 → 아이템 등장 시네마틱이 이어진다.
  if (context.mounted) showTierCinematic(context, tier);
}

class _Particle {
  final double angle;
  final double speed;
  final double spin;
  final double size;
  _Particle(this.angle, this.speed, this.spin, this.size);
}

class _TierBurst extends StatefulWidget {
  final Tier tier;
  const _TierBurst({required this.tier});
  @override
  State<_TierBurst> createState() => _TierBurstState();
}

class _TierBurstState extends State<_TierBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Particle> _parts;
  late final List<_Particle> _sparks;
  bool _canDismiss = false; // 처음 1초 동안은 실수 탭으로 안 닫히게

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _canDismiss = true);
    });
    final rnd = Random();
    _parts = List.generate(30, (_) {
      final ang = rnd.nextDouble() * 2 * pi;
      final speed = 150 + rnd.nextDouble() * 220;
      final spin = rnd.nextDouble() * 5 - 2.5;
      final size = 14 + rnd.nextDouble() * 20;
      return _Particle(ang, speed, spin, size);
    });
    _sparks = List.generate(14, (_) {
      final ang = rnd.nextDouble() * 2 * pi;
      final speed = 90 + rnd.nextDouble() * 240;
      final size = 6 + rnd.nextDouble() * 8;
      return _Particle(ang, speed, 0, size);
    });
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();
    // 터질 때 진동 몇 번
    HapticFeedback.heavyImpact();
    Future.delayed(
      const Duration(milliseconds: 90),
      () => HapticFeedback.mediumImpact(),
    );
    Future.delayed(
      const Duration(milliseconds: 200),
      () => HapticFeedback.lightImpact(),
    );
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        Navigator.of(context).maybePop();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final en = tierEnglishName(widget.tier.id);
    return GestureDetector(
      onTap: () {
        if (_canDismiss) Navigator.of(context).maybePop();
      },
      child: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final pop = Curves.elasticOut.transform((t / 0.5).clamp(0.0, 1.0));
            final scale = 0.15 + pop * 1.05;
            // 팝 이후 은은한 맥동
            final pulse = 1 + sin(t * pi * 6) * 0.05 * (t > 0.5 ? 1 : 0);
            final spin = Curves.easeOut.transform(t) * 2 * pi; // 한 바퀴 회전
            final ringT = Curves.easeOut.transform((t / 0.6).clamp(0.0, 1.0));
            final flash = (1 - (t / 0.25)).clamp(0.0, 1.0);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 320,
                  height: 320,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 빛 번짐(플래시)
                      Opacity(
                        opacity: flash * 0.9,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [Colors.white, Colors.transparent],
                            ),
                          ),
                        ),
                      ),
                      // 충격파 링
                      Opacity(
                        opacity: (1 - ringT) * 0.7,
                        child: Container(
                          width: 60 + ringT * 250,
                          height: 60 + ringT * 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 4 * (1 - ringT) + 1,
                            ),
                          ),
                        ),
                      ),
                      // 반짝이 스파크
                      for (final p in _sparks)
                        Transform.translate(
                          offset: Offset(
                            cos(p.angle) * p.speed * t,
                            sin(p.angle) * p.speed * t,
                          ),
                          child: Opacity(
                            opacity: (1 - t).clamp(0.0, 1.0),
                            child: Icon(
                              Icons.star,
                              size: p.size,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ),
                      // 튀는 블럭 파티클
                      for (final p in _parts)
                        Transform.translate(
                          offset: Offset(
                            cos(p.angle) * p.speed * t,
                            sin(p.angle) * p.speed * t + 240 * t * t,
                          ),
                          child: Opacity(
                            opacity: (1 - t).clamp(0.0, 1.0),
                            child: Transform.rotate(
                              angle: p.spin * t * pi,
                              child: TierIcon(tier: widget.tier, size: p.size),
                            ),
                          ),
                        ),
                      // 가운데 큰 블럭 (팝 + 회전 + 맥동)
                      Transform.rotate(
                        angle: spin,
                        child: Transform.scale(
                          scale: scale * pulse,
                          child: TierIcon(tier: widget.tier, size: 96),
                        ),
                      ),
                    ],
                  ),
                ),
                Opacity(
                  opacity: pop.clamp(0.0, 1.0),
                  child: Column(
                    children: [
                      Text(
                        '🎉 ${widget.tier.title}! 🎉',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppText.numLg,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (en != null)
                        Text(
                          en,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: AppText.bodyLg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 티어 아이콘. 우선순위: 내가 넣은 이미지 → 스킨 그림 → 이모지.
class TierIcon extends ConsumerWidget {
  final Tier tier;
  final double size;
  const TierIcon({super.key, required this.tier, this.size = 28});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final custom = ref.watch(tierIconPathsProvider)[tier.id];
    final dim = size * 1.15;
    final skin = ref.watch(activeSkinProvider);
    final path = skin?.info.tierFile(tier.id);
    Widget emoji() => Text(tier.icon, style: TextStyle(fontSize: size));
    Widget skinned() {
      if (path == null) return emoji();
      return Image.file(
        skin!.file(path),
        width: dim,
        height: dim,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => emoji(),
      );
    }

    if (custom != null && custom.isNotEmpty) {
      return Image.file(
        File(custom),
        width: dim,
        height: dim,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (_, __, ___) => skinned(),
      );
    }
    return skinned();
  }
}

/// 앱 상단 제목 옆에 붙는 컴팩트 티어 배지 (아이콘 + 칭호).
class TierBadge extends StatelessWidget {
  final Tier tier;
  final String? label; // 위에 붙는 작은 라벨(부자 등급 / 주간 저축률 등)
  const TierBadge({super.key, required this.tier, this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 폭 상한: 상단 제목줄에 배지 두 개가 나란히 붙는데, 칭호가 길면(예:
    // "대애애바아악부우우자아아" 12자) 제목줄이 화면 밖으로 넘쳐 노란 경고 줄무늬가
    // 떴다. 상한을 두고 넘치면 말줄임(…)으로 자른다. 전체 이름은 홈 카드에 보인다.
    final badge = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 108),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TierIcon(tier: tier, size: 13),
            const SizedBox(width: AppGap.xs),
            Flexible(
              child: Text(
                tier.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                  fontSize: AppText.label,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (label == null) return badge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label!,
          style: TextStyle(
            fontSize: AppText.micro,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppGap.xxs),
        badge,
      ],
    );
  }
}

/// 홈 상단 큰 티어 카드: 현재 칭호 + 다음 티어까지 진행바 + 티어표(?) 버튼.
/// 홈 상단에 나란히 놓는 컴팩트 티어 카드(누적/주간 공용).
/// - 위에 작은 라벨(부자 등급 / 주간 저축률)
/// - 아이콘 + 칭호(+영문) + 진행바 + 다음까지 안내
/// - 오른쪽 위 ? 버튼 → 해당 종류 티어표
class TierSummaryCard extends StatelessWidget {
  final String label;
  final List<Tier> tiers;
  final int value; // 누적: 원, 주간: 저축률%
  final bool isPercent;

  /// 누적 저축 카드에서만 넘긴다. 있으면 물음표 시트에 "내 점수"(주머니·내역)가
  /// 함께 열린다. 주간 저축률 카드는 주머니 개념이 없어 넘기지 않는다.
  final String? childId;

  const TierSummaryCard({
    super.key,
    required this.label,
    required this.tiers,
    required this.value,
    this.isPercent = false,
    this.childId,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pos = tierFor(tiers, value);
    final cur = pos.current;
    final en = cur != null ? tierEnglishName(cur.id) : null;
    return Card(
      // 홈에서만 쓰는 카드라 자체 마진을 없애고, 간격은 홈 화면이 통제한다
      // (카드마다 마진이 조금씩 다르면 홈 전체 간격이 제각각으로 보인다).
      margin: EdgeInsets.zero,
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => showTierTable(
                    context,
                    tiers,
                    value,
                    isPercent: isPercent,
                    childId: childId,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: Padding(
                    padding: const EdgeInsets.all(AppGap.xs),
                    child: Icon(
                      Icons.help_outline,
                      size: 17,
                      color: scheme.onSurface.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
            if (isPercent)
              Center(
                child: SizedBox.square(
                  dimension: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: CircularProgressIndicator(
                          value: (value / 100).clamp(0.0, 1.0),
                          strokeWidth: AppGap.snug,
                          color: LifeColors.money,
                          backgroundColor: scheme.primaryContainer,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppGap.snug),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tierValueText(value, isPercent: true),
                            style: const TextStyle(
                              fontSize: AppText.numSm,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (isPercent) const SizedBox(height: AppGap.sm),
            _wrapEgg(
              cur,
              Row(
                children: [
                  if (cur != null)
                    TierIcon(tier: cur, size: PixelSize.sm)
                  else
                    const Text('🟫'),
                  const SizedBox(width: AppGap.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cur?.title ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppText.titleLg,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (en != null)
                          Text(
                            en,
                            style: TextStyle(
                              fontSize: AppText.micro,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppGap.sm),
            if (!isPercent) ...[
              Text(
                '내 저축 점수',
                style: TextStyle(
                  fontSize: AppText.micro,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface.withValues(alpha: 0.75),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppGap.sm),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tierValueText(value, isPercent: isPercent),
                    style: TextStyle(
                      fontSize: AppText.numSm,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                      height: 1.15,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppGap.xs),
              Padding(
                padding: const EdgeInsets.only(right: AppGap.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  child: LinearProgressIndicator(
                    value: pos.progress,
                    minHeight: 7,
                    backgroundColor: scheme.onSurface.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation(LifeColors.money),
                  ),
                ),
              ),
              const SizedBox(height: AppGap.sm),
            ],
            Padding(
              padding: const EdgeInsets.only(right: AppGap.sm),
              child: _NextTierBox(pos: pos, isPercent: isPercent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wrapEgg(Tier? tier, Widget child) =>
      tier == null ? child : TierEasterEggTap(tier: tier, child: child);
}

/// 점수/저축률 표기. 누적은 원, 주간은 %.
String tierValueText(int value, {required bool isPercent}) =>
    isPercent ? '$value%' : formatWon(value);

/// 등급이 "어디서부터"인지. 예: 100,000원부터 / 70%부터
String tierStartText(Tier t, {required bool isPercent}) =>
    '${tierValueText(t.threshold, isPercent: isPercent)}부터';

/// 홈 티어 카드 아래 "다음 등급" 상자: 아이콘 + 이름, 몇 점부터인지(굵게), 남은 점수.
class _NextTierBox extends StatelessWidget {
  final TierPosition pos;
  final bool isPercent;
  const _NextTierBox({required this.pos, required this.isPercent});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onPrimaryContainer;
    final next = pos.next;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.zero,
      child: next == null
          ? Text(
              isPercent ? '이번 주 최고 등급! 🎉' : '최고 등급이에요! 🎉',
              style: TextStyle(
                fontSize: AppText.label,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '다음 ',
                      style: TextStyle(
                        fontSize: AppText.caption,
                        fontWeight: FontWeight.w700,
                        color: fg.withValues(alpha: 0.75),
                      ),
                    ),
                    TierIcon(tier: next, size: 13),
                    const SizedBox(width: AppGap.xxs),
                    Flexible(
                      child: Text(
                        next.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppText.label,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tierStartText(next, isPercent: isPercent),
                    style: TextStyle(
                      fontSize: AppText.bodyLg,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      color: fg,
                    ),
                  ),
                ),
                Text(
                  '${tierValueText(pos.remaining ?? 0, isPercent: isPercent)} 남음',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppText.micro,
                    fontWeight: FontWeight.w600,
                    color: fg.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
    );
  }
}

/// 전체 티어표 모달. 현재 티어 하이라이트 + (누적)보상 표시.
void showTierTable(
  BuildContext context,
  List<Tier> tiers,
  int value, {
  bool isPercent = false,
  String? childId,
}) {
  final pos = tierFor(tiers, value);
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      // 누적 저축 티어에서만 "내 점수"를 함께 보여준다(주간 저축률엔 주머니 개념이 없다).
      final showScoreTab = !isPercent && childId != null;
      var tab = 0; // 0=내 점수, 1=등급표
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (context, controller) => StatefulBuilder(
          builder: (context, setSheet) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Text(
                isPercent ? '주간 저축률 티어표' : '누적 저축 티어표',
                style: const TextStyle(
                  fontSize: AppText.heading,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppGap.sm),
              _ScoreHeader(pos: pos, isPercent: isPercent),
              const SizedBox(height: AppGap.md),
              if (showScoreTab) ...[
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('내 점수')),
                    ButtonSegment(value: 1, label: Text('등급표')),
                  ],
                  selected: {tab},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setSheet(() => tab = s.first),
                ),
                const SizedBox(height: AppGap.md),
              ],
              if (showScoreTab && tab == 0)
                _TierScoreExplainer(childId: childId)
              else
                ..._tierLadder(context, tiers, pos, isPercent),
            ],
          ),
        ),
      );
    },
  );
}

/// 티어표 시트 맨 위: 내 점수를 크게, 그 아래 다음 등급이 몇 점부터인지.
class _ScoreHeader extends StatelessWidget {
  final TierPosition pos;
  final bool isPercent;
  const _ScoreHeader({required this.pos, required this.isPercent});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.onPrimaryContainer;
    final cur = pos.current;
    final next = pos.next;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPercent ? '이번 주 저축률' : '내 저축 점수',
            style: TextStyle(
              fontSize: AppText.label,
              fontWeight: FontWeight.w700,
              color: fg.withValues(alpha: 0.75),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tierValueText(pos.value, isPercent: isPercent),
                    style: TextStyle(
                      fontSize: AppText.numHero,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                      color: fg,
                    ),
                  ),
                ),
              ),
              if (cur != null) ...[
                const SizedBox(width: AppGap.sm),
                TierIcon(tier: cur, size: 20),
                const SizedBox(width: AppGap.xs),
                Text(
                  cur.title,
                  style: TextStyle(
                    fontSize: AppText.title,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppGap.xs),
          if (next == null)
            Text(
              '최고 등급이에요! 🎉',
              style: TextStyle(
                fontSize: AppText.bodyLg,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            )
          else
            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: AppText.bodyLg,
                  color: fg,
                  height: 1.4,
                ),
                children: [
                  const TextSpan(text: '다음 '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: TierIcon(tier: next, size: 15),
                  ),
                  TextSpan(
                    text: ' ${next.title} ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: tierStartText(next, isPercent: isPercent),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  TextSpan(
                    text:
                        '  ·  ${tierValueText(pos.remaining ?? 0, isPercent: isPercent)} 남음',
                    style: TextStyle(
                      fontSize: AppText.label,
                      color: fg.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 등급 사다리(기존 목록). 시트가 탭으로 갈라지면서 따로 뺐다.
/// 각 줄 오른쪽에 "몇 점부터"를 굵게 두고, 현재 등급과 다음 목표를 표시한다.
List<Widget> _tierLadder(
  BuildContext context,
  List<Tier> tiers,
  TierPosition pos,
  bool isPercent,
) {
  final scheme = Theme.of(context).colorScheme;
  final currentId = pos.current?.id;
  final nextId = pos.next?.id;
  return [
    for (final t in tiers)
      Card(
        color: t.id == currentId ? scheme.primaryContainer : null,
        shape: t.id == nextId
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: scheme.primary, width: 1.6),
              )
            : null,
        child: ListTile(
          leading: TierIcon(tier: t, size: 26),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tierValueText(t.threshold, isPercent: isPercent),
                style: TextStyle(
                  fontSize: AppText.title,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: t.id == currentId ? scheme.onPrimaryContainer : null,
                ),
              ),
              Text(
                t.id == currentId
                    ? '지금 여기'
                    : t.id == nextId
                    ? '다음 목표'
                    : '부터',
                style: TextStyle(
                  fontSize: AppText.caption,
                  fontWeight: t.id == currentId || t.id == nextId
                      ? FontWeight.w800
                      : FontWeight.w600,
                  color: t.id == currentId
                      ? scheme.onPrimaryContainer
                      : t.id == nextId
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  t.title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: t.id == currentId ? scheme.onPrimaryContainer : null,
                  ),
                ),
              ),
              if (tierEnglishName(t.id) != null) ...[
                const SizedBox(width: AppGap.snug),
                Text(
                  tierEnglishName(t.id)!,
                  style: TextStyle(
                    fontSize: AppText.label,
                    fontWeight: FontWeight.w600,
                    color:
                        (t.id == currentId
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant)
                            .withValues(alpha: 0.7),
                  ),
                ),
              ],
              if (t.id == currentId) ...[
                const SizedBox(width: AppGap.snug),
                Icon(Icons.check_circle, size: 16, color: scheme.primary),
              ],
            ],
          ),
          subtitle: t.reward != null && t.reward!.isNotEmpty
              ? Text(
                  '🎁 ${t.reward}',
                  style: TextStyle(
                    color: t.id == currentId
                        ? scheme.onPrimaryContainer.withValues(alpha: 0.85)
                        : scheme.onSurfaceVariant,
                  ),
                )
              : null,
        ),
      ),
  ];
}

/// "내 저축 점수가 왜 이 숫자인지"를 아이 눈높이로 풀어주는 화면.
///
/// 핵심 두 가지: (1) 저축 점수는 통장 잔액이 아니다 — 돈 종류마다 점수에 들어가는
/// 비율이 다르다. (2) 돈을 쓰면 "선물 주머니"에서 먼저 빠져서, 큰돈을 써도 점수는
/// 조금만 떨어진다. 어른도 헷갈리던 규칙이라 말로 풀지 않고 주머니에 남은 돈과
/// 거래별 점수 변화를 그대로 보여준다.
class _TierScoreExplainer extends ConsumerStatefulWidget {
  final String childId;
  const _TierScoreExplainer({required this.childId});

  @override
  ConsumerState<_TierScoreExplainer> createState() =>
      _TierScoreExplainerState();
}

class _TierScoreExplainerState extends ConsumerState<_TierScoreExplainer> {
  /// 한 번에 보여줄 내역 수. "더 보기"를 누를 때마다 늘어난다.
  int _shown = 20;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(tierBreakdownProvider(widget.childId));
    final scheme = Theme.of(context).colorScheme;
    final palette = appPalette(context);

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppGap.xxl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(AppGap.lg),
        child: Text(
          '점수 내역을 불러오지 못했어요.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ),
      data: (bd) {
        final visible = bd.steps.take(_shown).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppGap.md),
              decoration: BoxDecoration(
                color: palette.savings.bg,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                '🏅 저축 점수는 통장에 있는 돈이랑 달라요. '
                '어떤 돈이냐에 따라 점수에 들어가는 양이 달라요.',
                style: TextStyle(
                  fontSize: AppText.label,
                  height: 1.5,
                  color: palette.savings.fg,
                ),
              ),
            ),
            const SizedBox(height: AppGap.md),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _PocketCard(
                      emoji: '🐷',
                      title: '용돈 주머니',
                      subtitle: '용돈·보너스·이자·퀴즈',
                      left: bd.regularPool,
                      ratioLabel: '점수 100%',
                      score: bd.regularPool,
                      pair: palette.income,
                    ),
                  ),
                  const SizedBox(width: AppGap.sm),
                  Expanded(
                    child: _PocketCard(
                      emoji: '🎁',
                      title: '선물 주머니',
                      subtitle: '설날·생일·사랑용돈',
                      left: bd.giftPool,
                      ratioLabel: '점수 10%만',
                      score: bd.giftScore,
                      pair: palette.special,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppGap.sm),
            // 두 몫을 더하면 지금 점수가 된다는 걸 식으로 못박는다.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppGap.md,
                vertical: AppGap.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${formatWon(bd.regularPool)} + ${formatWon(bd.giftScore)} '
                  '= 내 점수 ${formatWon(bd.tierScore)}',
                  style: const TextStyle(
                    fontSize: AppText.body,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppGap.md),
            Container(
              padding: const EdgeInsets.all(AppGap.md),
              decoration: BoxDecoration(
                color: palette.allowance.bg,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                '💡 돈을 쓰면 선물 주머니에서 먼저 나가요. '
                '그래서 선물이 남아 있는 동안은 많이 써도 점수가 조금만 떨어져요.',
                style: TextStyle(
                  fontSize: AppText.label,
                  height: 1.5,
                  color: palette.allowance.fg,
                ),
              ),
            ),
            const SectionHeader('점수가 움직인 내역'),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppGap.lg),
                child: Text(
                  '아직 기록이 없어요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            for (final s in visible) _ScoreStepRow(step: s),
            if (_shown < bd.steps.length) ...[
              const SizedBox(height: AppGap.sm),
              OutlinedButton(
                onPressed: () => setState(() => _shown += 20),
                child: Text('더 보기 (${bd.steps.length - _shown}건 남음)'),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// 주머니 하나. 남은 돈과 그게 점수에 얼마로 들어가는지를 같이 보여준다.
class _PocketCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final int left;
  final String ratioLabel;
  final int score;
  final PastelPair pair;

  const _PocketCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.left,
    required this.ratioLabel,
    required this.score,
    required this.pair,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppGap.md),
      decoration: BoxDecoration(
        color: pair.bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$emoji $title',
            style: TextStyle(
              fontSize: AppText.label,
              fontWeight: FontWeight.w800,
              color: pair.fg,
            ),
          ),
          const SizedBox(height: AppGap.xxs),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: AppText.micro,
              height: 1.4,
              color: pair.fg.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            '남은 돈',
            style: TextStyle(
              fontSize: AppText.micro,
              color: pair.fg.withValues(alpha: 0.85),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatWon(left),
              style: TextStyle(
                fontSize: AppText.title,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                color: pair.fg,
              ),
            ),
          ),
          const SizedBox(height: AppGap.xxs),
          Text(
            '$ratioLabel → ${formatWon(score)}',
            style: TextStyle(
              fontSize: AppText.micro,
              fontWeight: FontWeight.w700,
              color: pair.fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// 거래 한 건이 점수를 얼마나 움직였는지 한 줄.
class _ScoreStepRow extends StatelessWidget {
  final TierScoreStep step;
  const _ScoreStepRow({required this.step});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = appPalette(context);
    final up = step.scoreDelta >= 0;
    final deltaColor = step.scoreDelta == 0
        ? scheme.onSurfaceVariant
        : (up ? palette.income.fg : palette.expense.fg);

    // 어느 주머니가 움직였는지. 아이가 "왜 이만큼만 빠졌지?"를 여기서 납득해야 한다.
    final String where;
    if (step.isIncome) {
      where = step.isGift ? '🎁 선물 주머니로 들어옴 · 10%만' : '🐷 용돈 주머니로 들어옴 · 100%';
    } else if (step.isSplitSpend) {
      where =
          '🎁 선물 ${formatWon(step.fromGift)} + '
          '🐷 용돈 ${formatWon(step.fromRegular)}에서 나감';
    } else if (step.fromGift > 0) {
      where = '🎁 선물 주머니에서 나감 · 10%만';
    } else {
      where = '🐷 용돈 주머니에서 나감 · 100%';
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppGap.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${step.category} ${formatWon(step.amount)} '
                  '${step.isIncome ? '받음' : '씀'}',
                  style: const TextStyle(
                    fontSize: AppText.body,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppGap.sm),
              Text(
                '${up ? '+' : ''}${formatWon(step.scoreDelta)}',
                style: TextStyle(
                  fontSize: AppText.body,
                  fontWeight: FontWeight.w900,
                  color: deltaColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  where,
                  style: TextStyle(
                    fontSize: AppText.micro,
                    height: 1.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppGap.sm),
              Text(
                '${formatDateShort(step.date)} · '
                '점수 ${formatWon(step.scoreAfter)}',
                style: TextStyle(
                  fontSize: AppText.micro,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const Divider(height: AppGap.lg),
        ],
      ),
    );
  }
}
