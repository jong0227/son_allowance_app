import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  Widget build(BuildContext context) => SvgPicture.asset(
        path(name),
        width: size,
        height: size,
        semanticsLabel: semanticLabel,
      );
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

class Fox extends StatelessWidget {
  const Fox(this.face, {super.key, this.size = 96});

  final FoxFace face;
  final double size;

  static String path(FoxFace f) => 'assets/heart/fox/fox_${switch (f) {
        FoxFace.normal => 'default',
        FoxFace.cheer => 'cheer',
        FoxFace.encourage => 'encourage',
        FoxFace.sleepy => 'sleepy',
        FoxFace.thinking => 'thinking',
      }}.svg';

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset(path(face), width: size, height: size, excludeFromSemantics: true);
}
