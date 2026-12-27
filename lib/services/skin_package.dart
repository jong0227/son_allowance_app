import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

/// 스킨 zip을 열 수 없는 까닭. 화면에 그대로 보여 준다.
class SkinError implements Exception {
  SkinError(this.message);
  final String message;
  @override
  String toString() => message;
}

const skinFaces = ['normal', 'cheer', 'encourage', 'sleepy', 'thinking'];
const skinPoses = [
  'normal', 'hello', 'cheer', 'think', 'point', 'save', 'bill', 'study', 'oops', 'sleep', //
];

/// 저축 등급 id → 스킨 tiers 폴더의 그림 이름. 스킨에 없는 등급은 직접 넣은 그림이나 이모지로 나온다.
const tierSkinNames = {
  'sav_01': 'dirt',
  'sav_02': 'wood',
  'sav_03': 'wheat_seeds',
  'sav_04': 'wheat',
  'sav_05': 'glass',
  'sav_06': 'coal',
  'sav_07': 'water',
  'sav_08': 'diorite',
  'sav_09': 'stone',
  'sav_10': 'copper',
  'sav_11': 'iron',
  'sav_12': 'gold',
  'sav_13': 'lapis',
  'sav_14': 'redstone',
  'sav_15': 'emerald',
  'sav_16': 'diamond',
  'sav_17': 'netherite',
  'sav_18': 'obsidian',
  'sav_19': 'nether_portal',
  'sav_20': 'beacon',
  'sav_21': 'ender_ruins',
  'sav_22': 'ender_portal',
  'sav_23': 'ender_dragon',
  'sav_24': 'nether_star',
  'sav_25': 'end_crystal',
  'sav_26': 'herobrine',
  'sav_27': 'mojang',
  'sav_28': 'torch',
  'sav_29': 'sweden',
  'sav_30': 'great_richest',
  'sav_31': 'how_did_we_get_here',
};

typedef SkinFriend = ({String key, String name});

/// skin.json의 내용. zip을 만드는 약속은 docs/SKIN-TOOL.md에 있다.
class SkinInfo {
  const SkinInfo({
    required this.id,
    required this.name,
    required this.version,
    required this.replace,
    required this.friends,
    required this.files,
  });

  final String id;
  final String name;
  final int version;

  /// true면 기본 친구 대신, false면 기본 친구와 함께 나온다.
  final bool replace;
  final List<SkinFriend> friends;

  /// 그림 경로 → sha256
  final Map<String, String> files;

  bool get hasMoney => files.containsKey('money/normal.png');
  int get tierCount => files.keys.where((f) => f.startsWith('tiers/')).length;

  /// 표정이 없으면 normal로 대신한다.
  String friendFile(String key, String face) {
    final path = 'heart/$key/$face.png';
    return files.containsKey(path) ? path : 'heart/$key/normal.png';
  }

  /// 스킨에 용돈 캐릭터가 없으면 null
  String? moneyFile(String pose) {
    if (!hasMoney) return null;
    final path = 'money/$pose.png';
    return files.containsKey(path) ? path : 'money/normal.png';
  }

  String? tierFile(String tierId) {
    final path = 'tiers/${tierSkinNames[tierId]}.png';
    return files.containsKey(path) ? path : null;
  }

