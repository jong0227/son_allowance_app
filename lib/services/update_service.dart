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
  UpdateService({
    this.newClient = http.Client.new,
    this.folder = getTemporaryDirectory,
    this.wait = const Duration(seconds: 2),
    this.now = DateTime.now,
  });

  final http.Client Function() newClient;
  final Future<Directory> Function() folder;

  /// 끊긴 뒤 다시 이어받기까지 쉬는 시간
  final Duration wait;
  final DateTime Function() now;

  /// 확인한 결과를 기억하는 시간
  static const _keep = Duration(minutes: 3);

  /// 하나도 못 받고 이만큼 거듭 실패하면 그만둔다.
  static const _tries = 3;

  static const _repo = 'jong0227/son_allowance_app';
  static const releasesPage = 'https://github.com/$_repo/releases/latest';
  static const channel = MethodChannel('lifecraft/update');

  UpdateInfo? _last;
  DateTime? _lastAt;
  Future<UpdateInfo?>? _asking;

  /// GitHub가 너무 많이 물었다고 한 곳과, 다시 물어도 되는 때
  final _rest = <String, DateTime>{};

  /// 최신 릴리스를 본다. 연달아 눌러도 [_keep] 동안은 한 번만 묻는다.
  ///
  /// GitHub API는 인터넷 주소 하나에 1시간 60번까지라 온 가족이 나눠 쓴다.
  /// 막히거나 안 되면 릴리스 페이지에서 읽고, 둘 다 안 되면 까닭을 [UpdateError]로 알린다.
  Future<UpdateInfo?> check() {
    final at = _lastAt;
    if (at != null && now().difference(at).abs() < _keep) return Future.value(_last);
    return _asking ??= _ask().whenComplete(() => _asking = null);
  }

  Future<UpdateInfo?> _ask() async {
    final current = (await PackageInfo.fromPlatform()).version;
    Object? why;
    for (final (place, ask) in [('api', _fromApi), ('page', _fromPage)]) {
      if (_rest[place]?.isAfter(now()) ?? false) continue;
      final client = newClient();
      try {
        final info = await ask(client, current);
        if (info == null) continue;
        _last = info;
        _lastAt = now();
        return info;
      } on _Busy catch (e) {
        _rest[place] = now().add(e.wait);
      } catch (e) {
        why = e;
      } finally {
        client.close();
      }
    }
    final rest = _rest.values.where((t) => t.isAfter(now())).toList()..sort();
    if (rest.length == 2) {
      final t = rest.first.add(const Duration(minutes: 1)); // 분 아래는 올려서 말한다
      throw UpdateError('너무 많이 확인해서 잠깐 쉬는 중이에요. ${t.hour}시 ${t.minute}분에 다시 해 주세요.');
    }
    throw UpdateError(
      why is SocketException || why is TimeoutException || why is http.ClientException
          ? '새 버전을 확인하지 못했어요. 인터넷 연결을 확인해 주세요.'
          : '새 버전을 확인하지 못했어요. 잠시 뒤 다시 해 주세요.',
    );
  }

  static void _checkBusy(http.BaseResponse res) {
    if (res.statusCode != 403 && res.statusCode != 429) return;
    final after = int.tryParse(res.headers['retry-after'] ?? '');
    final reset = int.tryParse(res.headers['x-ratelimit-reset'] ?? '');
    final seconds =
        after ??
        (reset != null && res.headers['x-ratelimit-remaining'] == '0'
            ? reset - DateTime.now().millisecondsSinceEpoch ~/ 1000
            : 600);
    // 폰 시계가 틀려도 너무 짧거나 길게 쉬지 않는다.
    throw _Busy(Duration(seconds: seconds.clamp(60, 3600)));
  }

  Future<UpdateInfo?> _fromApi(http.Client client, String current) async {
    final res = await client
        .get(
          Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
          headers: const {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 15));
    _checkBusy(res);
    if (res.statusCode != 200) return null;
    return parse(jsonDecode(utf8.decode(res.bodyBytes)), current);
  }

  /// 릴리스 페이지가 최신 버전 주소로 넘겨 주는 것을 읽는다. 시험판은 여기에도 안 나온다.
  Future<UpdateInfo?> _fromPage(http.Client client, String current) async {
    final ask = http.Request('GET', Uri.parse(releasesPage))..followRedirects = false;
    final res = await client.send(ask).timeout(const Duration(seconds: 15));
    await res.stream.listen(null).cancel();
    _checkBusy(res);
    final to = res.headers['location'] ?? '';
    final tag = RegExp(r'/releases/tag/(v[0-9.]+)$').firstMatch(to)?.group(1);
    if (tag == null) return null;
    final files = await client
        .get(Uri.parse('https://github.com/$_repo/releases/expanded_assets/$tag'))
        .timeout(const Duration(seconds: 15));
    _checkBusy(files);
    return files.statusCode == 200 ? parsePage(files.body, tag, current) : null;
  }

  /// 릴리스 페이지의 파일 목록에서 APK 주소와 지문을 읽는다.
  static UpdateInfo? parsePage(String html, String tag, String current) {
    final apk = RegExp(
      '/$_repo/releases/download/${RegExp.escape(tag)}/[\\w.-]+\\.apk',
    ).firstMatch(html);
    if (apk == null) return null;
    final sums = RegExp(r'sha256:[0-9a-f]{64}').allMatches(html).map((m) => m[0]).toSet();
    return parse({
      'tag_name': tag,
      'html_url': 'https://github.com/$_repo/releases/tag/$tag',
      'assets': [
        {
          'name': 'a.apk',
          'browser_download_url': 'https://github.com${apk[0]}',
          // 파일이 여럿이면 어느 것의 지문인지 몰라 쓰지 않는다.
          if (sums.length == 1) 'digest': sums.single,
        },
      ],
    }, current);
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

  /// 새 APK를 캐시에 받는다. [onProgress]는 받은 바이트와 전체(모르면 null).
  /// 끊기면 받은 데서부터 이어받고 [onRetry]로 까닭을 알린다. 창을 닫았다 다시 해도 이어받는다.
  /// [cancelled]가 true가 되면 멈추고 null을 돌려준다.
  Future<File?> download(
    UpdateInfo update, {
    required void Function(int got, int? total) onProgress,
    required bool Function() cancelled,
    void Function(String why)? onRetry,
  }) async {
    try {
      final dir = await (await _dir()).create(recursive: true);
      final file = File('${dir.path}/Lifecraft-${update.latestVersion}.apk');
      // 다른 버전을 받다 만 것은 치운다.
      await for (final old in dir.list()) {
        if (old is File && old.uri.pathSegments.last != file.uri.pathSegments.last) {
          await old.delete();
        }
      }
      var failed = 0;
      while (true) {
        final before = await file.exists() ? await file.length() : 0;
        try {
          if (!await _receive(update, file, onProgress, cancelled)) return null;
          break;
        } on UpdateError {
          rethrow;
        } on FileSystemException {
          rethrow;
        } catch (e) {
          if (cancelled()) return null;
          final after = await file.exists() ? await file.length() : 0;
          failed = after > before ? 0 : failed + 1;
          final why = _why(e);
          if (failed >= _tries) {
            throw UpdateError('$why\n받은 만큼은 남겨 뒀으니 다시 하면 이어서 받아요.');
          }
          onRetry?.call(why);
          await Future<void>.delayed(wait);
          if (cancelled()) return null;
        }
      }
      final want = update.apkSha256;
      if (want != null && '${await sha256.bind(file.openRead()).first}' != want) {
        await file.delete(); // 남겨 두면 다음에도 잘못된 파일에 이어 붙인다
        throw const UpdateError('받은 파일이 온전하지 않아요. 다시 받아 주세요.');
      }
      return cancelled() ? null : file;
    } on FileSystemException {
      throw const UpdateError('파일을 저장하지 못했어요. 폰에 빈 공간이 있는지 봐 주세요.');
    }
  }

  /// 받은 데서부터 끝까지 한 번 받아 본다. 다 받으면 true, 그만두면 false, 끊기면 예외.
  Future<bool> _receive(
    UpdateInfo update,
    File file,
    void Function(int, int?) onProgress,
    bool Function() cancelled,
  ) async {
    var got = await file.exists() ? await file.length() : 0;
    var total = update.apkBytes;
    if (total != null && got > total) {
      await file.delete();
      got = 0;
    }
    onProgress(got, total);
    if (total != null && got == total) return true;
    final client = newClient();
    IOSink? out;
    try {
      final ask = http.Request('GET', Uri.parse(update.apkUrl!));
      if (got > 0) ask.headers['Range'] = 'bytes=$got-';
      final res = await client.send(ask).timeout(const Duration(seconds: 20));
      final resumed =
          res.statusCode == 206 && (res.headers['content-range'] ?? '').startsWith('bytes $got-');
      if (res.statusCode == 416 || (res.statusCode == 206 && !resumed)) {
        if (got > 0) await file.delete(); // 이어받을 수 없으면 처음부터
        throw _Broken(res.statusCode);
      }
      if (res.statusCode >= 500) throw _Broken(res.statusCode);
      if (!resumed && res.statusCode != 200) {
        throw UpdateError('새 버전 파일을 받지 못했어요(${res.statusCode}). 잠시 뒤 다시 해 주세요.');
      }
      if (!resumed) got = 0;
      total ??= res.contentLength == null ? null : got + res.contentLength!;
      final sink = out = file.openWrite(mode: resumed ? FileMode.append : FileMode.write);
      // 한 조각씩 디스크에 쓴 다음 더 받는다(그냥 밀어 넣으면 모두 메모리에 쌓인다).
      await for (final part in res.stream.timeout(const Duration(seconds: 20))) {
        if (cancelled()) return false;
        sink.add(part);
        got += part.length;
        if (got ~/ (1 << 20) != (got - part.length) ~/ (1 << 20)) await sink.flush();
        onProgress(got, total);
      }
      await sink.close();
      out = null;
      if (total != null && got < total) throw const _Broken(0); // 다 오기 전에 끝났다
      return !cancelled();
    } finally {
      client.close();
      try {
        await out?.close();
      } catch (_) {}
    }
  }

  /// 아이 폰에는 브라우저가 없어 다른 방법으로 살펴볼 수 없다. 까닭을 말로 남긴다.
  static String _why(Object e) => switch (e) {
    TimeoutException() => '인터넷은 되는데 파일이 오지 않아요. 다른 와이파이나 핫스팟으로 해 보세요.',
    HandshakeException() => '파일을 주는 곳에 안전하게 이어지지 못했어요. 폰의 날짜와 와이파이를 확인해 주세요.',
    SocketException() => '파일을 주는 곳에 닿지 못했어요. 인터넷이나 와이파이를 확인해 주세요.',
    _Broken(:final code) when code > 0 => '파일을 주는 곳이 바빠요($code). 잠시 뒤 다시 해 주세요.',
    _ => '받다가 끊겼어요. 인터넷을 확인해 주세요.',
  };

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

/// 너무 많이 물어서 [wait] 동안 쉬어야 한다.
class _Busy implements Exception {
  const _Busy(this.wait);
  final Duration wait;
}

/// 다시 해 볼 만한 실패. [code]가 0이면 다 받기 전에 끝난 것.
class _Broken implements Exception {
  const _Broken(this.code);
  final int code;
}
