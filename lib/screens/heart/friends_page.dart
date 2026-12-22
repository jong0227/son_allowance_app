import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/app_database.dart';
import '../../data/friends.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 부모 설정: 여우 대신 가끔 나올 동물 친구 고르기. 가족 동기화로 아이 폰에도 전해진다.
class FriendsPage extends ConsumerWidget {
  const FriendsPage({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(friendsOfProvider(child.id));
    return HeartSubPage(
      title: '여우와 동물 친구들',
      child: HeartBody(
        gap: AppGap.cozy,
        children: [
          Text(
            '하트 화면의 여우 자리에 가끔 다른 친구가 나와요. 켜 둔 친구 가운데 무작위로 고르고, 모두 끄면 여우만 나와요.',
            style: lifeText(AppText.bodyLg, height: 1.5),
          ),
          for (final f in HeartFriend.values)
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${f.title} (${f.animal})',
                      style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                    ),
                    value: on.contains(f),
                    onChanged: (v) => heartTry(
                      context,
                      () => ref.read(heartServiceProvider).saveFriends(child.id, [
                        for (final x in HeartFriend.values)
                          if (x == f ? v : on.contains(x)) x,
                      ], by: editorName(ref)),
                    ),
                  ),
                  Opacity(
                    opacity: on.contains(f) ? 1 : 0.35,
                    child: Row(
                      children: [
                        for (final face in FoxFace.values)
                          Expanded(
                            child: SvgPicture.asset(
                              Fox.friendPath(f, face),
                              height: 56,
                              excludeFromSemantics: true,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
