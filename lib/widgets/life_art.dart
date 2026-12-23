import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../data/friends.dart';
import '../providers/heart_provider.dart';
import '../providers/skin_provider.dart';
import '../theme/app_theme.dart';
import 'character_pop.dart';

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

/// 어느 친구가 나왔는지. 같은 것을 넘기면 다른 자리에서도 같은 친구가 나온다.
class FoxCast {
  static final _rotation = CastRotation();
  final _draw = Random().nextDouble();
  // 실제로 보여 줄 때 한 번만 뽑는다. 표정이 바뀌어도 같은 친구다.
  String? _who;

  String pick(List<String> cast) {
    if (!cast.contains(_who)) _who = _rotation.next(cast);
    return _who!;
  }
}

/// 하트 친구가 크게 튀어나온다. 누를 때마다 표정과 동작이 바뀐다.
void popFox(
  BuildContext context,
  List<String> lines, {
  FoxFace face = FoxFace.cheer,
  FoxCast? cast,
  bool burst = true,
}) {
  final who = cast ?? FoxCast();
  popCharacter(
    context,
    lines: lines,
    burst: burst,
    figure: (turn, size) => foxFigure(who, turn, size, face),
  );
}

Widget foxFigure(FoxCast cast, int turn, double size, [FoxFace first = FoxFace.cheer]) => Fox(
  turn == 0 ? first : const [FoxFace.normal, FoxFace.cheer, FoxFace.encourage][turn % 3],
  size: size,
  cast: cast,
);

/// 친구 그림. 여우가 기본이고, 켜 둔 동물 친구가 가끔 대신 나온다.
/// 스킨에 친구가 있으면 여우 대신(또는 여우와 함께) 돌아가며 나온다.
/// [always]인 영어 일기에는 동물 친구가 끼어들지 않는다.
class Fox extends ConsumerStatefulWidget {
  const Fox(this.face, {super.key, this.size = 96, this.always = false, this.cast});

  final FoxFace face;
  final FoxCast? cast;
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
  final _own = FoxCast();

  @override
  Widget build(BuildContext context) {
    final who = widget.cast ?? _own;
    final skin = ref.watch(activeSkinProvider);
    final friends = [...?skin?.info.friends.map((f) => f.key)];
    final onlySkin = friends.isNotEmpty && skin!.info.replace;
    final animal = widget.always || onlySkin ? null : drawFriend(ref.watch(friendsProvider), who._draw);
    final path = animal == null ? Fox.path(widget.face) : Fox.friendPath(animal, widget.face);
    final drawn = SvgPicture.asset(
      path,
      width: widget.size,
      height: widget.size,
      excludeFromSemantics: true,
    );
    if (animal != null || friends.isEmpty) return drawn;

    final cast = [if (!onlySkin) foxKey, ...friends];
    final key = who.pick(cast);
    if (key == foxKey) return drawn;
    return SkinImage(
      skin!.file(skin.info.friendFile(key, widget.face.name)),
      size: widget.size,
      fallback: drawn,
    );
  }
}

/// 스킨 그림 한 장. 파일이 없거나 망가졌으면 [fallback]이 나온다.
class SkinImage extends StatelessWidget {
  const SkinImage(this.file, {super.key, required this.size, required this.fallback});
  final File file;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => Image.file(
    file,
    width: size,
    height: size,
    fit: BoxFit.contain,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
    gaplessPlayback: true,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => fallback,
  );
}
