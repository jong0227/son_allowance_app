import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../data/playgrounds.dart';
import '../practice.dart';
import '../providers/buddy_provider.dart';
import '../providers/database_provider.dart';
import '../providers/heart_provider.dart';
import '../providers/news_provider.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/child_avatar.dart';
import '../widgets/life_art.dart';
import 'heart/ask_screen.dart';
import 'heart/heart_shell.dart';
import 'heart/heart_widgets.dart' show openHeartPage;
import 'heart/play_status.dart';
import 'main_shell.dart';
import 'map_screen.dart';
import 'time_screen.dart';

/// 다섯 모드. 맨 위 단추를 누르면 두 칸씩 이 순서대로 놓이고, Time은 맨 아래 한 줄이다.
enum AppMode {
  heart('Heart', 'heart_full', LifeColors.heart),
  money('Money', 'bill', LifeColors.money),
  math('Math', 'mode_math', LifeColors.over),
  science('Science', 'mode_science', LifeColors.lav),
  time('Time', 'mode_time', LifeColors.time);

  const AppMode(this.label, this.icon, this.color);
  final String label, icon;
  final Color color;
}

/// 지금 보고 있는 모드. 앱을 열면 하트 모드가 먼저 나온다(하트가 켜진 아이만).
final appModeProvider = StateProvider<AppMode>((ref) => AppMode.heart);

