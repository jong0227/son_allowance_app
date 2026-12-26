import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/children_screen.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/heart_sync.dart';
import 'package:son_allowance_app/services/sync_service.dart';

/// 엄마 아빠가 아이 이름을 다르게 적어 같은 아이가 둘로 남았을 때.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const io = ExportImportService();
  final shotDir = Platform.environment['SHOT_DIR'];

  setUpAll(() async {
    if (shotDir == null) return;
    for (final v in ['regular', '500', '600', '700', '800', '900']) {
      final font = FontLoader('NotoSansKR_$v');
      for (final w in ['Regular', 'Medium', 'Bold']) {
        final bytes = File('C:/Windows/Fonts/NotoSansKR-$w.ttf').readAsBytesSync();
        font.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await font.load();
    }
  });

  AppDatabase open() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<void> addKid(AppDatabase db, String id, String name) => db.upsertChild(
    ChildrenCompanion.insert(
      id: id,
      name: name,
      heartEnabled: const Value(true),
      updatedAt: Value(DateTime(2026, 12, 1)),
    ),
  );
  Future<List<String>> alive(AppDatabase db) async =>
      [for (final c in await db.allChildrenRaw()) if (c.deletedAt == null) c.id];

  /// 엄마가 아빠 가족에 들어온다(joinFamily에서 Firestore만 뺀 것)
  Future<String?> join(AppDatabase mom, AppDatabase dad) async {
    final data = await io.serializeAll(dad, '아빠', includeHeart: false);
    final family = FamilySyncService.childIdsIn({'data': data});
    await io.applyImport(await io.previewImportData(data, mom), mom);
    return mom.reconcileToSingleChild('엄마', family: family);
  }

  test('이름이 달라 둘로 남아도 가족이 쓰던 아이를 보여 준다', () async {
    final dad = open(), mom = open();
    await addKid(dad, 'real', '첫째');
    await HeartService(dad).praise('real', message: '잘했어', hearts: 1, by: '아빠');
    await addKid(mom, 'mine', '아이');
    await HeartService(mom).seedStarters('mine');
    await HeartService(mom).praise('mine', message: '시험', hearts: 1, by: '엄마');

    expect(await join(mom, dad), 'real', reason: '하트 기록이 아직 안 왔어도');
    expect((await alive(mom)).toSet(), {'real', 'mine'}, reason: '이름이 다르면 저절로 지우지 않는다');
  });

  test('하트를 먼저 켰어도 이름이 같으면 빈 쪽만 정리되고 기록이 이어진다', () async {
    final dad = open(), mom = open();
    await addKid(dad, 'real', '첫째');
    await HeartService(dad).praise('real', message: '잘했어', hearts: 1, by: '아빠');
    await addKid(mom, 'mine', '첫째');
    await HeartService(mom).seedStarters('mine');
    expect(await mom.childDataCount('mine'), 0, reason: '저절로 들어간 할 일은 기록이 아니다');

    expect(await join(mom, dad), 'real');
    expect(await alive(mom), ['real']);
    for (final b in (await HeartSync.buildBuckets(dad)).values) {
      await HeartSync.applyBucket(mom, b['data'] as Map<String, dynamic>);
    }
    await mom.reconcileToSingleChild('엄마');
    expect(await alive(mom), ['real']);
    expect(await mom.childDataCount('real'), greaterThan(0));
  });

  test('치운 프로필은 다른 폰에서도 사라지고, 하나 남은 아이는 치울 수 없다', () async {
    final dad = open(), mom = open();
    await addKid(dad, 'real', '첫째');
    await addKid(mom, 'mine', '아이');
    await join(mom, dad);
    await join(dad, mom);
    expect((await alive(dad)).length, 2);

    expect(await mom.hideChild('mine'), true);
    await join(dad, mom);
    expect(await alive(dad), ['real']);
    // 치우기 전의 옛 내용이 다시 와도 되살아나지 않는다.
    await join(mom, dad);
    expect(await alive(mom), ['real']);
    expect(await mom.hideChild('real'), false);
    expect(await alive(mom), ['real']);
  });

  testWidgets('아이를 고르고, 빈 프로필을 치운다', (tester) async {
    tester.view.physicalSize = const ui.Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'deviceOwner': '엄마', kSelectedChildKey: 'mine'});
    final prefs = await SharedPreferences.getInstance();
    final db = open();
    await addKid(db, 'mine', '아이');
    await addKid(db, 'real', '첫째');
    await HeartService(db).praise('real', message: '잘했어', hearts: 1, by: '아빠');
    final box = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(box.dispose);
    expect(box.read(selectedChildIdProvider), 'mine', reason: '골랐던 아이를 기억한다');

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final shot = GlobalKey();
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: box,
        child: RepaintBoundary(
          key: shot,
          child: MaterialApp(navigatorKey: nav, home: const Text('처음')),
        ),
      ),
    );
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const ChildrenPage(now: 'mine')),
    );
    await settle();
    Future<void> snap(String name) async {
      if (shotDir == null) return;
      await tester.runAsync(() async {
        final img = await (shot.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$shotDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await snap('children');
    expect(find.text('지금 보는 아이 · 기록 없음'), findsOneWidget);
    expect(find.text('치우기'), findsOneWidget, reason: '지금 보는 아이는 치울 수 없다');

    await tester.tap(find.text('첫째'));
    await settle();
    expect(box.read(selectedChildIdProvider), 'real');
    expect(find.text('처음'), findsOneWidget);

    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const ChildrenPage(now: 'real')),
    );
    await settle();
    await tester.tap(find.text('치우기'));
    await settle();
    await snap('children_ask');
    await tester.tap(find.widgetWithText(FilledButton, '치우기'));
    await settle();
    expect(find.text('아이'), findsNothing);
    expect(await alive(db), ['real']);
    expect(tester.takeException(), shotDir == null ? isNull : anything);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
