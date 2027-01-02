import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/services/update_service.dart';
import 'package:son_allowance_app/widgets/update_dialog.dart';

const _new = UpdateInfo(
  currentVersion: '1.35.1',
  latestVersion: '1.36.0',
  hasUpdate: true,
  apkUrl: 'https://example.com/a.apk',
  releaseUrl: 'https://example.com',
  apkBytes: 82170467,
);

/// 인터넷과 파일 없이 화면 흐름만 본다.
class _Fake extends UpdateService {
  _Fake({this.info = _new, this.error});
  final UpdateInfo? info;
  String? error;
  int checks = 0;
  @override
  Future<UpdateInfo?> check() async {
    checks++;
    return info;
  }

  @override
  Future<void> clean() async {}
  @override
  Future<File?> download(
    UpdateInfo update, {
    required void Function(int, int?) onProgress,
    required bool Function() cancelled,
    void Function(String)? onRetry,
  }) async {
    onProgress(41 << 20, 82 << 20);
    onRetry?.call('파일이 오지 않아요.');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (cancelled()) return null;
    if (error case final e?) throw UpdateError(e);
    return File('new.apk');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('릴리스 정보: 새 버전, 파일 크기와 지문을 읽는다', () {
    Map<String, dynamic> release(String tag) => {
      'tag_name': tag,
      'html_url': 'https://example.com/r',
      'assets': [
        {'name': '노트.txt', 'browser_download_url': 'x'},
        {'name': 'A.apk', 'browser_download_url': 'u', 'size': 7, 'digest': 'sha256:ab'},
      ],
    };
    final u = UpdateService.parse(release('v1.36.0'), '1.35.1')!;
    expect((u.hasUpdate, u.apkUrl, u.apkBytes, u.apkSha256), (true, 'u', 7, 'ab'));
    expect(UpdateService.parse(release('v1.35.1'), '1.35.1')!.hasUpdate, isFalse);
    expect(UpdateService.parse(release('v1.9.0'), '1.35.1')!.hasUpdate, isFalse);
    expect(UpdateService.parse({'tag_name': 'v2.0.0'}, '1.35.1')!.apkUrl, null);
  });

  group('확인', () {
    const repo = 'jong0227/son_allowance_app';
    final sum = 'a' * 64;
    late List<String> asked;
    late DateTime clock;
    setUp(() {
      asked = [];
      clock = DateTime(2027, 1, 2, 20);
      PackageInfo.setMockInitialValues(
        appName: '',
        packageName: '',
        version: '2.11.0',
        buildNumber: '1',
        buildSignature: '',
      );
    });

    /// [api]·[page]는 그곳이 돌려줄 상태 코드. 0이면 인터넷이 없다.
    UpdateService service(int Function() api, [int Function()? page]) => UpdateService(
      now: () => clock,
      newClient: () => MockClient((r) async {
        final isApi = r.url.host == 'api.github.com';
        asked.add(isApi ? 'api' : r.url.pathSegments.last);
        final code = isApi ? api() : (page ?? () => 200)();
        if (code == 0) throw const SocketException('');
        if (code != 200) return http.Response('', code, headers: {'retry-after': '1800'});
        if (isApi) return http.Response(jsonEncode({'tag_name': 'v2.12.0', 'assets': []}), 200);
        if (r.url.path.endsWith('/latest')) {
          expect(r.followRedirects, isFalse);
          return http.Response(
            '',
            302,
            headers: {'location': 'https://github.com/$repo/releases/tag/v2.12.0'},
          );
        }
        return http.Response(
          '<a href="/$repo/releases/download/v2.12.0/Lifecraft-v2.12.0.apk">sha256:$sum sha256:$sum',
          200,
        );
      }),
    );

    Future<String> why(UpdateService s) async {
      try {
        await s.check();
      } on UpdateError catch (e) {
        return e.message;
      }
      return '';
    }

    test('연타해도 한 번만 묻고, 3분 뒤에는 다시 묻는다', () async {
      final s = service(() => 200);
      await Future.wait([for (var i = 0; i < 20; i++) s.check()]);
      for (var i = 0; i < 20; i++) {
        expect((await s.check())!.hasUpdate, isTrue);
      }
      expect(asked, ['api']);
      clock = clock.add(const Duration(minutes: 4));
      await s.check();
      expect(asked, ['api', 'api']);
    });

    test('API가 막히면 릴리스 페이지에서 읽고, 풀릴 때까지 API를 부르지 않는다', () async {
      var code = 403;
      final s = service(() => code);
      final u = (await s.check())!;
      expect((u.latestVersion, u.hasUpdate, u.apkSha256), ('2.12.0', true, sum));
      expect(u.apkUrl, 'https://github.com/$repo/releases/download/v2.12.0/Lifecraft-v2.12.0.apk');
      expect(asked, ['api', 'latest', 'v2.12.0']);
      asked.clear();
      clock = clock.add(const Duration(minutes: 10));
      await s.check();
      expect(asked, ['latest', 'v2.12.0']);
      asked.clear();
      code = 200;
      clock = clock.add(const Duration(minutes: 25));
      await s.check();
      expect(asked, ['api']);
    });

    test('둘 다 막히면 언제 다시 할지 알리고 더 묻지 않는다', () async {
      final s = service(() => 429, () => 429);
      expect(await why(s), contains('20시 31분'));
      expect(await why(s), contains('20시 31분'));
      expect(asked, ['api', 'latest']);
    });

    test('인터넷이 없으면 그렇게 알리고, 이어지면 바로 된다', () async {
      var code = 0;
      final s = service(() => code, () => code);
      expect(await why(s), contains('인터넷 연결'));
      code = 200;
      expect((await s.check())!.hasUpdate, isTrue);
    });
  });

  group('받기', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('update_test'));
    tearDown(() => tmp.deleteSync(recursive: true));
    final bytes = List.generate(3 << 20, (i) => i % 251);

    Future<File?> get(
      http.Client client, {
      String? sha,
      bool stop = false,
      List<int>? seen,
      List<String>? retries,
    }) => UpdateService(newClient: () => client, folder: () async => tmp, wait: Duration.zero)
        .download(
          UpdateInfo(
            currentVersion: '1',
            latestVersion: '2',
            hasUpdate: true,
            apkUrl: 'https://example.com/a.apk',
            releaseUrl: '',
            apkBytes: bytes.length,
            apkSha256: sha,
          ),
          onProgress: (got, _) => seen?.add(got),
          onRetry: (why) => retries?.add(why),
          cancelled: () => stop,
        );
    http.Client ok() => MockClient.streaming(
      (_, _) async => http.StreamedResponse(
        Stream.fromIterable([bytes.sublist(0, 1 << 20), bytes.sublist(1 << 20)]),
        200,
      ),
    );

    test('지문이 맞으면 그대로 저장한다', () async {
      final seen = <int>[];
      final f = await get(ok(), sha: '${sha256.convert(bytes)}', seen: seen);
      expect(await f!.readAsBytes(), bytes);
      expect(seen.last, bytes.length);
    });

    test('끊기면 받은 데서부터 이어받는다. 창을 닫았다 다시 해도 이어받는다', () async {
      final asked = <String?>[];
      http.Client cutting({required int times}) => MockClient.streaming((req, _) async {
        final range = req.headers['Range'];
        asked.add(range);
        final from = range == null ? 0 : int.parse(range.substring(6, range.length - 1));
        final cut = asked.length <= times;
        final end = cut ? from + (1 << 20) : bytes.length;
        Stream<List<int>> body() async* {
          yield bytes.sublist(from, end);
          if (cut) throw const SocketException('끊김');
        }

        return http.StreamedResponse(
          body(),
          range == null ? 200 : 206,
          headers: {if (range != null) 'content-range': 'bytes $from-${bytes.length - 1}/x'},
        );
      });
      final sha = '${sha256.convert(bytes)}';
      final retries = <String>[];
      final f = await get(cutting(times: 2), sha: sha, retries: retries);
      expect(await f!.readAsBytes(), bytes);
      expect(asked, [null, 'bytes=${1 << 20}-', 'bytes=${2 << 20}-']);
      expect(retries.length, 2);

      // 다 받은 파일이 있으면 다시 받지 않는다.
      asked.clear();
      expect(await (await get(cutting(times: 0), sha: sha))!.readAsBytes(), bytes);
      expect(asked, isEmpty);

      // 받다 만 파일이 있으면 거기서 시작하고, 다른 버전 파일은 치운다.
      f.writeAsBytesSync(bytes.sublist(0, 1000));
      final old = File('${f.parent.path}/Lifecraft-1.apk')..writeAsBytesSync([1]);
      expect(await (await get(cutting(times: 0), sha: sha))!.readAsBytes(), bytes);
      expect(asked, ['bytes=1000-']);
      expect(old.existsSync(), isFalse);
    });

    test('이어받기를 모르는 곳이면 처음부터 받아 파일이 섞이지 않는다', () async {
      final dir = Directory('${tmp.path}/update')..createSync();
      File('${dir.path}/Lifecraft-2.apk').writeAsBytesSync([9, 9, 9]);
      final f = await get(ok(), sha: '${sha256.convert(bytes)}');
      expect(await f!.readAsBytes(), bytes);
    });

    test('하나도 못 받으면 세 번 해 보고 그만둔다. 다 오기 전에 끝나도 끊긴 것이다', () async {
      var asks = 0;
      final dead = MockClient((_) async {
        asks++;
        throw const SocketException('x');
      });
      await expectLater(get(dead), throwsA(isA<UpdateError>()));
      expect(asks, 3);
      final empty = MockClient((_) async => http.Response('', 200));
      await expectLater(get(empty), throwsA(isA<UpdateError>()));
    });

    test('지문이 다르거나, 끊기거나, 없는 파일이면 까닭을 알린다', () async {
      Matcher why(String s) =>
          throwsA(isA<UpdateError>().having((e) => e.message, 'message', contains(s)));
      await expectLater(get(ok(), sha: '00'), why('온전하지'));
      await expectLater(get(MockClient((_) async => http.Response('', 404))), why('받지 못했'));
      await expectLater(get(MockClient((_) async => throw const SocketException('x'))), why('인터넷'));
    });

    test('그만 받으면 null', () async => expect(await get(ok(), stop: true), null));
  });

  group('화면', () {
    late List<MethodCall> calls;
    late bool allowed;
    late SharedPreferences prefs;
    setUp(() async {
      calls = [];
      allowed = true;
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        UpdateService.channel,
        (c) async {
          calls.add(c);
          return c.method == 'canInstall' ? allowed : null;
        },
      );
    });

    Future<void> open(WidgetTester t, _Fake service) async {
      await t.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            updateServiceProvider.overrideWithValue(service),
            autoUpdateCheckProvider.overrideWithValue(true),
          ],
          child: const MaterialApp(
            home: UpdateGate(child: Scaffold(body: Text('집'))),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('앱을 열면 알리고, 누르면 받아서 설치를 맡긴다. 같은 날에는 다시 묻지 않는다', (t) async {
      final s = _Fake();
      await open(t, s);
      expect(find.text('새 버전이 있어요!'), findsOneWidget);
      expect(find.textContaining('(78MB)'), findsOneWidget);
      await t.tap(find.text('업데이트'));
      await t.pump();
      await t.pump();
      expect(find.text('41.0MB / 82.0MB'), findsOneWidget);
      expect(find.textContaining('이어서 다시 받고 있어요'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 200));
      expect(find.text('설치하고 있어요'), findsOneWidget);
      expect((calls.last.method, calls.last.arguments), ('install', 'new.apk'));

      // 안드로이드가 실패를 알려 오면 다시 할 수 있다.
      await t.binding.defaultBinaryMessenger.handlePlatformMessage(
        UpdateService.channel.name,
        const StandardMethodCodec().encodeMethodCall(const MethodCall('failed', 3)),
        (_) {},
      );
      await t.pump();
      expect(find.textContaining('설치를 취소했어요'), findsOneWidget);
      await t.tap(find.text('나중에'));
      await t.pumpAndSettle();

      await open(t, s);
      expect(find.text('새 버전이 있어요!'), findsNothing);
      expect(s.checks, 1);
    });

    testWidgets('설치 허용이 꺼져 있으면 켜고 돌아왔을 때 이어서 받는다', (t) async {
      allowed = false;
      await open(t, _Fake());
      await t.tap(find.text('업데이트'));
      await t.pumpAndSettle();
      await t.tap(find.text('허용하러 가기'));
      await t.pump();
      expect(calls.last.method, 'openSettings');
      allowed = true;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(find.text('설치하고 있어요'), findsOneWidget);
    });

    testWidgets('받다가 실패하면 까닭을 알리고, 다시 하면 된다', (t) async {
      final s = _Fake(error: '받다가 끊겼어요.');
      await open(t, s);
      await t.tap(find.text('업데이트'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('받다가 끊겼어요.'), findsOneWidget);
      s.error = null;
      await t.tap(find.text('다시 하기'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(calls.last.method, 'install');
    });

    testWidgets('인터넷이 없거나 최신이면 조용하고, 못 확인한 날은 다시 확인한다', (t) async {
      await open(t, _Fake(info: null));
      expect(find.byType(AlertDialog), findsNothing);
      expect(prefs.getString('updateCheckedOn'), null);
      await open(
        t,
        _Fake(info: UpdateService.parse(jsonDecode('{"tag_name":"v1.0.0"}'), '1.35.1')),
      );
      expect(find.byType(AlertDialog), findsNothing);
      expect(prefs.getString('updateCheckedOn'), isNotNull);
    });
  });
}
