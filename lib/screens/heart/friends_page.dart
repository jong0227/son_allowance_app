import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/app_database.dart';
import '../../data/friends.dart';
import '../../providers/heart_provider.dart';
import '../../providers/skin_provider.dart';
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
    final skin = ref.watch(activeSkinProvider);
    return HeartSubPage(
      title: '하트 친구들',
      child: HeartBody(
        gap: AppGap.cozy,
        children: [
          LifeCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final face in FoxFace.values)
                  SvgPicture.asset(Fox.path(face), height: 56, excludeFromSemantics: true),
              ],
            ),
          ),
          Text(
            skin != null && skin.info.friends.isNotEmpty && skin.info.replace
                ? '지금은 이 폰에 적용한 스킨의 친구들만 나와요. 아래 설정은 기본 그림으로 바꾸면 다시 쓰여요.'
                : '기본 친구는 여우예요. 아래에서 켠 동물 친구도 가끔 나와요.',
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
