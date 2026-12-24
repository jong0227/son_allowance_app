import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/heart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/child_avatar.dart';
import '../widgets/life_art.dart';
import 'heart/heart_shell.dart';
import 'main_shell.dart';
import 'map_screen.dart';

/// 네 모드. 단추는 2×2로 이 순서대로 놓인다.
enum AppMode {
  heart('Heart', 'heart_full', LifeColors.heart),
  money('Money', 'bill', LifeColors.money),
  math('Math', 'mode_math', LifeColors.over),
  science('Science', 'mode_science', LifeColors.lav);

  const AppMode(this.label, this.icon, this.color);
  final String label, icon;
  final Color color;
}

/// 지금 보고 있는 모드. 앱을 열면 하트 모드가 먼저 나온다(하트가 켜진 아이만).
final appModeProvider = StateProvider<AppMode>((ref) => AppMode.heart);

/// 맨 위 2×2 단추로 네 모드를 오간다. 지도(Math·Science)는 처음 누를 때 만든다.
///
/// 하트가 꺼진 아이(기본값)는 지금 앱과 똑같이 용돈 화면만 나온다.
/// 용돈 화면(MainShell)은 하트 모드에서도 뒤에 살려 둔다 — 앱 시작 때 동기화 재연결·
/// 용돈 일정 확보 같은 일을 MainShell이 하기 때문이다.
class LifeShell extends ConsumerStatefulWidget {
  const LifeShell({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<LifeShell> createState() => _LifeShellState();
}

class _LifeShellState extends ConsumerState<LifeShell> {
  /// 한 번이라도 연 지도. 다른 모드로 가도 보던 자리를 지키려고 살려 둔다.
  final _opened = <AppMode>{};

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void didUpdateWidget(LifeShell old) {
    super.didUpdateWidget(old);
    if (old.child.id != widget.child.id || old.child.heartEnabled != widget.child.heartEnabled) {
      _seed();
    }
  }

  /// 하트를 처음 켠 아이에게 기본 할 일을 넣어 둔다.
  void _seed() {
    if (widget.child.heartEnabled) ref.read(heartServiceProvider).seedStarters(widget.child.id);
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (!child.heartEnabled) return MainShell(child: child);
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
      ],
    );
  }
}

/// 네 모드가 똑같이 쓰는 맨 위 줄: Lifecraft · 2×2 단추(정가운데) · 얼굴 · 톱니바퀴.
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
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 14, right: AppGap.xs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: LifeWordmark(),
              ),
            ),
          ),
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

/// 글씨만 쓰는 로고
class LifeWordmark extends StatelessWidget {
  const LifeWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).brightness == Brightness.dark ? Colors.white : LifeColors.ink;
    return Text.rich(
      const TextSpan(
        children: [
          TextSpan(
            text: 'Life',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          TextSpan(
            text: 'craft',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      semanticsLabel: 'Lifecraft',
      textScaler: TextScaler.noScaling, // 자리가 정해진 로고라 글씨 크기 설정을 따르지 않는다.
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: AppText.titleLg,
        letterSpacing: -0.9,
        height: 1,
        color: ink,
      ),
    );
  }
}

/// 2×2 모드 단추. 위는 Heart·Money, 아래는 Math·Science.
class ModeSwitch extends ConsumerWidget {
  const ModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget cell(AppMode m) {
      final on = m == mode;
      return Semantics(
        button: true,
        selected: on,
        label: m.label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          onTap: () => ref.read(appModeProvider.notifier).state = m,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 74,
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: AppGap.snug),
            decoration: BoxDecoration(
              color: !on
                  ? Colors.transparent
                  : dark
                  ? Colors.white24
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              boxShadow: on && !dark
                  ? const [BoxShadow(color: Color(0x1F20202B), blurRadius: 5, offset: Offset(0, 1))]
                  : null,
            ),
            // 글씨를 크게 키운 폰에서도 칸을 넘지 않게
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Opacity(
                    opacity: on ? 1 : 0.6,
                    child: PixelIcon(m.icon, size: AppText.titleLg),
                  ),
                  const SizedBox(width: AppGap.xs),
                  Text(
                    m.label,
                    style: TextStyle(
                      fontSize: AppText.label,
                      height: 1.1,
                      letterSpacing: -0.3,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      color: dark
                          ? (on ? Colors.white : Colors.white70)
                          : (on ? m.color : LifeColors.sub),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: dark ? Colors.white10 : const Color(0x1420202B),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppGap.xxs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final row in const [
              [AppMode.heart, AppMode.money],
              [AppMode.math, AppMode.science],
            ])
              Row(mainAxisSize: MainAxisSize.min, children: [for (final m in row) cell(m)]),
          ],
        ),
      ),
    );
  }
}
