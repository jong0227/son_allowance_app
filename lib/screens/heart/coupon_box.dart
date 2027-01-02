import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/coupon_levels.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'coupon_merge.dart';
import 'games_screen.dart';
import 'heart_widgets.dart';
import 'shop_screen.dart';

// 쿠폰함: 게임에서 나온 선물과 할인권, 용돈 저축 등급 보상이 모이는 곳. 아이와 부모가 같은 상자를 본다.
// 아이는 쓰고 싶을 때 부탁하고, 부모는 들어준 것을 표시한다.

/// 쿠폰함으로 들어가는 칸. 새로 생긴 것이 있으면 빨간 동그라미에 수가 나온다(아이 폰만).
class CouponBoxCard extends ConsumerWidget {
  const CouponBoxCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = ref.watch(couponBoxProvider(childId));
    if (box.isEmpty) return const SizedBox.shrink();
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final fresh = isChild ? ref.watch(newCouponsProvider(childId)).length : 0;
    return LifeCard(
      color: fresh > 0 ? LifeColors.warm : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: () => openHeartPage(context, CouponBoxPage(childId: childId)),
      child: Row(
        children: [
          Badge(
            label: Text('$fresh'),
            isLabelVisible: fresh > 0,
            child: const PixelIcon('ticket', size: PixelSize.lg),
          ),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isChild ? '내 쿠폰함 ${box.length}' : '아이 쿠폰함 ${box.length}',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
                Text(
                  fresh > 0 ? '새 쿠폰 $fresh개를 받았어!' : box.map((o) => o.titleAtOrder).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(
                    AppText.body,
                    weight: fresh > 0 ? FontWeight.w800 : FontWeight.w600,
                    color: fresh > 0 ? warmInk : LifeColors.sub,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: LifeColors.sub),
        ],
      ),
    );
  }
}

class CouponBoxPage extends ConsumerStatefulWidget {
  const CouponBoxPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<CouponBoxPage> createState() => _CouponBoxPageState();
}

class _CouponBoxPageState extends ConsumerState<CouponBoxPage> {
  /// 들어올 때 새것이던 쿠폰. 보고 있는 동안에는 'N' 표시가 남는다.
  late final Set<String> _fresh = {
    for (final o in ref.read(newCouponsProvider(widget.childId))) o.id,
  };

  @override
  void initState() {
    super.initState();
    final marks = [for (final o in ref.read(couponBoxProvider(widget.childId))) couponMark(o)];
    if (_fresh.isNotEmpty && ref.read(settingsProvider).isChild) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(openedCardsProvider.notifier).openAll(marks),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = ref.watch(couponBoxProvider(widget.childId));
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    // 아이가 부탁한 것을 맨 위에.
    final list = [
      ...box.where((o) => o.status == 'asked'),
      ...box.where((o) => o.status != 'asked'),
    ];
    return HeartSubPage(
      title: isChild ? '내 쿠폰함' : '아이 쿠폰함',
      child: HeartBody(
        gap: AppGap.md,
        children: [
          if (list.isEmpty)
            FoxNote(
              FoxFace.normal,
              isChild ? '쿠폰함이 비었어' : '쿠폰함이 비었어요',
              body: isChild ? '하트 게임 선물과 용돈 등급 보상이 여기에 모여.' : '하트 게임 선물과 용돈 등급 보상이 여기에 모여요.',
            )
          else
            Text(
              isChild
                  ? '쓰고 싶은 쿠폰이 있으면 엄마 아빠에게 부탁해 봐.'
                  : '아이가 부탁하면 칭찬하기 맨 위에도 나와요. 부탁이 없어도 여기서 바로 들어줄 수 있어요.',
              style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
            ),
          if (isChild) CouponMergeCard(childId: widget.childId),
          if (isChild) CouponMixCard(childId: widget.childId),
          for (final o in list)
            GiftCard(order: o, isChild: isChild, fresh: isChild && _fresh.contains(o.id)),
        ],
      ),
    );
  }
}

/// 쿠폰·게임 선물·소원 신청 한 장과 그것으로 할 수 있는 일
class GiftCard extends ConsumerWidget {
  const GiftCard({super.key, required this.order, required this.isChild, this.fresh = false});
  final WishOrder order;
  final bool isChild;
  final bool fresh;

