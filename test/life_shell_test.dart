import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/heart/heart_shell.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/theme/app_theme.dart';

/// 하트 모드 껍데기를 일반 폰 크기(360×740)에서 그려 본다.
void main() {
  Future<AppDatabase> pumpHeart(WidgetTester tester, String owner, {bool dark = false}) async {
    tester.view.physicalSize = const ui.Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'deviceOwner': owner});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(
        ChildrenCompanion.insert(id: 'k', name: '첫째', heartEnabled: const Value(true)));
    await HeartService(db).praise('k', message: '잘했어', hearts: 7, by: '엄마');
    final child = (await db.allChildrenRaw()).single;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: dark ? ThemeData.dark() : buildLightTheme(),
        home: HeartShell(child: child),
      ),
    ));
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

  testWidgets('부모: 칭찬하기 / 할 일 관리 / 가족회의', (tester) async {
    await pumpHeart(tester, '엄마');
    for (final t in ['칭찬하기', '할 일 관리', '가족회의']) {
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(t)),
          findsOneWidget,
          reason: t);
    }
    expect(find.text('하트 가게'), findsNothing);
    await finish(tester);
  });

  testWidgets('폰이 다크모드여도 하트 모드는 밝은 화면', (tester) async {
    await pumpHeart(tester, '엄마', dark: true);
    expect(Theme.of(tester.element(find.byType(ModeSwitch))).brightness, Brightness.light);
    await finish(tester);
  });
}
