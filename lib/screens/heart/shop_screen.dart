import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/coupon_levels.dart';
import '../../data/wish_ideas.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'ask_screen.dart';
import 'coupon_box.dart';
import 'games_screen.dart';
import 'heart_widgets.dart';
import 'roulette_screen.dart';

/// 아이 '하트 가게'
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  int _tab = 0;

  /// 부모가 '아이 기록'으로 볼 때는 신청·취소 단추가 없다.
  bool _isChild = true;

  String get _id => widget.child.id;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(heartBalanceProvider(_id)).valueOrNull ?? 0;
    _isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final wishes = ref.watch(wishesProvider(_id)).valueOrNull ?? const <Wish>[];
    final waiting = ref.watch(waitingWishesProvider(_id));
    return HeartBody(
      gap: AppGap.md,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('하트 가게', style: lifeText(AppText.numMd, weight: FontWeight.w900)),
            ),
            HeartCount(balance, size: AppText.numLg, icon: PixelSize.sm),
          ],
        ),
        if (_isChild)
          for (final o in ref.watch(grantedWishesProvider(_id))) GrantedWishCard(o),
        HeartTabs(
          labels: ['소원', '기다리는 중 ${waiting.length}', '하트 내역'],
          value: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        ...switch (_tab) {
          0 => [
            if (ref.watch(couponBoxProvider(_id)).isNotEmpty) CouponBoxCard(childId: _id),
            GamesCard(childId: _id),
            _TicketShop(childId: _id),
            if (_isChild) WishAskEntry(childId: _id),
            ..._wishes(wishes, balance),
          ],
          1 => _waiting(waiting),
          _ => [HeartHistory(childId: _id)],
        },
      ],
    );
  }

  List<Widget> _wishes(List<Wish> wishes, int balance) {
    if (wishes.isEmpty) {
      return const [FoxNote(FoxFace.sleepy, '아직 소원이 없어요', body: '위의 ‘원하는 소원 물어보기’로 말해 봐!')];
    }
    final goalId = ref.watch(wishGoalProvider(_id));
    final goal = wishes.where((w) => w.id == goalId).firstOrNull;
    return [
      if (goal != null)
        LifeCard(
          color: LifeColors.warm,
          onTap: () => _open(goal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PixelIcon(wishIcon(goal.icon), size: PixelSize.lg),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '모으는 소원',
                          style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                        ),
                        Text(goal.title, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppGap.cozy),
              LifeBar(balance / goal.price, height: 10),
              const SizedBox(height: AppGap.snug),
              Text(
                balance >= goal.price
                    ? '다 모았어! 이제 신청할 수 있어'
                    : '$balance / ${goal.price} · ${goal.price - balance}개 남았어',
                style: lifeText(AppText.body, weight: FontWeight.w700),
              ),
            ],
          ),
        )
      else if (_isChild)
        Text('모으고 싶은 소원을 눌러 골라 봐!', style: lifeText(AppText.body, color: LifeColors.sub)),
      for (var i = 0; i < wishes.length; i += 2)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _tile(wishes[i], balance)),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: i + 1 < wishes.length
                    ? _tile(wishes[i + 1], balance)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _tile(Wish w, int balance) => LifeCard(
    onTap: () => _open(w),
    child: Column(
      children: [
        PixelIcon(wishIcon(w.icon), size: PixelSize.lg),
        const SizedBox(height: AppGap.snug),
        Text(
          w.title,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
        ),
        const SizedBox(height: AppGap.xs),
        HeartCount(w.price),
        if (balance >= w.price)
          Text(
            '신청할 수 있어',
            style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
          ),
      ],
    ),
  );

  List<Widget> _waiting(List<WishOrder> orders) => [
    if (orders.isEmpty) const FoxNote(FoxFace.normal, '기다리는 소원이 없어요', body: '신청한 소원은 여기에 모여요.'),
    for (final o in orders)
      LifeCard(
        child: Row(
          children: [
            const PixelIcon('wish_gift', size: PixelSize.md),
            const SizedBox(width: AppGap.cozy),
            Expanded(child: OrderText(o)),
            if (_isChild) PillButton('취소', small: true, dark: false, onPressed: () => _cancel(o)),
          ],
        ),
      ),
  ];

  Future<void> _cancel(WishOrder o) async {
    if (o.wishId == HeartService.spinGift) {
      await heartTry(
        context,
        () => ref.read(heartServiceProvider).keepGift(o.id, by: editorName(ref)),
      );
      if (mounted) heartToast(context, '쿠폰함에 다시 넣어 뒀어');
      return;
    }
    final yes = await heartConfirm(
      context,
      '신청을 취소할까요?',
      '하트 ${o.priceAtOrder}개가 다시 돌아와요.',
      '취소하기',
      no: '그대로 두기',
    );
    if (!yes || !mounted) return;
    await heartTry(
      context,
      () => ref.read(heartServiceProvider).cancelWish(o.id, by: editorName(ref)),
    );
  }

  void _open(Wish w) => showHeartSheet(context, _WishSheet(childId: _id, wishId: w.id));
}

