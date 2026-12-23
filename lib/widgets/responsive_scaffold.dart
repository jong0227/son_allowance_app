import '../theme/app_theme.dart';
import 'package:flutter/material.dart';

/// 갤럭시 폴드7(펼치면 넓은 화면) / 플립5(좁은 화면) 대응.
/// 화면 너비가 600dp 이상이면 NavigationRail을, 이하면 하단 네비게이션 바를 쓴다.
class ResponsiveScaffold extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<Widget> pages;
  final List<NavigationDestination> destinations;
  final Widget titleWidget;

  /// 제목줄 왼쪽 끝
  final Widget? leading;

  /// 제목줄 오른쪽 끝
  final List<Widget> actions;

  const ResponsiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.pages,
    required this.destinations,
    required this.titleWidget,
    this.leading,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return MoneySurface(child: Builder(builder: _layout));
  }

  Widget _layout(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 600;
    final appBar = AppBar(
      centerTitle: true,
      leading: leading,
      title: titleWidget,
      actions: actions,
    );
    final body = IndexedStack(index: selectedIndex, children: pages);

    if (isWide) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            NavigationRail(
              scrollable: true,
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        destinations: destinations,
      ),
    );
  }
}
