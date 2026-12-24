import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/classic_provider.dart';
import '../theme/app_theme.dart';

/// 용돈 홈 맨 위에서 구버전과 새 버전 디자인을 오가는 작은 단추.
class ClassicSwitch extends ConsumerWidget {
  const ClassicSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classic = ref.watch(classicMoneyProvider);
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: () => ref.read(classicMoneyProvider.notifier).set(!classic),
        icon: const Icon(Icons.swap_horiz, size: 18),
        label: Text(classic ? '새 버전으로 가기' : '구버전으로 가기'),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: AppText.label,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
