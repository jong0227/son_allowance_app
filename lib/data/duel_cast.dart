import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/skin_provider.dart';
import '../services/duel.dart';
import 'friends.dart';
import 'stickers.dart';

/// 그림 하나. 앱 그림이면 [asset], 스킨 그림이면 [file].
typedef DuelArt = ({String? asset, File? file});

/// 대결에 나오는 선수
class DuelCharacter {
  const DuelCharacter(this.id, this.name, this.weapon, this.art, this.happy, {this.stickers = 0});
  final String id, name;
  final DuelWeapon weapon;
  final DuelArt art, happy;

  /// 스티커를 이만큼 모으면 열린다. 0이면 처음부터 있다.
  final int stickers;
}

DuelArt _asset(String path) => (asset: path, file: null);

const _friendWeapons = {
  HeartFriend.penguin: DuelWeapon.snowball,
  HeartFriend.turtle: DuelWeapon.shell,
  HeartFriend.owl: DuelWeapon.sniper,
  HeartFriend.frog: DuelWeapon.pistols,
  HeartFriend.dino: DuelWeapon.firebomb,
  HeartFriend.whale: DuelWeapon.water,
};

/// 스티커 도감에서 이 스티커가 열리면 선수도 열린다. 그림은 assets/heart/duel/{id}.svg
const _stickerWeapons = {
  'bear': DuelWeapon.rocket,
  'squirrel': DuelWeapon.acorns,
  'hedgehog': DuelWeapon.spikes,
  'crab': DuelWeapon.claw,
  'octopus': DuelWeapon.ink,
  'ufo': DuelWeapon.laser,
  'astronaut': DuelWeapon.stars,
};

final _basic = [
  DuelCharacter('fox', '여우', DuelWeapon.shotgun, _asset('assets/heart/fox/fox_default.svg'),
      _asset('assets/heart/fox/fox_cheer.svg')),
  for (final MapEntry(key: f, value: w) in _friendWeapons.entries)
    DuelCharacter(f.name, f.title, w, _asset('assets/heart/friends/${f.name}_default.svg'),
        _asset('assets/heart/friends/${f.name}_cheer.svg')),
];

final _fromStickers = [
  for (final (i, s) in stickerPages.expand((p) => p.stickers).indexed)
    if (_stickerWeapons[s.id] case final w?)
      DuelCharacter(s.id, s.name, w, _asset('assets/heart/duel/${s.id}.svg'),
          _asset('assets/heart/duel/${s.id}.svg'),
          stickers: i + 1),
];

/// 스킨을 쓰면 기본 친구들 대신 스킨의 친구들이 나온다('함께' 스킨이면 같이 나온다).
/// 스티커로 여는 선수는 언제나 있다. 스킨 그림은 이 폰의 스킨 폴더에서 바로 읽는다.
final duelCharactersProvider = Provider<List<DuelCharacter>>((ref) {
  final skin = ref.watch(activeSkinProvider);
  final friends = skin?.info.friends ?? const [];
  if (friends.isEmpty) return [..._basic, ..._fromStickers];
  DuelArt art(String key, String face) =>
      (asset: null, file: skin!.file(skin.info.friendFile(key, face)));
  return [
    for (final (i, f) in friends.indexed)
      DuelCharacter(
        'skin_${f.key}',
        f.name,
        // 앞에서부터 하나씩. 무기 수보다 친구가 적어서 겹치지 않는다.
        DuelWeapon.values[i * 5 % DuelWeapon.values.length],
        art(f.key, 'normal'),
        art(f.key, 'cheer'),
      ),
    if (!skin!.info.replace) ..._basic,
    ..._fromStickers,
  ];
});

const _most = 8, _least = 6;

/// 한 판에 나올 선수들. [mine]은 꼭 나오고, 처음부터 있는 선수가 먼저, 스티커 선수가 빈자리를 채운다.
/// 모자라면 같은 캐릭터가 다른 무기를 들고 한 번 더 나온다.
List<DuelCharacter> drawDuelCast(
  List<DuelCharacter> all,
  DuelCharacter mine,
  int stickers, {
  int most = _most,
}) {
  final open = all.where((c) => c.stickers <= stickers && c.id != mine.id).toList()..shuffle();
  final cast = [mine];
  bool fresh(DuelCharacter c) => cast.every((o) => o.weapon != c.weapon);
  // 스킨을 쓸 때는 스킨 친구가 먼저, 아니면 모두 똑같이 섞는다.
  final skin = all.any((c) => c.id.startsWith('skin_'));
  if (skin) open.sort((a, b) => (a.stickers > 0 ? 1 : 0) - (b.stickers > 0 ? 1 : 0));
  for (final c in open) {
    if (cast.length < most && fresh(c)) cast.add(c);
  }
  final spare = DuelWeapon.values.where((w) => cast.every((c) => c.weapon != w)).toList()..shuffle();
  for (var i = 0; cast.length < _least; i++) {
    final c = cast[i];
    cast.add(DuelCharacter('${c.id}+', '${c.name} 2호', spare[i], c.art, c.happy));
  }
  return cast..shuffle();
}
