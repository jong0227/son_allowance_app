import 'dart:io';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../services/skin_package.dart';
import 'settings_provider.dart';

/// 이 폰에 넣어 둔 스킨
class ActiveSkin {
  const ActiveSkin(this.info, this.dir);
  final SkinInfo info;
  final String dir;

  File file(String path) => File(p.join(dir, path));

  /// 다른 폰으로 보낼 원래 zip
  File get zip => file(info.fileName);
}

/// 스킨이 놓이는 곳. 테스트에서 바꿔 끼운다.
final skinRootProvider = Provider<Future<Directory> Function()>(
  (_) =>
      () async => Directory(p.join((await getApplicationSupportDirectory()).path, 'skins')),
);

/// 스킨은 **이 폰에만** 둔다. 가족 동기화·내보내기에 넣지 않고 안드로이드 자동 백업에서도 뺐다(res/xml).
/// 폴더를 새로 다 쓴 뒤에 이름을 바꿔 적으므로, 중간에 꺼져도 쓰던 스킨이 남는다.
/// 적용했던 스킨은 폴더째 남겨 두어 나중에 다시 고를 수 있다. 이름이 같으면 새 것으로 바꾼다.
class SkinNotifier extends AsyncNotifier<ActiveSkin?> {
  static const _key = 'skinDir';

  @override
  Future<ActiveSkin?> build() async {
    final name = ref.watch(sharedPreferencesProvider).getString(_key);
    if (name == null) return null;
    try {
      final dir = p.join((await ref.read(skinRootProvider)()).path, p.basename(name));
      return ActiveSkin(SkinInfo.parse(await File(p.join(dir, 'skin.json')).readAsBytes()), dir);
    } catch (_) {
      return null; // 파일이 없어졌으면 기본 그림
    }
  }

  Future<void> apply(SkinPackage skin) async {
    final root = await ref.read(skinRootProvider)();
    final name = 's${DateTime.now().microsecondsSinceEpoch}';
    final active = ActiveSkin(skin.info, p.join(root.path, name));
    try {
      for (final MapEntry(key: path, value: bytes) in skin.images.entries) {
        final f = active.file(path);
        await f.parent.create(recursive: true);
        await f.writeAsBytes(bytes);
      }
      await active.zip.writeAsBytes(skin.zip);
      await active.file('skin.json').writeAsBytes(skin.json, flush: true);
    } on FileSystemException {
      try {
        await Directory(active.dir).delete(recursive: true);
      } catch (_) {}
      throw SkinError('저장하지 못했어요. 폰에 빈 자리가 있는지 확인해 주세요.');
    }
    await use(active);
    await _tidy(root, active);
    ref.invalidate(savedSkinsProvider);
  }

  /// 남겨 둔 스킨으로 바꾼다.
  Future<void> use(ActiveSkin skin) async {
    await ref.read(sharedPreferencesProvider).setString(_key, p.basename(skin.dir));
    state = AsyncData(skin);
  }

  /// 기본 그림으로 돌아간다. 스킨은 남겨 둔다.
  Future<void> clear() async {
    await ref.read(sharedPreferencesProvider).remove(_key);
    state = const AsyncData(null);
  }

  /// 스킨을 이 폰에서 지운다. 쓰고 있던 것이면 기본 그림이 된다.
  Future<void> remove(ActiveSkin skin) async {
    if (state.valueOrNull?.dir == skin.dir) await clear();
    await _delete(Directory(skin.dir));
    ref.invalidate(savedSkinsProvider);
  }

  /// 이름이 같은 옛 스킨과, 쓰다 만 폴더(skin.json은 맨 끝에 쓴다)를 치운다.
  Future<void> _tidy(Directory root, ActiveSkin now) async {
    for (final s in await _saved(root)) {
      if (s.dir != now.dir && s.info.name == now.info.name) await _delete(Directory(s.dir));
    }
    await for (final d in root.list()) {
      if (d is Directory && !await File(p.join(d.path, 'skin.json')).exists()) await _delete(d);
    }
  }

  /// 못 지워도 앱은 그대로 쓸 수 있다.
  Future<void> _delete(Directory dir) async {
    try {
      await dir.delete(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('skin delete: $e');
    }
  }
}

Future<List<ActiveSkin>> _saved(Directory root) async {
  if (!await root.exists()) return const [];
  final skins = <ActiveSkin>[];
  await for (final d in root.list()) {
    try {
      final json = await File(p.join(d.path, 'skin.json')).readAsBytes();
      skins.add(ActiveSkin(SkinInfo.parse(json), d.path));
    } catch (_) {
      // 읽을 수 없는 폴더는 목록에 넣지 않는다.
    }
  }
  return skins..sort((a, b) => a.info.name.compareTo(b.info.name));
}

/// 이 폰에 남아 있는 스킨 모두(이름순)
final savedSkinsProvider = FutureProvider<List<ActiveSkin>>(
  (ref) async => _saved(await ref.watch(skinRootProvider)()),
);

final skinProvider = AsyncNotifierProvider<SkinNotifier, ActiveSkin?>(SkinNotifier.new);

/// 화면에서 쓰는 지금 스킨. 읽는 중이거나 없으면 null.
final activeSkinProvider = Provider<ActiveSkin?>((ref) => ref.watch(skinProvider).valueOrNull);

/// 다른 앱에서 'Lifecraft로 열기'를 하면 안드로이드 쪽(SkinOpenActivity)이 여기에 복사해 둔다.
final skinInboxProvider = Provider<Future<File> Function()>(
  (_) =>
      () async => File(p.join((await getTemporaryDirectory()).path, 'skin_inbox', 'incoming.zip')),
);

/// zip 검사는 그림을 풀고 해시를 재느라 무거워서 다른 일꾼에게 맡긴다.
Future<SkinPackage> readSkin(File file) async {
  if (!await file.exists() || await file.length() == 0) {
    throw SkinError('파일을 읽지 못했어요. 폰에 저장한 뒤 다시 열어 주세요.');
  }
  if (await file.length() > SkinPackage.maxBytes) {
    throw SkinError('파일이 너무 커요. 30MB까지 쓸 수 있어요.');
  }
  final path = file.path;
  return Isolate.run(() => SkinPackage.read(File(path).readAsBytesSync()));
}
