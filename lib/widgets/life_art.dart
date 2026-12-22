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

/// 하트 친구들의 공통 표정. 기존 화면에서 쓰는 이름을 유지한다.
enum FoxFace { normal, cheer, encourage, sleepy, thinking }

/// 기본 친구 8명이 돌아가며 등장한다. [always]인 영어 일기에는 기본 친구만 나온다.
class Fox extends ConsumerStatefulWidget {
  const Fox(this.face, {super.key, this.size = 96, this.always = false});

  final FoxFace face;
  final double size;
  final bool always;

  static String _name(FoxFace f) => f == FoxFace.normal ? 'default' : f.name;
  static String path(FoxFace f) => 'assets/heart/fox/fox_${_name(f)}.svg';
  static String companionPath(HeartCompanion friend, FoxFace face) =>
      'assets/heart/companions/${friend.name}_${face.name}.png';
  static String friendPath(HeartFriend friend, FoxFace f) =>
      'assets/heart/friends/${friend.name}_${_name(f)}.svg';

  @override
  ConsumerState<Fox> createState() => _FoxState();
}

class _FoxState extends ConsumerState<Fox> {
  static final _rotation = CompanionRotation();
  // 실제로 기본 친구를 표시할 때 한 번만 뽑는다. 표정이 바뀌어도 같은 친구다.
  late final _companion = _rotation.next();
  final _draw = Random().nextDouble();

  @override
  Widget build(BuildContext context) {
    final friend = widget.always ? null : drawFriend(ref.watch(friendsProvider), _draw);
    if (friend == null) {
      return Image.asset(
        Fox.companionPath(_companion, widget.face),
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    return SvgPicture.asset(
      Fox.friendPath(friend, widget.face),
      width: widget.size,
      height: widget.size,
      excludeFromSemantics: true,
    );
  }
}
