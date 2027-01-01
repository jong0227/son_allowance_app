import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/coupon_levels.dart';
import 'package:son_allowance_app/data/stickers.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/photo_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/heart/heart_widgets.dart';
import 'package:son_allowance_app/screens/heart/story_book.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/photo_store.dart';
import 'package:son_allowance_app/widgets/photos.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

class _Cloud implements PhotoCloud {
  final docs = <String, Uint8List>{};
  bool online = true;
  void _check() => online ? null : throw StateError('끊김');
  @override
  Future<void> sendPhoto(String key, Uint8List jpg) async {
    _check();
    docs[key] = jpg;
  }

  @override
  Future<Uint8List?> getPhoto(String key) async {
    _check();
    return docs[key];
  }

  @override
  Future<void> dropPhoto(String key) async {
    _check();
    docs.remove(key);
  }
}

void main() {
  late AppDatabase db;
  late HeartService s;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    s = HeartService(db);
    await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
  });
  tearDown(() => db.close());

  Future<void> coupon(String id, String title, {int hearts = 0, String? status, String? wish}) => db
      .into(db.wishOrders)
      .insert(
        WishOrdersCompanion.insert(
          id: id,
          childId: 'k',
          wishId: wish ?? (hearts > 0 ? HeartService.spinCoupon : HeartService.spinGift),
          titleAtOrder: title,
          priceAtOrder: hearts,
          status: Value(status ?? (hearts > 0 ? 'coupon' : 'requested')),
        ),
      );
  Future<List<WishOrder>> box() async =>
      (await db.select(db.wishOrders).get()).where((o) => o.status != 'merged').toList();

  test('모든 게임 선물은 다섯 단계까지 이름이 다르게 이어진다', () {
    for (final first in [
      for (final (_, title, _) in HeartService.spinStarters) title,
      '아이스크림 먹기',
    ]) {
      expect(giftLevel(first), 1, reason: first);
      final names = [first];
      while (nextGiftTitle(names.last) != null) {
        names.add(nextGiftTitle(names.last)!);
        expect(giftLevel(names.last), names.length, reason: names.last);
      }
      expect(names.toSet(), hasLength(couponMaxLevel), reason: first);
      expect(names.last, startsWith('히든 '));
    }
  });

  test('쿠폰 열여섯 장이 히든 한 장이 된다. 할인권은 하트 합이 그대로다', () async {
    for (var i = 0; i < 16; i++) {
      await coupon('g$i', '아빠 코스터 1회권');
      await coupon('c$i', '하트 3개 할인권', hearts: 3);
    }
    for (var n = 0; n < 30; n++) {
      final p = couponPairs(await box()).first;
      await s.mergeCouponPair('k', p.a.id, p.b.id, by: '아들');
    }
    final left = await box();
    expect(couponPairs(left), isEmpty);
    expect(left.map((o) => (o.titleAtOrder, o.level)).toSet(), {
      ('히든 아빠 코스터 집 전체 놀이공원 모드', 5),
      ('히든 하트 48개 할인권', 5),
    });
    expect(left.singleWhere((o) => o.isDiscount).priceAtOrder, 48);
  });

  test('다른 쿠폰, 부탁한 쿠폰, 이미 합친 쿠폰, 가게 소원은 합칠 수 없다', () async {
    await coupon('a', '댄스타임 10분');
    await coupon('b', '댄스타임 10분');
    await coupon('c', '간식 하나 고르기');
    await coupon('d', '댄스타임 10분', status: 'asked');
    await coupon('w1', '놀이공원', wish: 'w');
    await coupon('w2', '놀이공원', wish: 'w');
    for (final (x, y) in [('a', 'c'), ('a', 'd'), ('a', 'a'), ('w1', 'w2')]) {
      await expectLater(s.mergeCouponPair('k', x, y, by: '아들'), throwsA(isA<HeartRefused>()));
    }
    await s.mergeCouponPair('k', 'a', 'b', by: '아들');
    await expectLater(s.mergeCouponPair('k', 'a', 'b', by: '아들'), throwsA(isA<HeartRefused>()));
    expect((await box()).where((o) => o.titleAtOrder == '댄스타임 20분'), hasLength(1));
  });

  test('합쳐도 게임 횟수가 다시 생기지 않는다', () async {
    await s.addSpinStarters(by: '아빠');
    final now = DateTime(2026, 9, 9);
    for (var i = 0; i < 2; i++) {
      await s.spin('k', by: '아들', now: now, random: _Fixed());
    }
    final two = await box();
    await s.mergeCouponPair('k', two[0].id, two[1].id, by: '아들', now: now);
    await expectLater(s.spin('k', by: '아들', now: now), throwsA(isA<HeartRefused>()));
  });

  test('스티커: 고른 세트에서 없는 것만 나오고, 받을 것이 없으면 안 나온다', () async {
    await s.startStickers('k', 5, by: '아들');
    await s.startStickers('k', 9, by: '아들'); // 처음 적은 수를 지킨다
    final base = (await db.select(db.heartNotes).get()).single;
    expect((base.message, base.updatedAt), ('5', DateTime(2020, 1, 1, 0, 0, 5)));
    final picks = <String>[];
    final set = stickerPages[3];
    for (var i = 0; i < 12; i++) {
      final got = await s.openSticker(
        'k',
        set,
        StickerBook(earned: 17, base: 5, picks: picks),
        by: '아들',
      );
      picks.add(got.sticker.id);
    }
    expect(picks.toSet(), set.stickers.map((x) => x.id).toSet());
    await expectLater(
      s.openSticker('k', stickerPages[4], StickerBook(earned: 17, base: 5, picks: picks), by: '아들'),
      throwsA(isA<HeartRefused>()),
    );
  });

  group('사진', () {
    late Directory dir;
    late _Cloud cloud;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('photos');
      cloud = _Cloud();
    });
    tearDown(() => dir.deleteSync(recursive: true));
    PhotoStore phone(String name, {bool readOnly = false}) => PhotoStore(
      folder: () async => Directory('${dir.path}/$name'),
      cloud: () => cloud,
      readOnly: readOnly,
    );

    test('끊겼을 때 넣은 사진은 이어지면 가고, 다른 폰은 한 번만 받고, 지우면 사라진다', () async {
      final kid = phone('kid'), dad = phone('dad');
      final jpg = Uint8List.fromList([1, 2, 3]);
      cloud.online = false;
      await kid.put('p', jpg);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(cloud.docs, isEmpty);
      expect(await kid.get('p'), jpg); // 넣은 폰에서는 바로 보인다
      cloud.online = true;
      expect(await dad.get('p'), isNull);
      await kid.sendWaiting();
      expect(await dad.get('p'), jpg);
      cloud.online = false;
      expect(await dad.get('p'), jpg);
      cloud.online = true;
      await kid.drop('p');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(cloud.docs, isEmpty);
      expect(await kid.get('p'), isNull);
    });

    test('체험에서는 넣지도 지우지도 않는다', () async {
      cloud.docs['p'] = Uint8List(1);
      final p = phone('x', readOnly: true);
      await p.put('q', Uint8List(1));
      await p.drop('p');
      await p.sendWaiting();
      expect(await p.get('p'), isNotNull);
      expect(cloud.docs.keys, ['p']);
      expect(Directory('${dir.path}/x').existsSync(), isFalse);
    });

    test('복잡한 사진도 150KB 안으로 줄고, 비치는 곳은 희다', () {
      final r = Random(1);
      final noise = Uint8List.fromList([
        for (var i = 0; i < 1080 * 800; i++) ...[
          r.nextInt(256),
          r.nextInt(256),
          r.nextInt(256),
          255,
        ],
      ]);
      final jpg = encodePhoto((noise, 1080, 800));
      expect(jpg.length, lessThanOrEqualTo(photoMaxBytes));
      expect(img.decodeJpg(jpg), isNotNull);
      final clear = img.decodeJpg(encodePhoto((Uint8List(64 * 64 * 4), 64, 64)))!.getPixel(9, 9);
      expect(clear.r, greaterThan(250));
    });

    test('큰 사진은 줄여서 붙고, 그림이 아닌 것은 안 붙는다', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final jpg = img.decodeJpg(await shrinkPhoto(_castle()))!;
      expect((jpg.width, jpg.height), (1080, 720));
      final draft = PhotoDraft(max: 1);
      expect(await draft.add(Uint8List.fromList([1, 2, 3])), isFalse);
      expect(draft.keys, isEmpty);
      expect(await draft.add(_castle()), isTrue);
      expect((draft.full, draft.dirty, draft.busy), (true, true, false));
    });

    testWidgets('붙인 사진이 읽는 화면에 나오고, 누르면 크게 보인다', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'deviceOwner': '아빠'});
      final prefs = await SharedPreferences.getInstance();
      final id = await s.saveNote('k', kind: 'brag', message: '블록으로 성을 만들었어', by: '아들');
      await s.savePhotos('k', id, ['a', 'gone'], by: '아들');
      final jpg = img.encodeJpg(img.decodePng(_castle())!);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
            photoProvider.overrideWith((ref, key) => key == 'a' ? jpg : null),
          ],
          child: RepaintBoundary(
            key: const Key('shot'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: heartTheme,
              home: StoryReadPage(childId: 'k', ids: [id]),
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 80));
        }
      }

      await settle();
      expect(find.text('다시 받기'), findsOneWidget); // 아직 안 올라온 사진
      final dir = Platform.environment['SHOT_DIR'];
      if (dir != null) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
        await settle();
        final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
        await tester.runAsync(() async {
          final image = await box.toImage(pixelRatio: 2);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$dir/photo_read.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      await tester.tap(find.bySemanticsLabel('붙인 사진'));
      await settle();
      expect(find.byTooltip('닫기'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    test('글에 붙인 사진 이름을 남기고, 빼면 지운다', () async {
      await s.savePhotos('k', 't', ['a', 'b'], by: '아들');
      expect((await db.select(db.heartNotes).get()).single.message, 'a,b');
      await s.savePhotos('k', 't', [], by: '아들');
      expect((await db.select(db.heartNotes).get()).single.deletedAt, isNotNull);
    });
  });
}

/// 늘 첫 선물
class _Fixed implements Random {
  @override
  int nextInt(int max) => 1;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

/// 가로 2400 그림
Uint8List _castle() {
  final big = img.Image(width: 2400, height: 1600);
  img.fill(big, color: img.ColorRgb8(90, 170, 240));
  img.fillRect(big, x1: 700, y1: 500, x2: 1700, y2: 1500, color: img.ColorRgb8(250, 190, 60));
  return img.encodePng(big);
}
