import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/friends.dart';
import '../providers/heart_provider.dart';
import '../theme/app_theme.dart';

/// 픽셀 아이콘(assets/heart/pixel). '게임 물건' 자리에만 쓴다 — 메뉴·버튼은 Phosphor 선 아이콘.
class PixelIcon extends StatelessWidget {
  const PixelIcon(this.name, {super.key, this.size = PixelSize.md, this.semanticLabel});

  /// 파일 이름(확장자 빼고). 예: 'heart_full', 'task_meal'
  final String name;
  final double size;
  final String? semanticLabel;

  static String path(String name) => 'assets/heart/pixel/$name.svg';

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(path(name), width: size, height: size, semanticsLabel: semanticLabel);
}

/// 도감 스티커(assets/heart/stickers). [locked]면 그림자만 보인다.
class StickerArt extends StatelessWidget {
  const StickerArt(this.id, {super.key, required this.size, this.locked = false});
  final String id;
  final double size;
  final bool locked;

  static String path(String id) => 'assets/heart/stickers/$id.svg';

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    path(id),
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: locked ? const ColorFilter.mode(Color(0xFFCFD1DE), BlendMode.srcIn) : null,
  );
}

/// 우리 여우 표정(assets/heart/fox). 축하·빈 화면·안내 자리에만, 한 화면에 많아야 한 마리.
enum FoxFace { normal, cheer, encourage, sleepy, thinking }

/// 우리 여우. 부모가 켜 둔 동물 친구가 있으면 가끔 그 친구가 대신 나온다([friendsProvider]).
/// 여우라고 이름을 부르는 자리(AI 영어 친구)는 [always]로 여우만 쓴다.
class Fox extends ConsumerStatefulWidget {
  const Fox(this.face, {super.key, this.size = 96, this.always = false});

  final FoxFace face;
  final double size;
  final bool always;

  static String _name(FoxFace f) => f == FoxFace.normal ? 'default' : f.name;
  static String path(FoxFace f) => 'assets/heart/fox/fox_${_name(f)}.svg';
  static String friendPath(HeartFriend friend, FoxFace f) =>
      'assets/heart/friends/${friend.name}_${_name(f)}.svg';

  @override
  ConsumerState<Fox> createState() => _FoxState();
}

class _FoxState extends ConsumerState<Fox> {
  // 화면이 다시 그려져도 도중에 다른 친구로 바뀌지 않게 처음에 한 번만 뽑는다.
  final _draw = Random().nextDouble();

  @override
  Widget build(BuildContext context) {
    final friend = widget.always ? null : drawFriend(ref.watch(friendsProvider), _draw);
    return SvgPicture.asset(
      friend == null ? Fox.path(widget.face) : Fox.friendPath(friend, widget.face),
      width: widget.size,
      height: widget.size,
      excludeFromSemantics: true,
    );
  }
}