  bool get _asked => order.status == 'asked';
  bool get _coupon => order.status == 'coupon';
  bool get _game => order.wishId == HeartService.spinGift;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(HeartService service, String by) work,
  ) => heartTry(context, () => work(ref.read(heartServiceProvider), editorName(ref)));

  Future<void> _grant(BuildContext context, WidgetRef ref) async {
    final yes = await heartConfirm(
      context,
      '‘${order.titleAtOrder}’ 들어줬나요?',
      '실제로 들어준 뒤에 눌러 주세요. 아이 폰에 축하가 나와요.',
      '들어줬어요',
    );
    if (yes && context.mounted) {
      await _run(context, ref, (s, by) => s.fulfillWish(order.id, by: by));
    }
  }

  Future<void> _later(BuildContext context, WidgetRef ref) async {
    final yes = _asked
        ? await heartConfirm(
            context,
            '다음에 할까요?',
            '쿠폰은 없어지지 않고 아이 쿠폰함으로 돌아가요. 언제 할 수 있는지 직접 이야기해 주세요.',
            '다음에 할게요',
          )
        : order.isTier
        ? await heartConfirm(
            context,
            '이미 준 보상인가요?',
            '아이 쿠폰함에서 빠지고 다시 들어가지 않아요. 축하도 나오지 않아요.',
            '이미 줬어요',
          )
        : _game
        ? await heartConfirm(
            context,
            '이 선물을 뺄까요?',
            order.level > 1
                ? '아이가 합쳐서 만든 쿠폰이에요. 빼면 사라지고 되돌릴 수 없어요. 왜 어려운지 직접 이야기해 주세요.'
                : '이 선물은 사라지고, 나온 주 안이면 아이가 게임을 한 번 더 할 수 있어요. 왜 어려운지 직접 이야기해 주세요.',
            '선물 빼기',
          )
        : await heartConfirm(
            context,
            '다음에 할까요?',
            '하트 ${order.priceAtOrder}개가 아이에게 돌아가요. 왜 어려운지 직접 이야기해 주세요.',
            '하트 돌려주기',
          );
    if (!yes || !context.mounted) return;
    await _run(
      context,
      ref,
      (s, by) => _asked ? s.keepGift(order.id, by: by) : s.rejectWish(order.id, by: by),
    );
  }

  /// 뽑기 초기화는 부모에게 부탁하지 않고 아이가 바로 쓴다.
  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final yes = await heartConfirm(
      context,
      '지금 쓸까?',
      switch (order.level) {
        1 => '잠긴 게임이 모두 다시 열려! 남은 횟수는 그대로야.',
        couponMaxLevel => '이번 주 일요일까지 게임이 잠기지 않고, 뽑기권 ${resetBonus(order.level)}장이 생겨!',
        final n => '잠긴 게임이 모두 다시 열리고, 뽑기권 ${resetBonus(n)}장이 생겨!',
      },
      '지금 쓰기',
      no: '아껴 두기',
    );
    if (!yes || !context.mounted) return;
    final ok = await heartTry(
      context,
      () => ref.read(heartServiceProvider).useReset(order.id, allGames, by: editorName(ref)),
    );
    if (ok && context.mounted) heartToast(context, '게임이 모두 다시 열렸어!');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => CouponFrame(
    level: _game || _coupon ? order.level : 1,
    color: _asked ? LifeColors.warm : Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Badge(
              label: const Text('N'),
              isLabelVisible: fresh,
              child: PixelIcon(
                _coupon
                    ? 'ticket'
                    : order.isReset
                    ? 'game_reset'
                    : 'wish_gift',
                size: PixelSize.md,
              ),
            ),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_asked || !_game && !_coupon)
                    Text(
                      isChild
                          ? '부탁했어 · 답을 기다리는 중'
                          : _asked
                          ? '쿠폰을 쓰고 싶대요'
                          : '소원 신청',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                  OrderText(order),
                ],
              ),
            ),
            if (isChild && order.isReset)
              PillButton('지금 쓰기', small: true, onPressed: () => _reset(context, ref))
            else if (isChild && !_coupon)
              _asked
                  ? PillButton(
                      '그만두기',
                      small: true,
                      dark: false,
                      onPressed: () => _run(context, ref, (s, by) => s.keepGift(order.id, by: by)),
                    )
                  : PillButton(
                      '쓰고 싶어!',
                      small: true,
                      onPressed: () async {
                        await _run(context, ref, (s, by) => s.askGift(order.id, by: by));
                        if (context.mounted) heartToast(context, '엄마 아빠에게 부탁했어!');
                      },
                    ),
          ],
        ),
        if (_coupon)
          Text(
            isChild ? '소원을 신청할 때 이 할인권을 고르면 돼.' : '아이가 소원을 신청할 때 스스로 써요.',
            style: lifeText(AppText.label, color: LifeColors.sub),
          )
        else if (order.isReset)
          Text(
            isChild ? '부탁하지 않고 바로 쓸 수 있어.' : '아이가 스스로 써요. 들어줄 것은 없어요.',
            style: lifeText(AppText.label, color: LifeColors.sub),
          )
        else if (!isChild) ...[
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  order.isTier && !_asked ? '이미 줬어요' : '다음에',
                  small: true,
                  dark: false,
                  onPressed: () => _later(context, ref),
                ),
              ),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: PillButton('들어줬어요', small: true, onPressed: () => _grant(context, ref)),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}
