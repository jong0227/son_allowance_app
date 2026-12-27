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
import 'package:son_allowance_app/classic/widgets/tier_widgets.dart' as classic;
import 'package:son_allowance_app/data/app_database.dart' show Tier;
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/providers/skin_provider.dart';
import 'package:son_allowance_app/screens/skin_screen.dart';
import 'package:son_allowance_app/services/skin_package.dart';
import 'package:son_allowance_app/widgets/life_art.dart';
import 'package:son_allowance_app/widgets/money_mascot.dart';
import 'package:son_allowance_app/widgets/tier_widgets.dart';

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

  test('저축 등급 31개의 그림을 모두 스킨에 넣을 수 있다', () {
    expect(tierSkinNames.keys, [for (var i = 1; i <= 31; i++) 'sav_${'$i'.padLeft(2, '0')}']);
    // GPT에게 줄 지침의 이름도 같아야 한다
    final guide = File('assets/skin_guide.txt').readAsStringSync();
    final listed = RegExp(r'^ ?\d+ (\w+) = ', multiLine: true).allMatches(guide);
    expect(listed.map((m) => m[1]), unorderedEquals(tierSkinNames.values));
    final paths = [for (final n in tierSkinNames.values) 'tiers/$n.png'];
    expect(SkinPackage.read(_zip(paths: paths)).info.tierCount, 31);
  });

  testWidgets('저축 등급은 스킨 그림이 먼저, 스킨에 없으면 직접 넣은 그림, 그것도 없으면 이모지', (tester) async {
    final own = '${tmp.path}/own.png';
    await prefs.setString('tierIconPaths', jsonEncode({'sav_01': own, 'sav_02': own}));
    final c = open();
    await tester.runAsync(() async {
      await File(own).writeAsBytes(_png());
      await c.read(skinProvider.future);
    });
    Tier tier(String id) => Tier(
      id: id,
      kind: 'savings',
      sortOrder: 1,
      threshold: 0,
      title: id,
      icon: '🟫',
      updatedAt: DateTime(2026),
    );
    Future<List<String?>> shown() async {
      final all = <String?>[];
      for (final id in ['sav_01', 'sav_02', 'sav_03']) {
        for (final icon in [TierIcon(tier: tier(id)), classic.TierIcon(tier: tier(id))]) {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: c,
              child: MaterialApp(home: icon),
            ),
          );
          final image = find.byType(Image).evaluate();
          all.add(
            image.isEmpty
                ? null
                : ((image.single.widget as Image).image as FileImage).file.path
                      .replaceAll(r'\', '/')
                      .split('/')
                      .last,
          );
        }
      }
      return all;
    }

    expect(await shown(), ['own.png', 'own.png', 'own.png', 'own.png', null, null]);
    await tester.runAsync(() => c.read(skinProvider.notifier).apply(SkinPackage.read(_zip())));
    expect(await shown(), ['dirt.png', 'dirt.png', 'own.png', 'own.png', null, null]);
    await tester.runAsync(() => c.read(skinProvider.notifier).clear());
    expect((await shown()).first, 'own.png');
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

  test('적용했던 스킨은 남아서 다시 고를 수 있고, 지우거나 이름이 같을 때만 없어진다', () async {
    final zip = _zip();
    var c = open();
    Future<List<String>> saved() async => [
      for (final s in await c.read(savedSkinsProvider.future)) s.info.name,
    ];
    expect(await c.read(skinProvider.future), null);
    expect(await saved(), isEmpty);
    await c.read(skinProvider.notifier).apply(SkinPackage.read(zip));
    expect(await c.read(activeSkinProvider)!.zip.readAsBytes(), zip); // 받은 그대로 다시 보낸다

    c = open();
    final first = (await c.read(skinProvider.future))!;
    expect(first.info.name, '우리집');
    expect(await first.file('heart/bear/cheer.png').exists(), isTrue);

    // 쓰다 만 폴더는 다음에 적용할 때 치운다.
    await Directory('${tmp.path}/skins/broken').create();
    final skins = c.read(skinProvider.notifier);
    await skins.apply(SkinPackage.read(_zip(name: '둘째 스킨')));
    expect(c.read(activeSkinProvider)!.info.name, '둘째 스킨');
    expect(await saved(), ['둘째 스킨', '우리집']);
    expect(Directory('${tmp.path}/skins').listSync(), hasLength(2));

    // 파일 없이 다시 고르고, 앱을 다시 켜도 그대로다.
    await skins.use((await c.read(savedSkinsProvider.future)).last);
    c = open();
    expect((await c.read(skinProvider.future))!.info.name, '우리집');
    await c.read(skinProvider.notifier).clear();
    expect(c.read(activeSkinProvider), null);
    expect(await saved(), hasLength(2));

    // 이름이 같으면 새 것으로 바뀐다.
    await c
        .read(skinProvider.notifier)
        .apply(
          SkinPackage.read(_zip(paths: ['money/normal.png'], edit: (j, _) => j['version'] = 2)),
        );
    expect(await saved(), ['둘째 스킨', '우리집']);
    expect((await c.read(savedSkinsProvider.future)).last.info.version, 2);

    // 안 쓰는 것을 지우면 쓰던 것은 그대로, 쓰던 것을 지우면 기본 그림
    await c.read(skinProvider.notifier).remove((await c.read(savedSkinsProvider.future)).first);
    expect(await saved(), ['우리집']);
    expect(c.read(activeSkinProvider)!.info.name, '우리집');
    await c.read(skinProvider.notifier).remove(c.read(activeSkinProvider)!);
    expect(await saved(), isEmpty);
    expect(c.read(activeSkinProvider), null);
    expect(Directory('${tmp.path}/skins').listSync(), isEmpty);
    expect(await open().read(skinProvider.future), null);
  });

  test('스킨 폴더가 없어졌으면 기본 그림으로 돌아간다', () async {
    await open().read(skinProvider.notifier).apply(SkinPackage.read(_zip()));
    // 윈도우 백신 등이 방금 쓴 파일을 잠깐 쥐고 있을 수 있다.
    final skins = Directory('${tmp.path}/skins');
    for (var i = 0; skins.existsSync(); i++) {
      try {
        await skins.delete(recursive: true);
      } on FileSystemException {
        if (i == 20) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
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

  testWidgets('스킨 화면에서 남겨 둔 스킨을 눌러 바꾸고, 점 세 개로 지운다', (t) async {
    final c = open();
    await t.runAsync(() async {
      await c.read(skinProvider.notifier).apply(SkinPackage.read(_zip(name: '가을')));
      await c.read(skinProvider.notifier).apply(SkinPackage.read(_zip(name: '겨울')));
    });
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: SkinPage()),
      ),
    );
    await settle(t);
    expect(c.read(activeSkinProvider)?.info.name, '겨울');
    await t.tap(find.text('가을'));
    await settle(t);
    expect(c.read(activeSkinProvider)?.info.name, '가을');
    await t.tap(find.text('기본 그림'));
    await settle(t);
    expect(c.read(activeSkinProvider), null);
    expect(find.text('겨울'), findsOneWidget);

    await t.tap(find.byTooltip('겨울 더 보기'));
    await settle(t);
    await t.tap(find.text('이 폰에서 지우기'));
    await settle(t);
    await t.tap(find.text('지우기'));
    await settle(t);
    expect(find.text('겨울'), findsNothing);
    expect(find.text('가을'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('다른 앱에서 연 파일: 아이 폰에서도 암호 없이 적용된다', (t) async {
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

    await t.runAsync(() => c.read(settingsProvider.notifier).setParentPasscode('1234'));
    await t.tap(find.text('적용하기'));
    await settle(t);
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
