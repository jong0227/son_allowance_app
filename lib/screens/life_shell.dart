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

/// [Heart | Money] 알약 스위치. 두 모드의 제목줄에 같은 모양으로 들어간다.
class ModeSwitch extends ConsumerWidget {
  const ModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider);
    return SegmentedButton<AppMode>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity(horizontal: -2, vertical: -2),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      segments: const [
        ButtonSegment(
          value: AppMode.heart,
          icon: PixelIcon('heart_full', size: AppText.numSm),
          label: Text('Heart'),
        ),
        ButtonSegment(
          value: AppMode.money,
          icon: PixelIcon('coin', size: AppText.numSm),
          label: Text('Money'),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) => ref.read(appModeProvider.notifier).state = s.first,
    );
  }
}
