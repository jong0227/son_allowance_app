import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/app.dart';
import 'package:son_allowance_app/classic/screens/economy_screen.dart' as old_economy;
import 'package:son_allowance_app/classic/screens/overview_screen.dart' as old_home;
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/providers/classic_provider.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/invest_screen.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/screens/main_shell.dart';
import 'package:son_allowance_app/screens/map_screen.dart';
import 'package:son_allowance_app/screens/overview_screen.dart';
import 'package:son_allowance_app/services/heart_service.dart';

void main() {
  for (final width in [360.0, 411.0, 800.0]) {
    testWidgets('구버전 용돈 화면으로 갔다가 돌아온다 (폭 $width)', (tester) async {
      await initializeDateFormatting('ko_KR');
      await initializeDateFormatting('ko');
      tester.view.physicalSize = Size(width, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await seedDemo(db, prefs);
      await prefs.setString('deviceOwner', AppSettings.childRole);
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
      );
      Future<void> settle([int n = 20]) async {
        for (var i = 0; i < n; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
      }

      c.read(appModeProvider.notifier).state = AppMode.money;
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const AllowanceApp()),
      );
      await settle(30);
      expect(find.byType(OverviewScreen), findsOneWidget);
      await tester.tap(find.text('구버전으로 가기'));
      await settle();
      expect(find.byType(OverviewScreen), findsNothing);
      expect(find.byType(old_home.OverviewScreen), findsOneWidget);
      expect(prefs.getBool('classicMoney'), true);
      // 새로 생긴 기능(진짜 ETF)은 구버전에서도 쓴다.
      c.read(mainTabIndexProvider.notifier).state = 2;
      await settle();
      expect(find.byType(InvestSection), findsOneWidget);
      c.read(mainTabIndexProvider.notifier).state = 1;
      await settle();
      c.read(mainTabIndexProvider.notifier).state = 3;
      await settle();
      expect(find.byType(old_economy.EconomyScreen), findsOneWidget);
      c.read(mainTabIndexProvider.notifier).state = 0;
      await settle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('새 버전으로 가기'));
      await settle();
      expect(find.byType(OverviewScreen), findsOneWidget);
      expect(c.read(classicMoneyProvider), false);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await tester.pump(const Duration(seconds: 10));
      await db.close();
    });
  }

  test('지도에 배운 만큼과 밝기를 끼워 넣는다', () {
    const html = '<head><!--LIFE--></head>';
    Map<String, dynamic> life(String page) =>
        jsonDecode(RegExp(r'window\.LIFE=(.*)</script>').firstMatch(page)!.group(1)!)
            as Map<String, dynamic>;
    final page = mapPage(html, dark: true, state: '{"done":{"a":true},"x":"</script>"}');
    expect('</script>'.allMatches(page).length, 1); // 글 속의 태그가 화면을 깨지 않는다
    expect(life(page), {
      'dark': true,
      'state': {
        'done': {'a': true},
        'x': '</script>',
      },
    });
    for (final bad in [null, '', '[1]', '깨진 글']) {
      expect(life(mapPage(html, dark: false, state: bad))['state'], isEmpty);
    }
    expect(isMapState('{"v":1}'), true);
    expect(isMapState('[]'), false);
    expect(isMapState('깨진 글'), false);
    expect(isMapState('{"a":"${'x' * 60001}"}'), false);
  });

  test('지도 기록은 과목마다 한 줄을 덮어쓴다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final s = HeartService(db);
    await s.saveMap('k', 'math', '{"v":1}', by: '아들');
    await s.saveMap('k', 'math', '{"v":2}', by: '아들');
    await s.saveMap('k', 'science', '{"v":1}', by: '아들');
    final rows = await db.select(db.heartNotes).get();
    expect({for (final r in rows) r.id: r.message}, {
      'hm_k_math': '{"v":2}',
      'hm_k_science': '{"v":1}',
    });
  });
}
