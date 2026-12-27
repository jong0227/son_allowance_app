import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../practice.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import 'heart_shell.dart';
import 'heart_widgets.dart';
import 'praise_screen.dart';
import 'record_screen.dart';
import 'shop_screen.dart';
import 'story_screen.dart';
import 'today_screen.dart';

/// 부모가 보는 아이 화면의 탭(아이 폰 아래 메뉴와 같은 차례).
final childViewTabProvider = StateProvider<int>((ref) => 0);

/// 아이 화면의 [tab]으로 간다. 부모 폰에서는 '아이 기록' 안에서만 옮긴다.
void goChildTab(WidgetRef ref, int tab) {
  final isChild = ref.read(settingsProvider).isChild;
  ref.read((isChild ? heartTabIndexProvider : childViewTabProvider).notifier).state = tab;
}

/// 부모의 '아이 기록': 아이 폰에 보이는 화면을 그대로 본다(가족회의는 부모 탭에 따로 있다).
/// 체크·이야기·신청처럼 아이가 하는 일은 [asChild]가 막고 이유를 알려 준다.
class ChildViewScreen extends ConsumerWidget {
  const ChildViewScreen({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(childViewTabProvider);
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeartParentHeader(title: '아이 기록', child: child, note: '보기만 할 수 있어요'),
                const SizedBox(height: AppGap.sm),
                PracticeCard(childTab: tab),
                HeartTabs(
                  labels: const ['오늘', '내 기록', '이야기', '하트 가게'],
                  value: tab,
                  onChanged: (i) => goChildTab(ref, i),
                ),
                const SizedBox(height: AppGap.snug),
              ],
            ),
          ),
        ),
        Expanded(
          child: KeyedSubtree(
            key: ValueKey(tab),
            child: switch (tab) {
              0 => TodayScreen(child: child),
              1 => RecordScreen(child: child),
              heartStoryTab => StoryScreen(child: child),
              _ => ShopScreen(child: child),
            },
          ),
        ),
      ],
    );
  }
}
