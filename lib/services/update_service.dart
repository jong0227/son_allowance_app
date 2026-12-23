import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String? apkUrl; // 최신 릴리즈의 APK 다운로드 링크
  final String releaseUrl; // 릴리즈 페이지
  final int? apkBytes;
  final String? apkSha256; // GitHub이 알려 주는 파일 지문

  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.apkUrl,
    required this.releaseUrl,
    this.apkBytes,
    this.apkSha256,
  });
}

/// 업데이트를 못 했을 때. [message]는 화면에 그대로 보여 준다.
class UpdateError implements Exception {
  const UpdateError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// GitHub 최신 릴리즈를 확인해 현재 설치 버전과 비교하고, 새 APK를 받아 설치한다.
class UpdateService {
  const UpdateService({this.newClient = http.Client.new, this.folder = getTemporaryDirectory});

  final http.Client Function() newClient;
  final Future<Directory> Function() folder;

  static const _repo = 'jong0227/son_allowance_app';
  static const releasesPage = 'https://github.com/$_repo/releases/latest';
  static const channel = MethodChannel('lifecraft/update');

  Future<UpdateInfo?> check() async {
    final info = await PackageInfo.fromPlatform();
    final client = newClient();
    final http.Response res;
    try {
      res = await client
          .get(
            Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 15));
    } finally {
      client.close();
    }
    if (res.statusCode != 200) return null;
    return parse(jsonDecode(utf8.decode(res.bodyBytes)), info.version);
  }

  static UpdateInfo? parse(Object? j, String current) {
    if (j is! Map) return null;
    final tag = (j['tag_name'] ?? '').toString().replaceFirst('v', '').trim();
    Map? apk;
    final assets = j['assets'];
    if (assets is List) {
      for (final a in assets) {
        if (a is Map && (a['name'] ?? '').toString().toLowerCase().endsWith('.apk')) {
          apk = a;
          break;
        }
      }
    }
    final digest = (apk?['digest'] ?? '').toString();
    return UpdateInfo(
      currentVersion: current,
      latestVersion: tag.isEmpty ? current : tag,
      hasUpdate: tag.isNotEmpty && _isNewer(tag, current),
      apkUrl: apk?['browser_download_url']?.toString(),
      releaseUrl: (j['html_url'] ?? releasesPage).toString(),
      apkBytes: apk?['size'] is int ? apk!['size'] as int : null,
      apkSha256: digest.startsWith('sha256:') ? digest.substring(7) : null,
    );
  }

  Future<Directory> _dir() async => Directory('${(await folder()).path}/update');

  /// 받아 둔 APK를 지운다.
  Future<void> clean() async {
    final dir = await _dir();
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// 새 APK를 캐시에 받는다. [onProgress]는 0~1, 크기를 모르면 null.
  /// [cancelled]가 true가 되면 멈추고 null을 돌려준다.
  Future<File?> download(
    UpdateInfo update, {
    required void Function(double?) onProgress,
    required bool Function() cancelled,
  }) async {
    await clean(); // 전에 받다 만 것
    final dir = await (await _dir()).create(recursive: true);
    final file = File('${dir.path}/Lifecraft.apk');
    final client = newClient();
    IOSink? out;
    try {
      final res = await client
          .send(http.Request('GET', Uri.parse(update.apkUrl!)))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        throw const UpdateError('새 버전 파일을 받지 못했어요. 잠시 뒤 다시 해 주세요.');
      }
      final total = update.apkBytes ?? res.contentLength;
      final sink = out = file.openWrite();
      var got = 0;
      // 한 조각씩 디스크에 쓴 다음 더 받는다(그냥 밀어 넣으면 80MB가 메모리에 쌓인다).
      await for (final part in res.stream.timeout(const Duration(seconds: 30))) {
        if (cancelled()) return null;
        sink.add(part);
        got += part.length;
        if (got ~/ (1 << 20) != (got - part.length) ~/ (1 << 20)) await sink.flush();
        onProgress(total == null || total == 0 ? null : (got / total).clamp(0, 1).toDouble());
      }
      await sink.close();
      out = null;
      if (cancelled()) return null;
      final want = update.apkSha256;
      if (want != null && '${await sha256.bind(file.openRead()).first}' != want) {
        throw const UpdateError('받은 파일이 온전하지 않아요. 다시 받아 주세요.');
      }
      return file;
    } on UpdateError {
      rethrow;
    } on FileSystemException {
      throw const UpdateError('파일을 저장하지 못했어요. 폰에 빈 공간이 있는지 봐 주세요.');
    } catch (_) {
      throw const UpdateError('받다가 끊겼어요. 인터넷을 확인하고 다시 해 주세요.');
    } finally {
      client.close();
      try {
        await out?.close();
      } catch (_) {}
    }
  }

  Future<bool> canInstall() async => await channel.invokeMethod<bool>('canInstall') ?? false;

  /// 안드로이드의 '이 앱에서 설치 허용' 화면
  Future<void> openInstallSettings() => channel.invokeMethod('openSettings');

  /// 안드로이드에 설치를 맡긴다. 성공하면 앱이 꺼지고, 실패하면 채널의 'failed'로 알려 온다.
  Future<void> install(File apk) async {
    try {
      await channel.invokeMethod('install', apk.path);
    } on PlatformException {
      throw const UpdateError('설치를 시작하지 못했어요. 릴리즈 페이지에서 받아 주세요.');
    }
  }

  /// latest가 current보다 높은 버전이면 true. (숫자.숫자.숫자 비교)
  static bool _isNewer(String latest, String current) {
    List<int> parts(String v) => v
        .split('+')
        .first
        .split('.')
        .map((p) => int.tryParse(p.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final a = parts(latest);
    final b = parts(current);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }
}
