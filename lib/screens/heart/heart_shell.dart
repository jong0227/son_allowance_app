import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../practice.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../life_shell.dart';
import '../settings_screen.dart';
import 'child_view.dart';
import 'family_tab.dart';
import 'heart_widgets.dart';
import 'meeting_screen.dart';
import 'praise_screen.dart';
import 'record_screen.dart';
import 'shop_screen.dart';
import 'story_screen.dart';
import 'tasks_screen.dart';
import 'today_screen.dart';

/// 하트 모드의 탭 위치.
final heartTabIndexProvider = StateProvider<int>((ref) => 0);

/// 아이 메뉴에서 '이야기'의 자리(오늘 화면에서 바로 넘어간다).
const heartStoryTab = 2;

/// 아이 메뉴에서 '가족회의'의 자리
const heartFamilyTab = 4;

/// 부모 메뉴에서 '할 일·소원'의 자리
const parentTasksTab = 2;

/// '내 기록' 점검표에서 누른 날과 할 일. 오늘 화면이 열리면서 그 날로 가고 그 할 일에 테를 두른다.
final todayFocusProvider = StateProvider<({DateTime date, String? taskId})?>((ref) => null);

// 틀 아이콘: Phosphor 패키지(phosphor_flutter 2.1.0)가 Flutter 3.44에서 컴파일되지 않아
// (IconData가 final로 바뀜) 당분간 Material 선 아이콘을 쓴다. DESIGN-BRIEF 4-0 참고.
class _Tab {
  const _Tab(this.label, this.icon, this.selected);
  final String label;
  final IconData icon;
  final IconData selected;
}

/// 하트 모드 껍데기. 아이와 부모의 아래 메뉴가 다르다(PLAN 3장).
class HeartShell extends ConsumerStatefulWidget {
  const HeartShell({super.key, required this.child, this.active = true});
  final Child child;

  /// 지금 하트 모드가 보이는지. 안 보일 때는 뒤로가기를 처리하지 않는다.
  final bool active;

  @override
  ConsumerState<HeartShell> createState() => _HeartShellState();
}

class _HeartShellState extends ConsumerState<HeartShell> {
  DateTime? _lastBackAt;

  static const _childTabs = [
    _Tab('오늘', Icons.event_available_outlined, Icons.event_available),
    _Tab('내 기록', Icons.bar_chart_outlined, Icons.bar_chart),
    _Tab('이야기', Icons.edit_note_outlined, Icons.edit_note),
    _Tab('하트 가게', Icons.storefront_outlined, Icons.storefront),
    _Tab('가족회의', Icons.groups_outlined, Icons.groups),
  ];
  static const _parentTabs = [
    _Tab('칭찬하기', Icons.chat_bubble_outline, Icons.chat_bubble),
    _Tab('아이 기록', Icons.face_outlined, Icons.face),
    _Tab('할 일·소원', Icons.checklist_outlined, Icons.checklist),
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
      (ref.read(practiceProvider) ?? SystemNavigator.pop)();
      return;
    }
    _lastBackAt = now;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ref.read(practiceProvider) == null ? '한 번 더 누르면 앱이 꺼져요' : '한 번 더 누르면 체험이 끝나요',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  static Widget _badge(int? n, Widget icon) =>
      Badge(label: Text('$n'), isLabelVisible: (n ?? 0) > 0, child: icon);

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final tabs = isChild ? _childTabs : _parentTabs;
    // 빨간 동그라미: 아이는 새 댓글과 새 쿠폰, 부모는 아이가 부탁한 것과 새 댓글
    final id = widget.child.id;
    final talks = ref.watch(newCommentsProvider(id)).values.fold(0, (a, n) => a + n);
    final badges = isChild
        ? {heartStoryTab: talks, 
            3: ref.watch(newCouponsProvider(id)).length +
                ref.watch(newAnswersProvider(id)).length,
          }
        : {
            0: talks +
                ref.watch(waitingWishesProvider(id)).length +
                ref.watch(waitingAsksProvider(id)).length,
          };
    final index = ref.watch(heartTabIndexProvider).clamp(0, tabs.length - 1);
    final child = widget.child;
    void settings() =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SettingsPage(child: child)));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Theme(
        data: heartTheme,
        child: Container(
          decoration: const BoxDecoration(gradient: LifeColors.heartBackground),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: LifeTopBar(child: child, onSettings: settings),
            body: SafeArea(
              top: false,
              // 아이를 바꾸면 고른 날짜 같은 화면 상태도 새로 시작한다.
              child: KeyedSubtree(
                key: ValueKey('${child.id}/$isChild/$index'),
                child: switch ((isChild, index)) {
                  (true, 0) => TodayScreen(child: child),
                  (true, 1) => RecordScreen(child: child),
                  (true, heartStoryTab) => StoryScreen(child: child),
                  (true, 3) => ShopScreen(child: child),
                  (true, heartFamilyTab) => FamilyTab(child: child),
                  (false, 0) => PraiseScreen(child: child),
                  (false, 1) => ChildViewScreen(child: child),
                  (false, 2) => TasksScreen(child: child),
                  _ => MeetingScreen(child: child),
                },
              ),
            ),
            bottomNavigationBar: NavigationBar(
              height: 64,
              selectedIndex: index,
              onDestinationSelected: (i) => ref.read(heartTabIndexProvider.notifier).state = i,
              indicatorColor: LifeColors.fog,
              destinations: [
                for (final (i, t) in tabs.indexed)
                  NavigationDestination(
                    icon: _badge(badges[i], Icon(t.icon)),
                    selectedIcon: _badge(badges[i], Icon(t.selected, color: LifeColors.ink)),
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
