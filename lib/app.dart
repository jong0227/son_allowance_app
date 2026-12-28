import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/database_provider.dart';
import 'data/app_database.dart';
import 'demo.dart';
import 'providers/news_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/lock_screen.dart';
import 'screens/life_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/skin_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/update_dialog.dart';

final _demoNavigator = GlobalKey<NavigatorState>();

final _unlockedProvider = StateProvider<bool>((ref) => false);

class AllowanceApp extends ConsumerWidget {
  const AllowanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Allowance Manager',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      navigatorKey: kDemo ? _demoNavigator : null,
      builder: kDemo ? (_, child) => DemoFrame(navigator: _demoNavigator, child: child!) : null,
      home: const _RootGate(),
    );
  }
}

class _RootGate extends ConsumerWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    final settings = ref.watch(settingsProvider);
    final unlocked = ref.watch(_unlockedProvider);
    ref.listen(selectedChildIdProvider, (_, id) {
      if (id != null) ref.read(sharedPreferencesProvider).setString(kSelectedChildKey, id);
    });

    return childrenAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('오류: $e'))),
      data: (children) {
        if (children.isEmpty || settings.deviceOwner == null) {
          return const OnboardingScreen();
        }

        if (settings.lockEnabled && !unlocked) {
          return LockScreen(onUnlocked: () => ref.read(_unlockedProvider.notifier).state = true);
        }

        // 자녀 기기: 이 폰이 어느 아이 것인지로 화면을 고정한다.
        if (settings.isChild) {
          final mine = settings.deviceChildId;
          final owned = children.where((c) => c.id == mine).toList();
          if (owned.isNotEmpty) {
            return SkinInbox(
              child: UpdateGate(child: NewsGate(child: LifeShell(child: owned.first))),
            );
          }
          if (children.length == 1) {
            // 아이가 하나뿐이면 묻지 않고 정한다(업데이트 전부터 쓰던 아이 폰도 여기서 자동 지정).
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(settingsProvider.notifier).setDeviceChildId(children.first.id);
            });
            return SkinInbox(
              child: UpdateGate(child: NewsGate(child: LifeShell(child: children.first))),
            );
          }
          return _PickDeviceChild(children: children);
        }

        final selectedId = ref.watch(selectedChildIdProvider);
        final child = children.firstWhere((c) => c.id == selectedId, orElse: () => children.first);
        if (selectedId != child.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(selectedChildIdProvider.notifier).state = child.id;
          });
        }

        return SkinInbox(
          child: UpdateGate(child: NewsGate(child: LifeShell(child: child))),
        );
      },
    );
  }
}

/// 아이가 둘 이상인 가족에서 자녀 기기가 아직 "누구 폰"인지 모를 때 한 번 묻는다.
class _PickDeviceChild extends ConsumerWidget {
  const _PickDeviceChild({required this.children});
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppGap.xxl),
          children: [
            const SizedBox(height: AppGap.xxl),
            Text(
              '누구 폰인가요?',
              style: TextStyle(fontSize: AppText.heading, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppGap.sm),
            const Text('한 번 고르면 이 폰은 계속 그 아이 화면으로 열려요.'),
            const SizedBox(height: AppGap.xl),
            for (final c in children)
              Card(
                child: ListTile(
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => ref.read(settingsProvider.notifier).setDeviceChildId(c.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
