import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/heart/heart_shell.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/theme/app_theme.dart';
import 'package:son_allowance_app/widgets/child_avatar.dart';
import 'package:son_allowance_app/widgets/responsive_scaffold.dart';

/// 하트 모드 껍데기를 일반 폰 크기(360×740)에서 그려 본다.
void main() {
  // 월요일에는 '이번 주 용돈' 카드가 날짜를 한국어로 적는다.
  setUpAll(() => initializeDateFormatting('ko_KR'));
  Future<AppDatabase> pumpHeart(WidgetTester tester, String owner, {bool dark = false}) async {
    tester.view.physicalSize = const ui.Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'deviceOwner': owner});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(
      ChildrenCompanion.insert(id: 'k', name: '첫째', heartEnabled: const Value(true)),
    );
    await HeartService(db).praise('k', message: '잘했어', hearts: 7, by: '엄마');
    final child = (await db.allChildrenRaw()).single;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: dark ? ThemeData.dark() : buildLightTheme(),
          home: HeartShell(child: child),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    return db;
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  testWidgets('아이: 메뉴 4개와 내 하트 수가 보인다', (tester) async {
    await pumpHeart(tester, AppSettings.childRole);
    for (final t in ['내 기록', '이야기', '하트 가게', '내 하트', '7']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('부모: 칭찬하기 / 할 일·소원 / 가족회의', (tester) async {
    await pumpHeart(tester, '엄마');
    for (final t in ['칭찬하기', '아이 기록', '할 일·소원', '가족회의']) {
      expect(
        find.descendant(of: find.byType(NavigationBar), matching: find.text(t)),
        findsOneWidget,
        reason: t,
      );
    }
    expect(find.text('하트 가게'), findsNothing);
    await finish(tester);
  });

  testWidgets('폰이 다크모드여도 하트 모드는 밝은 화면', (tester) async {
    await pumpHeart(tester, '엄마', dark: true);
    expect(Theme.of(tester.element(find.byType(ModeSwitch))).brightness, Brightness.light);
    await finish(tester);
  });

  testWidgets('Heart와 Money에서 전환 단추와 얼굴이 같은 자리에 있다', (tester) async {
    final spots = <Rect>[];
    for (final wide in [false, true]) {
      for (final title in const [Text('짧은 화면'), SizedBox()]) {
        tester.view.physicalSize = ui.Size(wide ? 720 : 360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        await db.upsertChild(
          ChildrenCompanion.insert(id: 'k', name: '첫째', heartEnabled: const Value(true)),
        );
        final child = (await db.allChildrenRaw()).single;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: buildLightTheme(),
              home: title is SizedBox
                  ? HeartShell(child: child)
                  : ResponsiveScaffold(
                      selectedIndex: 0,
                      onSelect: (_) {},
                      appBar: LifeTopBar(child: child, onSettings: () {}),
                      pages: [title],
                      destinations: const [
                        NavigationDestination(icon: Icon(Icons.home), label: '홈'),
                        NavigationDestination(icon: Icon(Icons.settings), label: '설정'),
                      ],
                    ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        spots
          ..add(tester.getRect(find.byType(ModeSwitch)))
          ..add(tester.getRect(find.byType(ChildAvatar)))
          ..add(tester.getRect(find.byTooltip('설정 열기')));
        await finish(tester);
      }
      expect(spots.sublist(0, 3), spots.sublist(3));
      // 단추 오른쪽에 프로필, 그 옆 끝에 설정
      expect(spots[1].left, greaterThan(spots[0].right));
      expect(spots[2].left, greaterThanOrEqualTo(spots[1].right));
      expect(spots[0].height, lessThanOrEqualTo(LifeTopBar.height));
      // 단추는 화면 정가운데
      expect(
        spots[0].center.dx,
        moreOrLessEquals(
          tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
          epsilon: 0.5,
        ),
      );
      expect(tester.takeException(), isNull);
      spots.clear();
    }
  });

  // 저장된 값이 꺼져 있을 때 LifeShell을 띄운다.
  Future<(AppDatabase, DateTime)> pumpOff(WidgetTester tester, String owner) async {
    tester.view.physicalSize = const ui.Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // 이미 쓰던 폰: 처음 한 번만 하는 정리는 끝나 있다.
    SharedPreferences.setMockInitialValues({
      'deviceOwner': owner,
      'pastExpenseReclassified': true,
      'interestNormalizedV1': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final before = DateTime(2026, 1, 1);
    await db.upsertChild(
      ChildrenCompanion.insert(id: 'k', name: '첫째', updatedAt: Value(before)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: buildLightTheme(),
          home: StreamBuilder(
            stream: db.watchChildren(),
            builder: (_, snap) =>
                snap.hasData ? LifeShell(child: snap.data!.single) : const SizedBox(),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return (db, before);
  }

  testWidgets('아이 폰: 하트가 꺼져 있어도 켜지고, 부모가 꺼도 다시 켜진다', (tester) async {
    final (db, before) = await pumpOff(tester, AppSettings.childRole);
    expect(find.byType(ModeSwitch), findsWidgets);
    var child = (await db.allChildrenRaw()).single;
    expect(child.heartEnabled, isTrue);
    // 더 새로운 부모 기록을 이기지 않도록 1초만 늦춘다.
    expect(child.updatedAt, before.add(const Duration(seconds: 1)));

    final later = DateTime(2026, 6, 1);
    await db.updateChildPartial(
      'k',
      ChildrenCompanion(heartEnabled: const Value(false), updatedAt: Value(later)),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    child = (await db.allChildrenRaw()).single;
    expect(child.heartEnabled, isTrue);
    expect(child.updatedAt, later.add(const Duration(seconds: 1)));
    expect(find.byType(ModeSwitch), findsWidgets);
    await finish(tester);
  });

  testWidgets('부모 폰: 꺼 둔 하트를 앱이 마음대로 켜지 않는다', (tester) async {
    final (db, before) = await pumpOff(tester, '엄마');
    expect(find.byType(ModeSwitch), findsNothing);
    final child = (await db.allChildrenRaw()).single;
    expect(child.heartEnabled, isFalse);
    expect(child.updatedAt, before);
    await finish(tester);
  });
}
