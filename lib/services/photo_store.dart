import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// 사진을 가족 폰끼리 주고받는 곳. 진짜는 FamilySyncService, 테스트는 가짜를 쓴다.
abstract interface class PhotoCloud {
  Future<void> sendPhoto(String key, Uint8List jpg);
  Future<Uint8List?> getPhoto(String key);
  Future<void> dropPhoto(String key);
}

/// 이야기·댓글·바라는 점에 붙인 사진.
///
/// 그림은 기록(DB)에 넣지 않는다. 이 폰의 photos 폴더와, 사진 한 장에 문서 하나씩인 Firestore에 둔다.
/// 다른 폰은 그 사진을 볼 때 한 번만 받는다. 기록에는 사진 이름만 남는다([HeartService.savePhotos]).
class PhotoStore {
  PhotoStore({required this.folder, required this.cloud, this.readOnly = false});
  final Future<Directory> Function() folder;

  /// 가족 코드가 없으면 null을 준다.
  final PhotoCloud? Function() cloud;

  /// 부모 체험: 있는 사진을 보기만 한다.
  final bool readOnly;

  bool _sending = false, _again = false;

  Future<File> _file(String key, [String ext = 'jpg']) async =>
      File(p.join((await folder()).path, '$key.$ext'));

  /// 이 폰에 적고 보낸다. 끊겨 있으면 다음에 이어졌을 때([sendWaiting]) 보낸다.
  Future<void> put(String key, Uint8List jpg) async {
    if (readOnly) return;
    await (await folder()).create(recursive: true);
    await (await _file(key)).writeAsBytes(jpg, flush: true);
    await (await _file(key, 'todo')).writeAsString('');
    sendWaiting().ignore();
  }

  Future<Uint8List?> get(String key) async {
    final file = await _file(key);
    if (await file.exists()) return file.readAsBytes();
    final jpg = await cloud()?.getPhoto(key);
    if (jpg != null && !readOnly) {
      await (await folder()).create(recursive: true);
      await file.writeAsBytes(jpg, flush: true);
    }
    return jpg;
  }

  /// 글을 지우거나 사진을 뺐을 때. 다른 폰에서도 받을 수 없게 지운다.
  Future<void> drop(String key) async {
    if (readOnly) return;
    for (final ext in ['jpg', 'todo']) {
      final f = await _file(key, ext);
      if (await f.exists()) await f.delete();
    }
    await (await folder()).create(recursive: true);
    await (await _file(key, 'gone')).writeAsString('');
    sendWaiting().ignore();
  }

  /// 아직 못 보낸 사진과 지우기를 마저 보낸다.
  Future<void> sendWaiting() async {
    if (readOnly) return;
    if (_sending) {
      _again = true;
      return;
    }
    _sending = true;
    try {
      do {
        _again = false;
        final to = cloud();
        final dir = await folder();
        if (to == null || !await dir.exists()) return;
        for (final f in await dir.list().where((f) => f is File).toList()) {
          final key = p.basenameWithoutExtension(f.path);
          switch (p.extension(f.path)) {
            case '.todo':
              final jpg = await _file(key);
              if (await jpg.exists()) await to.sendPhoto(key, await jpg.readAsBytes());
            case '.gone':
              await to.dropPhoto(key);
            default:
              continue;
          }
          if (await f.exists()) await f.delete();
        }
      } while (_again);
    } finally {
      _sending = false;
    }
  }
}

/// 사진 한 장의 크기 한도
const photoMaxBytes = 150 * 1024;

/// 긴 쪽을 1080으로 줄인 JPG로 바꾼다. 찍은 곳 같은 사진 속 정보는 남지 않는다.
Future<Uint8List> shrinkPhoto(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (w, h) {
      final long = w > h ? w : h;
      return long <= 1080
          ? ui.TargetImageSize(width: w, height: h)
          : ui.TargetImageSize(
              width: (w * 1080 / long).round().clamp(1, 1080),
              height: (h * 1080 / long).round().clamp(1, 1080),
            );
    },
  );
  final image = (await codec.getNextFrame()).image;
  final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final job = (raw!.buffer.asUint8List(), image.width, image.height);
  image.dispose();
  codec.dispose();
  return compute(encodePhoto, job);
}

/// 비치는 곳은 흰 종이로 채우고, 한도에 들 때까지 품질과 크기를 낮춘다.
@visibleForTesting
Uint8List encodePhoto((Uint8List rgba, int w, int h) job) {
  final (rgba, w, h) = job;
  for (var i = 0; i < rgba.length; i += 4) {
    // rawRgba는 투명도가 이미 곱해져 있어 흰색만 더하면 된다.
    final white = 255 - rgba[i + 3];
    for (var c = 0; c < 3; c++) {
      rgba[i + c] = (rgba[i + c] + white).clamp(0, 255);
    }
    rgba[i + 3] = 255;
  }
  var picture = img.Image.fromBytes(width: w, height: h, bytes: rgba.buffer, numChannels: 4);
  while (true) {
    for (final quality in [75, 60, 45]) {
      final jpg = img.encodeJpg(picture, quality: quality);
      if (jpg.length <= photoMaxBytes) return jpg;
    }
    picture = img.copyResize(picture, width: (picture.width * 0.7).round());
  }
}
