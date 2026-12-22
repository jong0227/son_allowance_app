import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../theme/app_theme.dart';
import '../widgets/life_art.dart';
import 'heart/heart_shell.dart';
import 'main_shell.dart';

/// 두 모드: 하트(Heartcraft) / 용돈(Moneycraft). DESIGN-BRIEF 2장.
enum AppMode { heart, money }

/// 지금 보고 있는 모드. 앱을 열면 하트 모드가 먼저 나온다(하트가 켜진 아이만).
final appModeProvider = StateProvider<AppMode>((ref) => AppMode.heart);

/// 맨 위 [Heart | Money] 스위치로 두 모드를 오간다.
///
/// 하트가 꺼진 아이(기본값)는 지금 앱과 똑같이 용돈 화면만 나온다.
/// 용돈 화면(MainShell)은 하트 모드에서도 뒤에 살려 둔다 — 앱 시작 때 동기화 재연결·
/// 용돈 일정 확보 같은 일을 MainShell이 하기 때문이다.
class LifeShell extends ConsumerWidget {
  const LifeShell({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!child.heartEnabled) return MainShell(child: child);
    final mode = ref.watch(appModeProvider);
    return IndexedStack(
      index: mode == AppMode.heart ? 0 : 1,
      children: [
        HeartShell(child: child, active: mode == AppMode.heart),
        MainShell(child: child, active: mode == AppMode.money),
      ],
    );
  }
}

/// [Heart | Money] 스위치. 아이콘 아래에 작은 이름을 달아 폭을 줄였다.
/// 두 모드의 제목줄에 같은 모양으로 들어간다.
class ModeSwitch extends ConsumerWidget {
  const ModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget side(AppMode m, String icon, String label, Color color) {
      final on = m == mode;
      return Semantics(
        button: true,
        selected: on,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => ref.read(appModeProvider.notifier).state = m,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 54,
            height: 42,
            decoration: BoxDecoration(
              color: !on
                  ? Colors.transparent
                  : dark
                  ? Colors.white24
                  : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: on && !dark
                  ? const [BoxShadow(color: Color(0x1F20202B), blurRadius: 5, offset: Offset(0, 1))]
                  : null,
            ),
            // 글씨를 크게 키운 폰에서도 칸을 넘지 않게
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: on ? 1 : 0.5,
                    child: PixelIcon(icon, size: AppText.numMd),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: AppText.micro,
                      height: 1.3,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      color: dark
                          ? (on ? Colors.white : Colors.white60)
                          : (on ? color : LifeColors.sub),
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
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            side(AppMode.heart, 'heart_full', 'Heart', LifeColors.heart),
            side(AppMode.money, 'coin', 'Money', LifeColors.money),
          ],
        ),
      ),
    );
  }
}
