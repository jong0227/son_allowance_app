import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/providers/skin_provider.dart';
import 'package:son_allowance_app/screens/skin_screen.dart';
import 'package:son_allowance_app/services/skin_package.dart';
import 'package:son_allowance_app/widgets/life_art.dart';
import 'package:son_allowance_app/widgets/money_mascot.dart';

/// 한 가지 색으로 채운 PNG
Uint8List _png([int size = 32, int color = 0x40C080]) {
  Uint8List chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    final len = ByteData(4)..setUint32(0, data.length);
    final crc = ByteData(4)..setUint32(0, getCrc32(body));
    return Uint8List.fromList([...len.buffer.asUint8List(), ...body, ...crc.buffer.asUint8List()]);
  }

  final head = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, 6);
  final row = [
    0,
    for (var i = 0; i < size; i++) ...[color >> 16, color >> 8 & 255, color & 255, 255],
  ];
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
    ...chunk('IHDR', head.buffer.asUint8List()),
    ...chunk('IDAT', zlib.encode([for (var i = 0; i < size; i++) ...row])),
    ...chunk('IEND', const []),
  ]);
}

const _basic = [
  'heart/bear/normal.png',
  'heart/bear/cheer.png',
  'money/normal.png',
  'tiers/dirt.png',
];

/// docs/SKIN-TOOL.md의 약속대로 만든 zip. [edit]로 skin.json을 고쳐 잘못된 파일을 만든다.
Uint8List _zip({
  List<String> paths = _basic,
  String name = '우리집',
  String mode = 'replace',
  Uint8List? image,
  void Function(Map<String, dynamic> json, Map<String, List<int>> files)? edit,
}) {
  final files = <String, List<int>>{for (final p in paths) p: image ?? _png()};
  final json = <String, dynamic>{
    'format': 1,
    'id': 'a1b2c3d4e5f60718',
    'name': name,
    'version': 1,
    'heartMode': mode,
    'friends': [
      for (final k in {
        for (final p in paths)
          if (p.startsWith('heart/')) p.split('/')[1],
      })
        {'key': k, 'name': k},
    ],
    'files': {
      for (final e in files.entries)
        e.key: {'bytes': e.value.length, 'sha256': '${sha256.convert(e.value)}'},
    },
  };
  edit?.call(json, files);
  final zip = Archive()..addFile(ArchiveFile.bytes('skin.json', utf8.encode(jsonEncode(json))));
  files.forEach((p, b) => zip.addFile(ArchiveFile.bytes(p, b)));
  return ZipEncoder().encodeBytes(zip);
}

/// 글꼴을 받으러 나가면 끝없이 기다리게 해서, 인터넷 없이도 화면 테스트가 끝나게 한다.
class _NoNet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _SilentClient();
}

