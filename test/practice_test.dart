import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/app.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/praise_lines.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/practice.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 그림으로 보려면: SHOT_DIR=<폴더> flutter test test/practice_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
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
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    // 앱을 켤 때 하는 자동 백업과 인터넷 글꼴 받기는 이 테스트와 상관없어 대답하지 않고 둔다.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) => Completer<Object?>().future,
    );
  });

  /// 모든 표의 내용을 글자로. 진짜 기록이 한 줄이라도 바뀌면 달라진다.
  Future<String> dump(AppDatabase db) async {
    final out = StringBuffer();
    for (final t in db.allTables) {
      final rows = await db.customSelect('SELECT * FROM "${t.actualTableName}"').get();
      out.writeln('${t.actualTableName} ${rows.map((r) => r.data).toList()}');
    }
    return out.toString();
  }

  test('예시 문구는 힘마다 50개, 겹치지 않고, 됨됨이 칭찬이나 약속이 없다', () {
    final all = [
      for (final p in <HeartPower?>[null, ...HeartPower.values]) ...praiseLines(p),
    ];
    for (final p in <HeartPower?>[null, ...HeartPower.values]) {
      expect(praiseLines(p).length, greaterThanOrEqualTo(50), reason: '$p');
    }
    expect(all.toSet(), hasLength(all.length));
    for (final l in all) {
      expect(l.length, lessThanOrEqualTo(40), reason: l);
      expect(l, isNot(matches('착하|똑똑|하트|용돈|상으로|사 줄게')));
    }
  });

  testWidgets('부모 체험: 게임을 여러 번 하고 끝내도 진짜 기록과 설정은 그대로다', (tester) async {
    await initializeDateFormatting('ko_KR');
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    const bars = FakeViewPadding(top: 24, bottom: 24);
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedDemo(db, prefs);
    // 게임이 꺼져 있어도 체험에서는 할 수 있어야 한다
    for (final w in (await db.select(db.wishes).get()).where(HeartService.isSpinGift)) {
      await HeartService(db).deleteWish(w.id, by: '엄마');
    }
    await prefs.setString('deviceOwner', '아빠');
    await prefs.setString('familyCode', 'ABC123');

    // 화면만 바뀌고 앱이 하는 일(동기화·백업)은 이 테스트와 상관없어 복사와 저장만 직접 본다.
    final before = await dump(db);
    final keys = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    final copy = AppDatabase.forTesting(NativeDatabase.memory());
    await copyForPractice(db, copy, demoChildId);
    final fake = PracticePrefs.from(prefs, childId: demoChildId, opened: const []);
    expect(fake.getString('familyCode'), isNull); // 가족 동기화에 붙지 않는다
    expect(fake.getString('deviceOwner'), AppSettings.childRole);
    await fake.setString('deviceOwner', '엄마');
    final s = HeartService(copy, spinsPerWeek: practiceSpins);
    await s.praise(demoChildId, message: '체험', hearts: practiceHearts, by: '아빠');
    for (var i = 0; i < 10; i++) {
      await s.spin(demoChildId, by: '아들');
    }
    expect(await dump(db), before);
    expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, keys);
    await copy.close();
  });

  testWidgets('부모 체험: 카드를 눌러 아이 화면으로 가고, 끝내기로 돌아온다', (tester) async {
    await initializeDateFormatting('ko_KR');
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    const bars = FakeViewPadding(top: 24, bottom: 24);
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedDemo(db, prefs);
    await prefs.setString('deviceOwner', '아빠');

    Future<void> settle([int n = 15]) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> shot(String name) async {
      if (shotDir == null) return;
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await settle();
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
      await tester.runAsync(() async {
        final png = await (await box.toImage(
          pixelRatio: 2,
        )).toByteData(format: ui.ImageByteFormat.png);
        File('$shotDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: PracticeHost(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
          child: const AllowanceApp(),
        ),
      ),
    );
    await settle();
    await shot('1_top');
    await tester.tap(find.byType(ModeSwitch));
    await settle();
    await shot('2_menu');
    expect(find.text('Science'), findsOneWidget);
    await tester.tapAt(const Offset(20, 600)); // 바깥을 누르면 닫힌다
    await settle();
    expect(find.text('Science'), findsNothing);

    await tester.tap(find.text('칭찬 카드 쓰기'));
    await settle();
    await shot('3_card');
    await tester.tap(find.textContaining('예시 50개'));
    await settle();
    await tester.tap(find.text('도전하기').last);
    await settle();
    await shot('4_lines');
    await tester.tap(find.text(praiseLines(HeartPower.challenge).first));
    await settle();
    expect(find.text(praiseLines(HeartPower.challenge).first), findsOneWidget);
    await shot('5_filled');
    await tester.enterText(find.byType(TextField), '');
    await settle();
    await tester.binding.handlePopRoute();
    await settle();

    await tester.tap(find.text('아이 기록'));
    await settle();
    await tester.tap(find.text('하트 가게'));
    await settle();
    await shot('6_entry');
    final before = await dump(db);
    await tester.tap(find.text('아이처럼 직접 해 보기'));
    await settle(30);
    expect(find.text('체험 중'), findsOneWidget);
    await shot('7_shop');
    await tester.tap(find.text('하트 게임').first);
    await settle();
    await shot('8_games');
    expect(find.textContaining('몇 번이든'), findsWidgets);
    await tester.scrollUntilVisible(find.text('하트 룰렛'), 150, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('하트 룰렛'));
    await settle();
    for (var i = 0; i < 3; i++) {
      // 일주일 두 번을 넘겨도 된다
      await tester.tap(find.text('돌리기'));
      await settle(140);
      expect(find.textContaining('에서 나왔어!'), findsOneWidget, reason: '$i번째');
      if (i == 0) await shot('9_result');
      await tester.tapAt(const Offset(180, 90));
      await settle();
      if (find.textContaining('에서 나왔어!').evaluate().isNotEmpty) {
        await tester.binding.handlePopRoute();
        await settle();
      }
    }
    await tester.tap(find.text('부모 화면'));
    await settle();
    expect(find.text('칭찬 카드 쓰기'), findsOneWidget);
    await shot('10_parent');
    await tester.tap(find.byTooltip('설정 열기'));
    await settle();
    expect(find.textContaining('체험하는 동안에는 설정을'), findsOneWidget);
    await tester.tap(find.text('끝내기'));
    await settle();
    expect(find.text('체험 중'), findsNothing);
    expect(find.text('아이처럼 직접 해 보기'), findsOneWidget); // 보던 자리로
    expect(await dump(db), before);
    expect(prefs.getString('deviceOwner'), '아빠');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
