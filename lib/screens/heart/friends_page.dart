import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/app_database.dart';
import '../../data/friends.dart';
import '../../providers/heart_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 부모 설정: 기본 친구 외에 가끔 나올 동물 친구 고르기.
class FriendsPage extends ConsumerWidget {
  const FriendsPage({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(friendsOfProvider(child.id));
    return HeartSubPage(
      title: '하트 친구들',
      child: HeartBody(
        gap: AppGap.cozy,
        children: [
          Text(
            '여덟 친구가 매번 순서를 섞어 한 명씩 나와요.',
            style: lifeText(AppText.bodyLg, height: 1.5),
          ),
          LifeCard(
            child: Column(
              children: [
                for (final start in [0, 4])
                  Row(
                    children: [
                      for (final friend in HeartCompanion.values.skip(start).take(4))
                        Expanded(
                          child: Image.asset(
                            Fox.companionPath(friend, FoxFace.normal),
                            height: 68,
                            excludeFromSemantics: true,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          Text(
            '아래에서 켠 동물 친구도 가끔 나와요. 모두 끄면 위의 여덟 친구만 나와요.',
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