class _SilentClient implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      Completer<HttpClientRequest>().future;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late Directory tmp;
  late SharedPreferences prefs;
  setUp(() async {
    HttpOverrides.global = _NoNet();
    tmp = await Directory.systemTemp.createTemp('skin_test');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });
  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } on FileSystemException {
      // 윈도우에서 그림 파일을 아직 쥐고 있을 때가 있다
    }
  });

  ProviderContainer open() {
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        skinRootProvider.overrideWithValue(() async => Directory('${tmp.path}/skins')),
        skinInboxProvider.overrideWithValue(() async => File('${tmp.path}/incoming.zip')),
        friendsProvider.overrideWithValue(const []),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('약속대로 만든 스킨을 읽고, 빠진 그림은 normal이나 기본 그림으로 대신한다', () {
    final s = SkinPackage.read(_zip()).info;
    expect((s.name, s.replace, s.friends.single.key), ('우리집', true, 'bear'));
    expect(s.friendFile('bear', 'cheer'), 'heart/bear/cheer.png');
    expect(s.friendFile('bear', 'sleepy'), 'heart/bear/normal.png');
    expect(s.moneyFile('bill'), 'money/normal.png');
    expect((s.tierFile('sav_01'), s.tierFile('sav_02')), ('tiers/dirt.png', null));
    expect(s.fileName, '우리집-스킨-v1.zip');

    final money = SkinPackage.read(_zip(paths: ['money/normal.png'], mode: 'add')).info;
    expect(money.friends, isEmpty);
    expect((money.replace, money.tierFile('sav_01')), (false, null));
    expect(SkinPackage.read(_zip(paths: ['tiers/dirt.png'])).info.moneyFile('hello'), null);
  });

  test('잘못된 파일은 까닭을 알리고 거절한다', () {
    void bad(Uint8List zip, String why) => expect(
      () => SkinPackage.read(zip),
      throwsA(isA<SkinError>().having((e) => e.message, 'message', contains(why))),
      reason: why,
    );
    bad(Uint8List.fromList(utf8.encode('zip이 아님')), '');
    bad(
      ZipEncoder().encodeBytes(Archive()..addFile(ArchiveFile.string('a.txt', 'a'))),
      '스킨 파일이 아니',
    );
    bad(_zip(edit: (j, _) => j['format'] = 2), '업데이트');
    bad(_zip(edit: (j, _) => j['name'] = ''), '스킨 정보');
    bad(_zip(edit: (j, _) => j['version'] = 'x'), '스킨 정보');
    bad(_zip(edit: (j, _) => j['friends'] = []), '스킨 정보');
    bad(_zip(paths: ['heart/bear/cheer.png']), '스킨 정보'); // normal이 없음
    bad(_zip(paths: ['money/hello.png']), '스킨 정보');
    for (final p in [
      '../evil.png',
      'heart/../../evil.png',
      '/evil.png',
      'money/run.sh',
      'x/normal.png',
    ]) {
      bad(_zip(paths: ['money/normal.png', p]), '스킨 정보');
    }
    bad(_zip(edit: (_, f) => f.remove('tiers/dirt.png')), '빠져');
    bad(_zip(edit: (_, f) => f['tiers/dirt.png'] = _png(32, 0xFF0000)), '망가졌');
    bad(_zip(image: Uint8List.fromList(List.filled(100, 7))), '망가졌');
    bad(_zip(image: _png(1025)), '망가졌');
    bad(Uint8List(SkinPackage.maxBytes + 1), '너무 커요');
  });

  test('적용하면 앱을 다시 켜도 남고, 새 스킨으로 바꾸면 전 스킨은 지워진다', () async {
    final zip = _zip();
    var c = open();
    expect(await c.read(skinProvider.future), null);
    await c.read(skinProvider.notifier).apply(SkinPackage.read(zip));
    expect(await c.read(activeSkinProvider)!.zip.readAsBytes(), zip); // 받은 그대로 다시 보낸다

    c = open();
    final again = (await c.read(skinProvider.future))!;
    expect(again.info.name, '우리집');
    expect(await again.file('heart/bear/cheer.png').exists(), isTrue);

    await c.read(skinProvider.notifier).apply(SkinPackage.read(_zip(name: '둘째 스킨')));
    expect(c.read(activeSkinProvider)!.info.name, '둘째 스킨');
    expect(Directory('${tmp.path}/skins').listSync(), hasLength(1));

    await c.read(skinProvider.notifier).clear();
    expect(c.read(activeSkinProvider), null);
    expect(Directory('${tmp.path}/skins').listSync(), isEmpty);
    expect(await open().read(skinProvider.future), null);
  });

  test('스킨 폴더가 없어졌으면 기본 그림으로 돌아간다', () async {
    await open().read(skinProvider.notifier).apply(SkinPackage.read(_zip()));
    await Directory('${tmp.path}/skins').delete(recursive: true);
    expect(await open().read(skinProvider.future), null);
  });

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 100; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
      await t.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('화면의 친구와 용돈 캐릭터가 스킨으로 바뀌고 다시 돌아온다', (t) async {
    final c = open();
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: Column(children: [Fox(FoxFace.cheer), MoneyMascot(MascotPose.bill)]),
        ),
      ),
    );
    await settle(t);
    expect(find.byType(SvgPicture), findsNWidgets(2));

    await t.runAsync(() => c.read(skinProvider.notifier).apply(SkinPackage.read(_zip())));
    await settle(t);
    expect(find.byType(SvgPicture), findsNothing);
    final shown = t.widgetList<SkinImage>(find.byType(SkinImage)).map((w) => w.file.path);
    expect(shown.first, endsWith('cheer.png'));
    expect(shown.last, endsWith('normal.png'));

    // 함께 나오는 스킨이면 여우도 나온다.
    await t.runAsync(
      () => c.read(skinProvider.notifier).apply(SkinPackage.read(_zip(mode: 'add'))),
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: Row(key: Key('two'), children: [Fox(FoxFace.normal), Fox(FoxFace.normal)]),
        ),
      ),
    );
    await settle(t);
    expect(find.byType(SkinImage), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);

    await t.runAsync(() => c.read(skinProvider.notifier).clear());
    await settle(t);
    expect(find.byType(SkinImage), findsNothing);
  });

  testWidgets('다른 앱에서 연 파일: 아이 폰은 부모 암호가 맞아야 적용된다', (t) async {
    await prefs.setString('deviceOwner', AppSettings.childRole);
    final c = open();
    await t.runAsync(() async {
      await File('${tmp.path}/incoming.zip').writeAsBytes(_zip());
    });
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: SkinInbox(child: Scaffold(body: Text('집'))),
        ),
      ),
    );
    await settle(t);
    expect(find.text('스킨 미리보기'), findsOneWidget);
    expect(File('${tmp.path}/incoming.zip').existsSync(), isFalse); // 두 번 열리지 않는다

    // 부모 암호가 없으면 먼저 정하라고 알린다.
    await t.tap(find.text('적용하기'));
    await settle(t);
    expect(find.text('부모 암호가 필요해요'), findsOneWidget);
    await t.tap(find.text('확인'));
    await settle(t);
    expect(c.read(activeSkinProvider), null);
    await t.runAsync(() => c.read(settingsProvider.notifier).setParentPasscode('1234'));

    Future<void> enter(String pin) async {
      await t.enterText(find.byType(TextField), pin);
      await t.tap(find.text('확인'));
      await settle(t);
    }

    await t.tap(find.text('적용하기'));
    await settle(t);
    await enter('9999');
    expect(find.text('암호가 맞지 않아요.'), findsOneWidget);
    expect(c.read(activeSkinProvider), null);
    await enter('1234');
    expect(c.read(activeSkinProvider)?.info.name, '우리집');
    expect(find.text('집'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('망가진 파일을 열면 까닭을 알리고 그대로 둔다', (t) async {
    final c = open();
    await t.runAsync(() => File('${tmp.path}/incoming.zip').writeAsBytes(const []));
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: SkinInbox(child: Scaffold(body: Text('집'))),
        ),
      ),
    );
    await settle(t);
    expect(find.text('스킨을 열 수 없어요'), findsOneWidget);
    expect(c.read(activeSkinProvider), null);
  });
}
