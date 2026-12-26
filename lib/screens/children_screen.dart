import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/database_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/child_avatar.dart';

/// 부모 폰에서 볼 아이를 고르고, 잘못 생긴 빈 프로필을 치운다.
///
/// 엄마 아빠가 각자 이름을 다르게 적고 나중에 연결하면 같은 아이가 둘로 남는다.
class ChildrenPage extends ConsumerWidget {
  const ChildrenPage({super.key, this.now});

  /// 지금 보고 있는 아이
  final String? now;

  Future<void> _hide(BuildContext context, WidgetRef ref, Child kid, int records) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('‘${kid.name}’ 프로필을 치울까요?'),
        content: Text(
          '${records == 0 ? '남긴 기록이 없는 프로필이에요.' : '이 프로필에 남긴 기록 $records개도 함께 안 보여요. 다른 아이에게 옮겨지지 않아요.'}\n\n'
          '연결된 가족 폰에서도 모두 사라지고, 앱에서 되돌릴 수 없어요.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('그대로 두기')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('치우기')),
        ],
      ),
    );
    if (ok == true) await ref.read(databaseProvider).hideChild(kid.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kids = ref.watch(childrenListProvider).valueOrNull ?? const <Child>[];
    return MoneySurface(
      child: Scaffold(
        appBar: AppBar(title: const Text('아이 바꾸기')),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(AppGap.lg),
            children: [
              const Text('이 폰에서 볼 아이를 눌러 주세요. 같은 아이가 둘이면 기록이 없는 쪽을 치우면 돼요.'),
              const SizedBox(height: AppGap.md),
              for (final kid in kids)
                Card(
                  child: FutureBuilder<int>(
                    future: ref.watch(databaseProvider).childDataCount(kid.id),
                    builder: (context, snap) {
                      final records = snap.data;
                      return ListTile(
                        leading: ChildAvatar(child: kid, size: 40, editable: false),
                        title: Text(kid.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                          [
                            if (kid.id == now) '지금 보는 아이',
                            if (records != null) records == 0 ? '기록 없음' : '기록 $records개',
                          ].join(' · '),
                        ),
                        trailing: kid.id == now || kids.length < 2 || records == null
                            ? null
                            : TextButton(
                                onPressed: () => _hide(context, ref, kid, records),
                                child: const Text('치우기'),
                              ),
                        onTap: () {
                          ref.read(selectedChildIdProvider.notifier).state = kid.id;
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