/// 맨 위 단추로 다섯 모드를 오간다. 지도(Math·Science)와 시간표(Time)는 처음 누를 때 만든다.
///
/// 아이 폰에서는 하트가 늘 켜져 있다. 부모 폰에서 하트가 꺼진 아이를 보면 용돈 화면만 나온다.
/// 용돈 화면(MainShell)은 하트 모드에서도 뒤에 살려 둔다 — 앱 시작 때 동기화 재연결·
/// 용돈 일정 확보 같은 일을 MainShell이 하기 때문이다.
class LifeShell extends ConsumerStatefulWidget {
  const LifeShell({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<LifeShell> createState() => _LifeShellState();
}

class _LifeShellState extends ConsumerState<LifeShell> {
  /// 한 번이라도 연 모드. 다른 모드로 가도 보던 자리를 지키려고 살려 둔다.
  final _opened = <AppMode>{};

  /// 보상 쿠폰을 마지막으로 맞춰 본 등급 목록과 연 등급 수
  (List<Tier>?, int?)? _tiers;

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(LifeShell old) {
    super.didUpdateWidget(old);
    if (old.child.id != widget.child.id ||
        old.child.heartEnabled != widget.child.heartEnabled ||
        !widget.child.heartEnabled) {
      _seed();
    }
  }

  /// 하트를 처음 켠 아이에게 기본 할 일을 넣어 둔다.
  /// 아이 폰에서 꺼져 있으면 켠다. 부모 폰에도 켜진 것으로 전해진다.
  void _seed() {
    final child = widget.child;
    if (!child.heartEnabled && ref.read(settingsProvider).isChild) {
      ref
          .read(databaseProvider)
          .updateChildPartial(
            child.id,
            ChildrenCompanion(
              heartEnabled: const Value(true),
              // 지금 시각을 쓰면 아직 못 받은 부모의 다른 변경(이자율 등)을 덮어쓴다.
              // 1초만 늦춰, 더 새로운 부모 기록이 오면 그것을 받고 다시 켠다.
              updatedAt: Value(child.updatedAt.add(const Duration(seconds: 1))),
            ),
          );
    }
    if (widget.child.heartEnabled) ref.read(heartServiceProvider).seedStarters(widget.child.id);
  }

  /// 아이가 놀이를 끝낸 기록이 오면 부모 폰에 한 번 알린다. 새 놀이를 언제 넣을지 알 수 있게 남은 수도 적는다.
  void _tellPlay(Child child, List<(PlaySubject, PlayGame)> news) {
    if (news.isEmpty || !ref.read(settingsProvider).notificationsEnabled) return;
    // 조용한 시간에는 미뤄 둔다. 다음에 앱을 켜면 알린다.
    if (ref.read(newsSettingsProvider).isQuiet(DateTime.now())) return;
    ref.read(openedCardsProvider.notifier).openAll([for (final (_, g) in news) g.mark]);
    final all = ref.read(playStatusProvider(child.id));
    for (final (s, g) in news) {
      NotificationService.instance
          .showPlayDone(
            slot: s.index,
            title: '${child.name} · ${s.label} 놀이터',
            body: '‘${g.title}’ 놀이를 다 했어요. ${playLeft(all[s]!)}',
          )
          .catchError((Object e) => debugPrint('놀이터 알림 실패: $e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final child = isChild ? widget.child.copyWith(heartEnabled: true) : widget.child;
    if (isChild) ref.watch(keyArrivalProvider(child.id));
    if (!isChild && ref.watch(practiceProvider) == null) {
      for (final c in ref.watch(childrenListProvider).valueOrNull ?? const <Child>[]) {
        ref.watch(keyResendProvider(c.id));
        ref.listen(newlyPlayedProvider(c.id), (_, next) => _tellPlay(c, next));
      }
    }
    if (!child.heartEnabled) return MainShell(child: child);
    // 용돈 등급에 닿으면 그 보상이 쿠폰함에 들어간다.
    final tiers = ref.watch(tierStickersProvider(child.id).select((t) => (t?.tiers, t?.have)));
    if (tiers != _tiers && tiers.$1 != null) {
      _tiers = tiers;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(heartServiceProvider).giveTierCoupons(child.id);
      });
    }
    final mode = ref.watch(appModeProvider);
    _opened.add(mode);
    return IndexedStack(
      index: mode.index,
      children: [
        HeartShell(child: child, active: mode == AppMode.heart),
        MainShell(child: child, active: mode == AppMode.money),
        for (final m in const [AppMode.math, AppMode.science])
          _opened.contains(m)
              ? MapScreen(key: ValueKey((child.id, m)), child: child, mode: m, active: mode == m)
              : const SizedBox.shrink(),
        _opened.contains(AppMode.time)
            ? TimeScreen(child: child, active: mode == AppMode.time)
            : const SizedBox.shrink(),
      ],
    );
  }
}

/// 다섯 모드가 똑같이 쓰는 맨 위 줄: Lifecraft · 지금 모드 단추(정가운데) · 얼굴 · 톱니바퀴.
/// 모드를 바꿔도 자리가 움직이지 않는다.
class LifeTopBar extends StatelessWidget implements PreferredSizeWidget {
  const LifeTopBar({super.key, required this.child, required this.onSettings});
  final Child child;
  final VoidCallback onSettings;

  // 오늘 화면이 360×740에서 스크롤 없이 들어가야 해서 더 높이지 않는다.
  static const height = 56.0;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      titleSpacing: 0,
      centerTitle: false,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      // 바탕이 투명이라 자동 판단하면 상태바 글자가 흰색이 된다.
      systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      // 양쪽이 같은 폭을 나눠 가져서 가운데 단추가 화면 정가운데에 온다.
      title: Row(
        children: [
          Expanded(child: _WishLogo(childId: child.id)),
          if (child.heartEnabled)
            const ModeSwitch()
          else
            Flexible(
              child: Text(
                '${child.name}의 용돈',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
              ),
            ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: '프로필',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 42, height: 48),
                    icon: ChildAvatar(child: child, size: 30, editable: false),
                    onPressed: onSettings,
                  ),
                  IconButton(
                    tooltip: '설정 열기',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 42, height: 48),
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: onSettings,
                  ),
                  const SizedBox(width: AppGap.xs),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 맨 위 왼쪽 글씨. **두 번 누르면** '앱에 바라는 점'이 열린다. 새 소식이 있으면 빨간 점이 붙는다.
class _WishLogo extends ConsumerWidget {
  const _WishLogo({required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(ideaNewsProvider);
    final fresh = news.marks.isNotEmpty || news.talks.isNotEmpty;
    void open() => openHeartPage(context, IdeaPage(childId: childId));
    return Semantics(
      button: true,
      label: fresh ? 'Lifecraft, 앱에 바라는 점에 새 소식' : 'Lifecraft, 앱에 바라는 점 열기',
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: open,
        child: SizedBox(
          height: LifeTopBar.height,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: AppGap.sm),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Badge(
                isLabelVisible: fresh,
                smallSize: 8,
                backgroundColor: LifeColors.heart,
                child: const Padding(
                  padding: EdgeInsets.only(right: AppGap.sm),
                  child: LifeWordmark(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 글씨만 쓰는 로고
class LifeWordmark extends StatelessWidget {
  const LifeWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).brightness == Brightness.dark ? Colors.white : LifeColors.ink;
    return Text(
      'Lifecraft',
      textScaler: TextScaler.noScaling, // 자리가 정해진 로고라 글씨 크기 설정을 따르지 않는다.
      style: TextStyle(
        fontFamily: 'LifeLogo',
        fontSize: AppText.numSm,
        letterSpacing: -0.7,
        height: 1,
        color: ink,
      ),
    );
  }
}

/// 지금 모드만 보이는 작은 단추. 누르면 바로 아래에 다섯 모드가 펼쳐진다.
/// 폰 카메라가 화면 맨 위 가운데에 있어, 위쪽을 비우고 누를 자리만 크게 둔다.
class ModeSwitch extends ConsumerWidget {
  const ModeSwitch({super.key});

  /// 모드가 바뀌어도 단추 크기가 그대로여야 자리가 움직이지 않는다.
  static const size = Size(118, 34);

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final box = context.findRenderObject()! as RenderBox;
    final overlay = Navigator.of(context, rootNavigator: true).overlay!.context.findRenderObject();
    final at = box.localToGlobal(box.size.bottomCenter(Offset.zero), ancestor: overlay);
    final theme = Theme.of(context);
    final picked = await showGeneralDialog<AppMode>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '닫기',
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 180),
      transitionBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      pageBuilder: (_, a, _) => Theme(
        data: theme,
        child: Stack(
          children: [
            Positioned(
              top: at.dy,
              left: at.dx - _ModeMenu.width / 2,
              width: _ModeMenu.width,
              child: SizeTransition(
                sizeFactor: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
                alignment: Alignment.topCenter,
                child: _ModeMenu(now: ref.read(appModeProvider)),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) ref.read(appModeProvider.notifier).state = picked;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: '지금 ${mode.label}, 모드 바꾸기',
      excludeSemantics: true,
      onTap: () => _open(context, ref),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7), // 누를 자리는 48
          child: Container(
            width: size.width,
            height: size.height,
            padding: const EdgeInsets.only(left: 12, right: AppGap.sm),
            decoration: BoxDecoration(
              color: dark ? Colors.white12 : Colors.white,
              borderRadius: BorderRadius.circular(size.height / 2),
              border: Border.all(color: dark ? Colors.white24 : const Color(0x1F20202B)),
            ),
            child: Row(
              children: [
                PixelIcon(mode.icon, size: AppText.heading),
                const SizedBox(width: AppGap.snug),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(mode.label, style: _label(mode, dark, AppText.bodyLg)),
                  ),
                ),
                Icon(
                  Icons.expand_more,
                  size: AppText.heading,
                  color: dark ? Colors.white70 : LifeColors.sub,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _label(AppMode m, bool dark, double size) => TextStyle(
  fontSize: size,
  height: 1.1,
  letterSpacing: -0.3,
  fontWeight: FontWeight.w800,
  color: dark ? Colors.white : m.color,
);

/// 펼친 다섯 모드. Heart·Money, Math·Science, 맨 아래에 Time.
class _ModeMenu extends StatelessWidget {
  const _ModeMenu({required this.now});
  final AppMode now;

  static const width = 272.0;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget cell(AppMode m) => Expanded(
      child: Semantics(
        button: true,
        selected: m == now,
        label: m.label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => Navigator.pop(context, m),
          child: Ink(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: m == now
                  ? m.color.withValues(alpha: dark ? 0.34 : 0.13)
                  : dark
                  ? Colors.white10
                  : const Color(0x0A20202B),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  PixelIcon(m.icon, size: PixelSize.md),
                  const SizedBox(width: AppGap.sm),
                  Text(m.label, style: _label(m, dark, AppText.titleLg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Material(
      color: dark ? const Color(0xFF2A2B36) : Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppGap.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [cell(AppMode.heart), const SizedBox(width: AppGap.sm), cell(AppMode.money)],
            ),
            const SizedBox(height: AppGap.sm),
            Row(
              children: [
                cell(AppMode.math),
                const SizedBox(width: AppGap.sm),
                cell(AppMode.science),
              ],
            ),
            const SizedBox(height: AppGap.sm),
            Row(children: [cell(AppMode.time)]),
          ],
        ),
      ),
    );
  }
}
