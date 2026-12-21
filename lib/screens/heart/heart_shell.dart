import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/child_avatar.dart';
import '../../widgets/life_art.dart';
import '../life_shell.dart';
import '../settings_screen.dart';

/// 하트 모드의 탭 위치.
final heartTabIndexProvider = StateProvider<int>((ref) => 0);

/// 이 아이의 하트 잔액(원장 합계). 하트 표가 바뀌면 다시 센다.
final heartBalanceProvider = StreamProvider.family<int, String>((ref, childId) {
  final db = ref.watch(databaseProvider);
  return db
      .customSelect(
        'SELECT COALESCE(SUM(amount), 0) AS s FROM heart_ledger '
        'WHERE child_id = ? AND deleted_at IS NULL',
        variables: [Variable.withString(childId)],
        readsFrom: {db.heartLedger},
      )
      .watchSingle()
      .map((r) => r.read<int>('s'));
});

// 틀 아이콘: Phosphor 패키지(phosphor_flutter 2.1.0)가 Flutter 3.44에서 컴파일되지 않아
// (IconData가 final로 바뀜) 당분간 Material 선 아이콘을 쓴다. DESIGN-BRIEF 4-0 참고.
class _Tab {
  const _Tab(this.label, this.icon, this.selected);
  final String label;
  final IconData icon;
  final IconData selected;
}

/// 하트 모드 껍데기. 아이와 부모의 아래 메뉴가 다르다(PLAN 3장).
/// 각 화면은 다음 작업에서 채운다 — 지금은 자리만 있다.
class HeartShell extends ConsumerStatefulWidget {
  const HeartShell({super.key, required this.child, this.active = true});
  final Child child;

  /// 지금 하트 모드가 보이는지. 안 보일 때는 뒤로가기를 처리하지 않는다.
  final bool active;

  @override
  ConsumerState<HeartShell> createState() => _HeartShellState();
}

class _HeartShellState extends ConsumerState<HeartShell> {
  /// 하트 모드는 밝은 화면만 있다(DESIGN-BRIEF 4장). 폰이 다크모드여도 글자가 묻히지 않게 고정.
  static final _theme = buildLightTheme();

  DateTime? _lastBackAt;

  static const _childTabs = [
    _Tab('오늘', Icons.event_available_outlined, Icons.event_available),
    _Tab('내 기록', Icons.bar_chart_outlined, Icons.bar_chart),
    _Tab('올리기', Icons.add_circle_outline, Icons.add_circle),
    _Tab('하트 가게', Icons.storefront_outlined, Icons.storefront),
  ];
  static const _parentTabs = [
    _Tab('칭찬하기', Icons.chat_bubble_outline, Icons.chat_bubble),
    _Tab('할 일 관리', Icons.checklist_outlined, Icons.checklist),
    _Tab('가족회의', Icons.groups_outlined, Icons.groups),
  ];

  void _handleBack() {
    if (!widget.active) return;
    if (ref.read(heartTabIndexProvider) != 0) {
      ref.read(heartTabIndexProvider.notifier).state = 0;
      _lastBackAt = null;
      return;
    }
    final now = DateTime.now();
    final last = _lastBackAt;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackAt = now;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('한 번 더 누르면 앱이 꺼져요'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final tabs = isChild ? _childTabs : _parentTabs;
    final index = ref.watch(heartTabIndexProvider).clamp(0, tabs.length - 1);
    final child = widget.child;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Theme(
        data: _theme,
        child: Container(
          decoration: const BoxDecoration(gradient: LifeColors.heartBackground),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              // 바탕이 투명이라 자동 판단하면 상태바 글자가 흰색이 된다.
              systemOverlayStyle: SystemUiOverlayStyle.dark,
              centerTitle: true,
              title: const ModeSwitch(),
              actions: [
                // 설정은 오른쪽 위 얼굴 아이콘으로(DESIGN-BRIEF 2장).
                IconButton(
                  tooltip: '설정',
                  icon: ChildAvatar(child: child, size: 32),
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => _SettingsPage(child: child))),
                ),
                const SizedBox(width: AppGap.xs),
              ],
            ),
            body: SafeArea(
              top: false,
              child: index == 0 && isChild
                  ? _ChildToday(child: child)
                  : _ComingSoon(title: tabs[index].label),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => ref.read(heartTabIndexProvider.notifier).state = i,
              indicatorColor: LifeColors.fog,
              destinations: [
                for (final t in tabs)
                  NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.selected, color: LifeColors.ink),
                    label: t.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 얼굴 아이콘으로 여는 설정. 값을 바꾸면 바로 보이도록 아이 정보를 계속 지켜본다
/// (열 때 받은 값만 쓰면 스위치를 눌러도 그대로인 것처럼 보인다).
class _SettingsPage extends ConsumerWidget {
  const _SettingsPage({required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kids = ref.watch(childrenListProvider).valueOrNull ?? const <Child>[];
    final now = kids.firstWhere((c) => c.id == child.id, orElse: () => child);
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: SettingsScreen(child: now),
    );
  }
}

/// 아이 '오늘' 화면의 첫 모습: 내 하트 수와 여우 인사. 할 일·여섯 가지 힘은 다음 작업.
class _ChildToday extends ConsumerWidget {
  const _ChildToday({required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(heartBalanceProvider(child.id)).valueOrNull ?? 0;
    return ListView(
      padding: const EdgeInsets.all(AppGap.lg),
      children: [
        Row(
          children: [
            const Text(
              '오늘',
              style: TextStyle(
                fontSize: AppText.numMd,
                fontWeight: FontWeight.w900,
                color: LifeColors.ink,
              ),
            ),
            const Spacer(),
            const Text(
              '내 하트',
              style: TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w600,
                color: LifeColors.sub,
              ),
            ),
            const SizedBox(width: AppGap.snug),
            const PixelIcon('heart_full', size: PixelSize.sm, semanticLabel: '하트'),
            const SizedBox(width: AppGap.xs),
            Text(
              '$balance',
              style: const TextStyle(
                fontSize: AppText.numLg,
                fontWeight: FontWeight.w900,
                color: LifeColors.heart,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppGap.xxl),
        const _ComingSoonBody(
          face: FoxFace.normal,
          title: '안녕! 오늘 할 일은 곧 여기에 나와요',
          body: '할 일 체크와 여섯 가지 힘은 다음 업데이트에서 만들어요.',
        ),
      ],
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppGap.lg),
    children: [
      const SizedBox(height: AppGap.xxl),
      _ComingSoonBody(face: FoxFace.sleepy, title: '$title 화면을 준비하고 있어요', body: '다음 업데이트에서 만나요.'),
    ],
  );
}

class _ComingSoonBody extends StatelessWidget {
  const _ComingSoonBody({required this.face, required this.title, required this.body});
  final FoxFace face;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(AppGap.xl),
      child: Column(
        children: [
          Fox(face, size: 120),
          const SizedBox(height: AppGap.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: AppText.titleLg,
              fontWeight: FontWeight.w800,
              color: LifeColors.ink,
            ),
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: AppText.body, color: LifeColors.sub),
          ),
        ],
      ),
    ),
  );
}