  /// 다른 폰으로 보낼 때 쓰는 파일 이름
  String get fileName =>
      '${name.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_')}-스킨-v$version.zip';

  static final _friendKey = RegExp(r'^[a-z0-9_]{1,20}$');

  static bool _allowed(String path) {
    final p = path.split('/');
    if (p.length < 2 || !path.endsWith('.png')) return false;
    final file = p.last.substring(0, p.last.length - 4);
    return switch (p) {
      ['heart', final key, _] => _friendKey.hasMatch(key) && skinFaces.contains(file),
      ['money', _] => skinPoses.contains(file),
      ['tiers', _] => tierSkinNames.containsValue(file),
      _ => false,
    };
  }

  factory SkinInfo.parse(List<int> json) {
    try {
      final j = jsonDecode(utf8.decode(json)) as Map<String, dynamic>;
      final format = j['format'] as int;
      if (format > 1) throw SkinError('더 새로운 스킨이에요. Lifecraft를 먼저 업데이트해 주세요.');
      final friends = [
        for (final f in (j['friends'] as List).cast<Map<String, dynamic>>())
          (key: f['key'] as String, name: f['name'] as String),
      ];
      final files = {
        for (final e in (j['files'] as Map<String, dynamic>).entries)
          e.key: (e.value as Map)['sha256'] as String,
      };
      final info = SkinInfo(
        id: j['id'] as String,
        name: (j['name'] as String).trim(),
        version: j['version'] as int,
        replace: j['heartMode'] != 'add',
        friends: friends,
        files: files,
      );
      final keys = {for (final f in friends) f.key};
      final used = {
        for (final f in files.keys)
          if (f.startsWith('heart/')) f.split('/')[1],
      };
      final ok =
          format == 1 &&
          info.version >= 1 &&
          info.name.isNotEmpty &&
          info.name.length <= 20 &&
          files.isNotEmpty &&
          files.keys.every(_allowed) &&
          friends.length <= 12 &&
          keys.length == friends.length &&
          keys.length == used.length &&
          keys.containsAll(used) &&
          keys.every((k) => files.containsKey('heart/$k/normal.png')) &&
          (info.hasMoney || !files.keys.any((f) => f.startsWith('money/')));
      if (!ok) throw const FormatException();
      return info;
    } on SkinError {
      rethrow;
    } catch (_) {
      throw SkinError('스킨 정보가 맞지 않아요. 스킨 만들기 도구로 다시 만들어 주세요.');
    }
  }
}

/// 검사를 마친 스킨 하나. 아직 폰에 적용하지 않은 상태다.
class SkinPackage {
  const SkinPackage(this.info, this.json, this.images, this.zip);
  final SkinInfo info;
  final Uint8List json;
  final Map<String, Uint8List> images;
  final Uint8List zip;

  static const maxBytes = 30 * 1024 * 1024;

  /// zip을 검사한다. 하나라도 이상하면 [SkinError]를 던지고 아무것도 남기지 않는다.
  factory SkinPackage.read(Uint8List zip) {
    if (zip.length > maxBytes) throw SkinError('파일이 너무 커요. 30MB까지 쓸 수 있어요.');
    final Map<String, ArchiveFile> entries;
    try {
      entries = {
        for (final f in ZipDecoder().decodeBytes(zip))
          if (f.isFile) f.name: f,
      };
    } catch (_) {
      throw SkinError('파일을 열 수 없어요. 다시 받아 주세요.');
    }
    final json = entries['skin.json'];
    if (json == null) throw SkinError('Lifecraft 스킨 파일이 아니에요.');
    if (json.size > 200 * 1024) throw SkinError('스킨 정보가 맞지 않아요.');
    // 압축을 풀면 아주 커지는 파일은 풀기 전에 거른다.
    if (entries.values.fold(0, (sum, f) => sum + f.size) > maxBytes * 2) {
      throw SkinError('파일이 너무 커요. 30MB까지 쓸 수 있어요.');
    }

    try {
      final info = SkinInfo.parse(json.content);
      final images = <String, Uint8List>{};
      // skin.json에 적힌 그림만 꺼낸다. 다른 파일이 섞여 있어도 폰에 풀지 않는다.
      for (final MapEntry(key: path, value: hash) in info.files.entries) {
        final file = entries[path];
        if (file == null) throw SkinError('그림이 빠져 있어요: $path');
        final bytes = Uint8List.fromList(file.content);
        if (sha256.convert(bytes).toString() != hash || !_isSmallPng(bytes)) {
          throw SkinError('그림이 망가졌어요: $path');
        }
        images[path] = bytes;
      }
      return SkinPackage(info, Uint8List.fromList(json.content), images, zip);
    } on SkinError {
      rethrow;
    } catch (_) {
      throw SkinError('파일이 망가졌어요. 다시 받아 주세요.');
    }
  }

  /// PNG이고 한 변이 1024px 이하인지
  static bool _isSmallPng(Uint8List b) {
    const sign = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    if (b.length < 33) return false;
    for (var i = 0; i < sign.length; i++) {
      if (b[i] != sign[i]) return false;
    }
    final d = ByteData.sublistView(b);
    bool ok(int n) => n > 0 && n <= 1024;
    return ok(d.getUint32(16)) && ok(d.getUint32(20));
  }
}