/// 하트로 뽑기권 사기. 게임을 켜지 않은 집에는 나오지 않는다.
class _TicketShop extends ConsumerStatefulWidget {
  const _TicketShop({required this.childId});
  final String childId;

  @override
  ConsumerState<_TicketShop> createState() => _TicketShopState();
}

class _TicketShopState extends ConsumerState<_TicketShop> {
  bool _busy = false;

  Future<void> _buy(int count, int price, int balance) async {
    if (_busy) return;
    if (balance < price) {
      heartToast(context, '하트 ${price - balance}개를 더 모으면 살 수 있어');
      return;
    }
    _busy = true;
    try {
      final yes = await heartConfirm(
        context,
        '뽑기권 $count장을 살까?',
        '하트 $price개를 쓰고 ${balance - price}개가 남아. 산 뽑기권은 하트로 되돌릴 수 없어.',
        '살래',
        no: '안 살래',
      );
      if (!yes || !mounted) return;
      final ok = await heartTry(
        context,
        () => ref.read(heartServiceProvider).buyTickets(widget.childId, count, by: editorName(ref)),
      );
      if (ok && mounted) heartToast(context, '뽑기권 $count장을 받았어!');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final open =
        (ref.watch(spinGiftsProvider).valueOrNull ?? const []).length >= HeartRules.spinMinGifts;
    if (!open) return const SizedBox.shrink();
    final balance = ref.watch(heartBalanceProvider(widget.childId)).valueOrNull ?? 0;
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('하트로 뽑기권 사기'),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (final MapEntry(key: count, value: price) in HeartRules.ticketPrices.entries) ...[
                if (count > 1) const SizedBox(width: AppGap.sm),
                Expanded(
                  child: Opacity(
                    opacity: balance >= price ? 1 : .45,
                    child: LifeCard(
                      color: LifeColors.warm,
                      radius: AppRadius.md,
                      padding: const EdgeInsets.symmetric(vertical: AppGap.sm, horizontal: 4),
                      onTap: isChild ? () => _buy(count, price, balance) : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            const PixelIcon('ticket', size: PixelSize.md),
                            Text(
                              '$count장',
                              style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                            ),
                            HeartCount(price),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 소원 하나: 모으기로 정하거나 신청한다.
class _WishSheet extends ConsumerStatefulWidget {
  const _WishSheet({required this.childId, required this.wishId});
  final String childId;
  final String wishId;

  @override
  ConsumerState<_WishSheet> createState() => _WishSheetState();
}

class _WishSheetState extends ConsumerState<_WishSheet> {
  bool _busy = false;
  String? _couponId;

  @override
  Widget build(BuildContext context) {
    final id = widget.childId;
    final wish = (ref.watch(wishesProvider(id)).valueOrNull ?? const <Wish>[])
        .where((w) => w.id == widget.wishId)
        .firstOrNull;
    if (wish == null) return const SizedBox(height: 80);
    final balance = ref.watch(heartBalanceProvider(id)).valueOrNull ?? 0;
    final waiting = ref.watch(waitingWishesProvider(id)).any((o) => o.wishId == wish.id);
    final isGoal = ref.watch(wishGoalProvider(id)) == wish.id;
    final coupons = [
      for (final c in ref.watch(couponsProvider(id)))
        if (c.priceAtOrder < wish.price) c,
    ];
    final coupon = coupons.where((c) => c.id == _couponId).firstOrNull;
    final price = wish.price - (coupon?.priceAtOrder ?? 0);
    final enough = balance >= price;
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: PixelIcon(wishIcon(wish.icon), size: 64)),
        const SizedBox(height: AppGap.sm),
        Text(
          wish.title,
          textAlign: TextAlign.center,
          style: lifeText(AppText.numSm, weight: FontWeight.w800),
        ),
        const SizedBox(height: AppGap.xs),
        Center(
          child: HeartCount(wish.price, size: AppText.numSm, icon: PixelSize.sm),
        ),
        if (isChild && coupons.isNotEmpty && !waiting) ...[
          const SizedBox(height: AppGap.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppGap.sm,
            children: [
              for (final c in coupons)
                ChoiceChip(
                  label: Text('${c.titleAtOrder} 쓰기'),
                  selected: c.id == _couponId,
                  onSelected: (on) => setState(() => _couponId = on ? c.id : null),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppGap.lg),
        Text(
          waiting
              ? '이미 신청했어. 엄마 아빠의 답을 기다리는 중이야.'
              : enough
              ? '신청하면 하트 $price개가 바로 빠지고 ${balance - price}개가 남아. '
                    '취소하거나 이번에 어렵다고 하면 다시 돌아와.'
              : '하트 ${price - balance}개를 더 모으면 신청할 수 있어.',
          textAlign: TextAlign.center,
          style: lifeText(AppText.bodyLg, height: 1.5),
        ),
        if (isChild) const SizedBox(height: AppGap.lg),
        if (isChild)
          Row(
            children: [
              Expanded(
                child: PillButton(
                  isGoal ? '그만 모으기' : '이 소원 모으기',
                  dark: !enough && !isGoal && !waiting,
                  onPressed: () {
                    ref.read(wishGoalProvider(id).notifier).pick(isGoal ? null : wish.id);
                    Navigator.of(context).pop();
                  },
                ),
              ),
              if (enough && !waiting) ...[
                const SizedBox(width: AppGap.sm),
                Expanded(child: PillButton('신청하기', onPressed: _busy ? null : () => _request(wish))),
              ],
            ],
          ),
      ],
    );
  }

  Future<void> _request(Wish wish) async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .requestWish(widget.childId, wish.id, by: editorName(ref), couponId: _couponId),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    final goal = ref.read(wishGoalProvider(widget.childId).notifier);
    if (ref.read(wishGoalProvider(widget.childId)) == wish.id) goal.pick(null);
    heartToast(context, '신청했어! 답을 기다려 보자');
    Navigator.of(context).pop();
  }
}

/// 신청한 소원의 이름과 날짜·하트
class OrderText extends StatelessWidget {
  const OrderText(this.order, {super.key});
  final WishOrder order;

  static String _whole(String s) => s.replaceAll(RegExp(r'(?<=\S)(?=\S)'), '\u2060');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (order.level > 1 || order.isReset) ...[
        // '1회권'처럼 숫자가 든 말도 가운데서 끊지 않는다.
        Text(
          _whole(order.titleAtOrder),
          semanticsLabel: order.titleAtOrder,
          style: lifeText(AppText.title, weight: FontWeight.w800),
        ),
        if (order.detail case final detail?)
          Text(_whole(detail), semanticsLabel: detail, style: lifeText(AppText.body)),
      ] else
        Text(order.titleAtOrder, style: lifeText(AppText.title, weight: FontWeight.w800)),
      Text(
        '${order.requestedAt.month}월 ${order.requestedAt.day}일 '
        '${order.id.startsWith('cm_')
            ? '합쳐서 만듦'
            : order.isTier
            ? '용돈 저축 등급 보상'
            : order.wishId == HeartService.spinGift
            ? '게임에서 나옴'
            : '신청 · 하트 ${order.priceAtOrder}개'}',
        style: lifeText(AppText.label, color: LifeColors.sub),
      ),
    ],
  );
}

/// 이루어진 소원. 누르면 크게 축하하고 사라진다. (오늘 화면과 가게에 나온다)
class GrantedWishCard extends StatelessWidget {
  const GrantedWishCard(this.order, {super.key});
  final WishOrder order;

  @override
  Widget build(BuildContext context) =>
      CheerCard(small: '소원이 이루어졌어!', big: order.titleAtOrder, mark: order.id);
}

/// 한 번 누르면 크게 축하하고 사라지는 소식. [mark]는 이 폰에서 본 것을 기억하는 이름
class CheerCard extends ConsumerWidget {
  const CheerCard({super.key, required this.small, required this.big, required this.mark});
  final String small, big, mark;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LifeCard(
    color: LifeColors.warm,
    padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
    onTap: () {
      ref.read(openedCardsProvider.notifier).open(mark);
      showCheer(context, small: small, big: big);
    },
    child: Row(
      children: [
        const Fox(FoxFace.cheer, size: 40),
        const SizedBox(width: AppGap.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                small,
                style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
              ),
              Text(
                big,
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

/// 받은 하트·쓴 하트·정정 내역. 돌려받은 신청도 남겨 보여 준다.
class HeartHistory extends ConsumerWidget {
  const HeartHistory({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(heartLedgerProvider(childId)).valueOrNull ?? const [];
    final orders = ref.watch(wishOrdersProvider(childId)).valueOrNull ?? const <WishOrder>[];
    final byId = {for (final o in orders) o.id: o};
    final rows = <({DateTime date, String icon, String kind, String text, int amount})>[
      for (final e in ledger)
        (
          date: e.date,
          icon: switch (e.source) {
            'praise' => 'praise_card',
            'wish' || 'spin' || 'ticket' => 'ticket',
            _ => 'day_record',
          },
          kind: switch (e.source) {
            'praise' => '받은 칭찬 · ${e.editedBy}',
            'wish' => byId[e.refId]?.status == 'done' ? '이루어진 소원' : '기다리는 소원',
            'spin' => '하트 게임',
            'ticket' => '하트로 삼',
            _ => '바로잡음 · ${e.editedBy}',
          },
          text: e.source == 'wish' ? byId[e.refId]?.titleAtOrder ?? '소원' : e.reason ?? '',
          amount: e.amount,
        ),
      for (final o in orders)
        if (o.status == 'cancelled' || o.status == 'rejected')
          (
            date: o.decidedAt ?? o.requestedAt,
            icon: 'heart_empty',
            kind: o.status == 'cancelled' ? '취소해서 돌아옴' : '다음에 하기로 해서 돌아옴',
            text: '${o.titleAtOrder} (${o.priceAtOrder}개)',
            amount: 0,
          ),
    ]..sort((a, b) => b.date.compareTo(a.date));
    if (rows.isEmpty) {
      return const FoxNote(FoxFace.normal, '아직 하트 내역이 없어요');
    }
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Column(
        children: [
          for (final r in rows.take(200))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  PixelIcon(r.icon, size: PixelSize.sm),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.date.month}월 ${r.date.day}일 · ${r.kind}',
                          style: lifeText(AppText.label, color: LifeColors.sub),
                        ),
                        Text(
                          r.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  if (r.amount != 0) ...[
                    const SizedBox(width: AppGap.sm),
                    Text(
                      '${r.amount > 0 ? '+' : ''}${r.amount}',
                      style: lifeText(
                        AppText.title,
                        weight: FontWeight.w900,
                        color: r.amount > 0 ? LifeColors.heart : LifeColors.ink,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const wishIcons = [
  'wish_gift',
  'ticket',
  'movie_screen',
  'task_meal',
  'act_reading',
  'day_rest',
  'power_5_health',
  'act_made',
  'tier_gem',
];

/// 모르는 아이콘(새 버전에서 온 값 등)은 선물 상자로.
String wishIcon(String icon) => wishIcons.contains(icon) ? icon : 'wish_gift';

// ---------------- 부모 ----------------

/// 부모: 소원 목록과 하트 내역('할 일·소원' 안의 '소원' 칸)
class WishManage extends ConsumerWidget {
  const WishManage({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishes = ref.watch(wishesProvider(child.id)).valueOrNull;
    if (wishes == null) return const SizedBox.shrink();
    final balance = ref.watch(heartBalanceProvider(child.id)).valueOrNull ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: PillButton(
                '소원 추가',
                dark: wishes.isNotEmpty,
                onPressed: () => openHeartPage(context, const WishPage()),
              ),
            ),
            const SizedBox(width: AppGap.sm),
            Expanded(
              child: PillButton(
                '추천 소원',
                dark: false,
                onPressed: () => openHeartPage(context, WishIdeasPage(childId: child.id)),
              ),
            ),
          ],
        ),
        for (final a in ref.watch(waitingAsksProvider(child.id))) ...[
          const SizedBox(height: AppGap.md),
          WishAskCard(a),
        ],
        const SizedBox(height: AppGap.md),
        LifeCard(
          onTap: () => showHeartSheet(context, _ParentHistory(childId: child.id)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${child.name}의 하트',
                  style: lifeText(AppText.title, weight: FontWeight.w800),
                ),
              ),
              HeartCount(balance, size: AppText.titleLg),
              const SizedBox(width: AppGap.sm),
              Text('내역', style: lifeText(AppText.body, color: LifeColors.sub)),
              const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
            ],
          ),
        ),
        const SizedBox(height: AppGap.md),
        const GameManageCard(),
        GiveTicketCard(childId: child.id),
        const SizedBox(height: AppGap.md),
        if (wishes.isEmpty)
          FoxNote(
            FoxFace.encourage,
            '소원을 넣고 시작할까요?',
            body:
                '책 한 권 더(10개)부터 에버랜드(500개)까지\n${HeartService.wishStarters.length}가지예요. 넣은 뒤에 고칠 수 있어요.',
            action: PillButton(
              '소원 한 번에 넣기',
              onPressed: () => ref.read(heartServiceProvider).addWishStarters(by: editorName(ref)),
            ),
          )
        else ...[
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Column(
              children: [
                for (final w in wishes)
                  InkWell(
                    onTap: () => openHeartPage(context, WishPage(editing: w)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          PixelIcon(wishIcon(w.icon), size: PixelSize.sm),
                          const SizedBox(width: AppGap.cozy),
                          Expanded(
                            child: Text(
                              w.title,
                              style: lifeText(AppText.title, weight: FontWeight.w700),
                            ),
                          ),
                          HeartCount(w.price),
                          const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Text(
            '일주일에 하트 ${HeartRules.weeklyGuide}개쯤 줄 때를 기준으로 맞춘 가격이에요. 소원은 아이들이 함께 써요.',
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
        ],
      ],
    );
  }
}

/// 추천 소원. 누르면 바로 가게에 들어가고, 다시 누르면 빠진다.
class WishIdeasPage extends ConsumerWidget {
  const WishIdeasPage({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishes = ref.watch(wishesProvider(childId)).valueOrNull ?? const <Wish>[];
    return HeartSubPage(
      title: '추천 소원',
      child: HeartBody(
        gap: AppGap.md,
        children: [
          Text(
            '누르면 바로 가게에 들어가요. 이름과 하트 수는 넣은 뒤에 고칠 수 있어요.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
          for (final (title, ideas) in wishIdeas) ...[
            SectionTitle(title),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Column(children: [for (final i in ideas) _row(context, ref, i, wishes)]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, WishIdea idea, List<Wish> wishes) {
    // 부모가 같은 이름으로 직접 넣은 소원도 이미 있는 것으로 본다.
    final have = wishes
        .where((w) => w.id == HeartService.ideaId(idea) || w.title == idea.title)
        .firstOrNull;
    final service = ref.read(heartServiceProvider);
    return Semantics(
      checked: have != null,
      child: InkWell(
        onTap: () => heartTry(
          context,
          () => have == null
              ? service.addIdea(idea, by: editorName(ref))
              : service.deleteWish(have.id, by: editorName(ref)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              PixelIcon(idea.icon, size: PixelSize.sm),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Text(idea.title, style: lifeText(AppText.title, weight: FontWeight.w700)),
              ),
              HeartCount(have?.price ?? idea.price),
              const SizedBox(width: AppGap.cozy),
              TickMark(have != null),
            ],
          ),
        ),
      ),
    );
  }
}

/// 소원 추가·수정
class WishPage extends ConsumerStatefulWidget {
  const WishPage({super.key, this.editing, this.title});
  final Wish? editing;

  /// 아이가 물어본 소원을 넣을 때 미리 적어 둘 이름
  final String? title;

  @override
  ConsumerState<WishPage> createState() => _WishPageState();
}

class _WishPageState extends ConsumerState<WishPage> {
  late final _title = TextEditingController(text: widget.editing?.title ?? widget.title);
  late int _price = widget.editing?.price ?? 50;
  late String _icon = wishIcon(widget.editing?.icon ?? '');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .saveWish(
            id: widget.editing?.id,
            title: _title.text,
            price: _price,
            icon: _icon,
            by: editorName(ref),
          ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final yes = await heartConfirm(context, '소원을 지울까요?', '가게에서 사라져요. 이미 신청한 소원은 그대로 남아요.', '지우기');
    if (!yes) return;
    await ref.read(heartServiceProvider).deleteWish(widget.editing!.id, by: editorName(ref));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final head = lifeText(AppText.title, weight: FontWeight.w800);
    return HeartFormPage(
      title: widget.editing == null ? '소원 추가' : '소원 고치기',
      action: widget.editing == null ? '추가' : '저장',
      dirty: _title.text.trim() != (widget.editing?.title ?? ''),
      onAction: _busy || _title.text.trim().isEmpty ? null : _save,
      children: [
        TextField(
          controller: _title,
          maxLength: 30,
          style: lifeText(AppText.titleLg),
          decoration: const InputDecoration(hintText: '예) 아빠랑 둘이 산책하기', counterText: ''),
        ),
        Text('하트 몇 개로 할까요?', style: head),
        Wrap(
          spacing: AppGap.sm,
          runSpacing: AppGap.xs,
          children: [
            // 여섯 칸 밖의 가격이 이미 있으면 그것도 보여 준다.
            for (final p in {...HeartRules.wishPrices, _price})
              ChoiceChip(
                label: Text('$p개'),
                selected: p == _price,
                onSelected: (_) => setState(() => _price = p),
              ),
          ],
        ),
        Text('그림', style: head),
        Wrap(
          spacing: AppGap.sm,
          runSpacing: AppGap.sm,
          children: [
            for (final i in wishIcons)
              Semantics(
                selected: i == _icon,
                button: true,
                child: LifeCard(
                  radius: AppRadius.md,
                  color: i == _icon ? const Color(0xFFD5CEF3) : LifeColors.fog,
                  onTap: () => setState(() => _icon = i),
                  child: PixelIcon(i, size: PixelSize.lg),
                ),
              ),
          ],
        ),
        if (widget.editing != null) PillButton('지우기', small: true, dark: false, onPressed: _delete),
      ],
    );
  }
}

/// 부모가 보는 하트 내역 + 잘못 준 하트 바로잡기
class _ParentHistory extends StatelessWidget {
  const _ParentHistory({required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('하트 내역', style: lifeText(AppText.heading, weight: FontWeight.w800)),
          ),
          PillButton(
            '바로잡기',
            small: true,
            dark: false,
            onPressed: () => openHeartPage(context, FixPage(childId: childId)),
          ),
        ],
      ),
      HeartHistory(childId: childId),
    ],
  );
}

/// 잘못 준 하트 바로잡기. 벌이 아니라 실수를 고치는 곳이다.
class FixPage extends ConsumerStatefulWidget {
  const FixPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<FixPage> createState() => _FixPageState();
}

class _FixPageState extends ConsumerState<FixPage> {
  final _reason = TextEditingController();
  int _amount = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reason.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .fix(widget.childId, _amount, reason: _reason.text, by: editorName(ref)),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(heartBalanceProvider(widget.childId)).valueOrNull ?? 0;
    return HeartFormPage(
      title: '하트 바로잡기',
      action: '바로잡기',
      dirty: _reason.text.trim().isNotEmpty,
      onAction: _busy || _amount == 0 || _reason.text.trim().isEmpty ? null : _save,
      children: [
        LifeCard(
          color: LifeColors.warm,
          child: Text(
            '잘못 누른 하트를 고칠 때만 써요. 잘못했다고 하트를 빼지는 않아요. 아이도 이유를 볼 수 있어요.',
            style: lifeText(AppText.bodyLg, height: 1.5),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: '빼기',
              onPressed: balance + _amount <= 0 ? null : () => setState(() => _amount--),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 120,
              child: Text(
                '${_amount > 0 ? '+' : ''}$_amount',
                textAlign: TextAlign.center,
                style: lifeText(AppText.numXl, weight: FontWeight.w900),
              ),
            ),
            IconButton.filledTonal(
              tooltip: '더하기',
              onPressed: () => setState(() => _amount++),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Text(
          '지금 $balance개 → ${balance + _amount}개',
          textAlign: TextAlign.center,
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
        TextField(
          controller: _reason,
          maxLength: 60,
          decoration: const InputDecoration(hintText: '이유 예) 5개를 두 번 눌렀어요', counterText: ''),
        ),
      ],
    );
  }
}
