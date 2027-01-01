import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/schedule_sample.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/schedule_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/screens/time_screen.dart';
import 'package:son_allowance_app/theme/app_theme.dart';
import 'package:son_allowance_app/timetable/app/providers.dart' show clockProvider;
import 'package:son_allowance_app/timetable/data/paste_writer.dart';
import 'package:son_allowance_app/timetable/domain/models.dart' hide Child;
import 'package:son_allowance_app/timetable/domain/models.dart' as tt show Child;
import 'package:son_allowance_app/timetable/domain/timetable_text.dart';
import 'package:son_allowance_app/timetable/features/entry_detail_screen.dart';

class _Memory implements ScheduleStore {
  final docs = {
    for (final MapEntry(:key, :value) in sampleSchedule.entries)
      key: {for (final d in value) d['id'] as String: d},
  };
  int schema = 3;

  @override
  Future<int> schemaVersion() async => schema;
  @override
  Future<Map<String, Map<String, dynamic>>> read(String c) async => docs[c] ?? const {};
  @override
  Future<void> merge(String c, String id, Map<String, dynamic> fields) async =>
      ((docs[c] ??= {})[id] = {...?docs[c]![id], ...fields, 'id': id});
  @override
  Future<void> remove(String c, String id) async => docs[c]?.remove(id);
}

class _FixedToday extends TodayNotifier {
  @override
  DateTime build() => DateTime(2026, 9, 9); // 수요일
}

/// Time 모드. 그림으로 보기: SHOT_DIR=<폴더> flutter test test/time_screen_test.dart (글꼴 때문에 실패로 표시된다)
void main() {
  final shotDir = Platform.environment['SHOT_DIR'];

  setUpAll(() async {
    await initializeDateFormatting('ko_KR');
    if (shotDir == null) return;
    for (final v in ['regular', '500', '600', '700', '800', '900']) {
      for (final family in ['NotoSansKR_$v', 'Poppins_$v', 'Poppins_300']) {
        final font = FontLoader(family);
        final bytes = File('C:/Windows/Fonts/NotoSansKR-Medium.ttf').readAsBytesSync();
        font.addFont(Future.value(ByteData.sublistView(bytes)));
        await font.load();
      }
    }
    await (FontLoader(
      'LifeLogo',
    )..addFont(rootBundle.load('assets/fonts/LifeLogo-Black.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shotDir == null) return;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(tester);
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
    await tester.runAsync(() async {
      final png = await (await box.toImage(
        pixelRatio: 2,
      )).toByteData(format: ui.ImageByteFormat.png);
      File('$shotDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> open(
    WidgetTester tester, {
    String owner = AppSettings.childRole,
    String? code = 'ABC234',
    bool dark = false,
    bool fail = false,
    _Memory? store,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    const bars = FakeViewPadding(top: 24, bottom: 24);
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'deviceOwner': owner, 'scheduleCode': ?code});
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
          todayProvider.overrideWith(_FixedToday.new),
          clockProvider.overrideWith((_) => Stream.value(DateTime(2026, 9, 9, 14, 30))),
          scheduleLookupProvider.overrideWithValue((c) async => c == 'ABC234'),
          if (store != null) scheduleStoreProvider.overrideWithValue(store),
          scheduleDocsProvider.overrideWith(
            (ref, name) => fail ? Stream.error('끊김') : Stream.value(sampleSchedule[name]!),
          ),
        ],
        child: RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: dark ? buildDarkTheme() : buildLightTheme(),
            home: LifeShell(child: child),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> toTime(WidgetTester tester) async {
    await tester.tap(find.byType(ModeSwitch).first);
    await settle(tester);
    await shot(tester, 'menu');
    await tester.tap(find.bySemanticsLabel('Time'));
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  final time = find.byType(TimeScreen);
  Finder inTime(String t) => find.descendant(of: time, matching: find.textContaining(t));
  AppMode mode(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LifeShell))).read(appModeProvider);

  testWidgets('Time: 오늘과 시간표가 나오고, 일정을 누르면 자세히 보인다', (tester) async {
    await open(tester);
    await toTime(tester);
    expect(mode(tester), AppMode.time);
    expect(inTime('학교 5교시'), findsWidgets);
    expect(inTime('다음'), findsWidgets); // 2시 30분이니 피아노가 다음
    expect(inTime('💬 1'), findsOneWidget);
    await shot(tester, 'today');

    await tester.ensureVisible(inTime('📚 피아노').last);
    await settle(tester);
    await tester.tap(inTime('📚 피아노').last);
    await settle(tester);
    expect(find.byType(EntryDetailScreen), findsOneWidget);
    expect(find.text('오늘은 10분 늦게 끝나요'), findsOneWidget);
    // 보기만 한다: 편집도 댓글 쓰기도 없다.
    expect(find.text('편집'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    await shot(tester, 'detail');
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tester.tap(find.byIcon(Icons.calendar_view_week_rounded));
    await settle(tester);
    expect(inTime('3학년 2학기'), findsWidgets);
    expect(inTime('추가'), findsNothing);
    await shot(tester, 'week');
    await tester.tap(inTime('함께').last);
    await settle(tester);
    expect(inTime('함께 보기 · 아이 2명'), findsOneWidget);
    await shot(tester, 'both');

    // 뒤로: 시간표 → 오늘 → Heart
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(mode(tester), AppMode.time);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(mode(tester), AppMode.heart);
    await tester.tap(find.text('📅 9월 9일 ›'));
    await settle(tester);
    expect(mode(tester), AppMode.time);
    await finish(tester);
  });

  testWidgets('Time: 어두운 화면에서도 나온다', (tester) async {
    await open(tester, dark: true, owner: '아빠');
    await toTime(tester);
    await shot(tester, 'dark');
    await tester.tap(find.byIcon(Icons.calendar_view_week_rounded));
    await settle(tester);
    await shot(tester, 'dark_week');
    await finish(tester);
  });

  testWidgets('Time: 처음에는 가족 코드를 넣는다. 없는 코드는 알려 준다', (tester) async {
    await open(tester, code: null);
    expect(find.text('📅 9월 9일 ›'), findsNothing);
    await toTime(tester);
    final field = find.descendant(of: time, matching: find.byType(TextField));
    await tester.enterText(field, 'zzzzzz');
    await settle(tester);
    await tester.tap(find.text('연결하기'));
    await settle(tester);
    expect(find.textContaining('그런 가족 코드가 없어요'), findsOneWidget);
    await shot(tester, 'connect');
    await tester.enterText(field, 'abc234');
    await settle(tester);
    await tester.tap(find.text('연결하기'));
    await settle(tester);
    expect(inTime('학교 5교시'), findsWidgets);
    await finish(tester);
  });

  testWidgets('Time: 못 불러오면 일정이 없다고 하지 않고 까닭을 알린다', (tester) async {
    await open(tester, fail: true);
    await toTime(tester);
    expect(inTime('불러오지 못했어요'), findsOneWidget);
    expect(inTime('아직 아이가 없어요'), findsNothing);
    await finish(tester);
  });

  testWidgets('Time: 부모는 클로드가 짠 시간표를 붙여넣고, 아이 폰에는 단추가 없다', (tester) async {
    var clip = '';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      c,
    ) async {
      if (c.method == 'Clipboard.getData') return {'text': clip};
      if (c.method == 'Clipboard.setData') clip = (c.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await open(tester);
    await toTime(tester);
    await tester.tap(find.byIcon(Icons.calendar_view_week_rounded));
    await settle(tester);
    expect(find.byTooltip('시간표 붙여넣기'), findsNothing);
    await finish(tester);

    final store = _Memory();
    await open(tester, owner: '아빠', store: store);
    await toTime(tester);
    await tester.tap(find.byIcon(Icons.calendar_view_week_rounded));
    await settle(tester);
    await shot(tester, 'paste_button');
    await tester.tap(find.byTooltip('시간표 붙여넣기'));
    await settle(tester);
    await shot(tester, 'paste_empty');
    await tester.tap(find.text('클로드에게 줄 글 복사'));
    await settle(tester);
    // 월·금 피아노를 30분 늦추고, 수요일 것을 빼고, 토요일 수영을 넣는다.
    expect(clip, contains('월수금 | 15:00-16:00 | 학원 | 피아노 | 음악 학원'));
    clip = clip.replaceAll(
      '월수금 | 15:00-16:00 | 학원 | 피아노 | 음악 학원',
      '월금 | 15:30-16:30 | 학원 | 피아노 | 음악 학원\n토 | 14:00-15:00 | 활동 | 수영 | 체육관',
    );
    await tester.tap(find.text('복사한 글 붙여넣기'));
    await settle(tester);
    expect(find.text('추가 1 · 변경 2 · 삭제 1'), findsOneWidget);
    await shot(tester, 'paste_preview');
    await tester.tap(find.text('이대로 넣기'));
    await settle(tester);
    expect(find.text('시간표에 넣었어요'), findsOneWidget);
    final v = TimetableVersion.fromJson(store.docs['versions']!['v0']!);
    expect(v.entries.where((e) => e.title == '피아노').map((e) => (e.id, e.start)).toSet(), {
      ('e0-1-900', 930),
      ('e0-5-900', 930),
    });
    expect(v.name, '3학년 2학기');
    final r = Revision.fromJson(store.docs['revisions']!.values.single);
    expect(
      (r.by, r.summary, r.entries.length),
      ('아빠', '붙여넣기: 추가 1 · 변경 2 · 삭제 1', v.entries.length),
    );
    // 둘째는 바뀐 게 없으니 쓰지 않는다.
    expect(store.docs['versions']!['v1'], sampleSchedule['versions']![1]);
    await finish(tester);
  });

  testWidgets('Time: 평일에 주말 일정이 숨으면 알려 주고, 누르면 보인다', (tester) async {
    await open(tester);
    await toTime(tester);
    await tester.tap(find.byIcon(Icons.calendar_view_week_rounded));
    await settle(tester);
    expect(find.text('도서관'), findsNothing);
    expect(find.text('토 10:00 도서관'), findsOneWidget);
    await shot(tester, 'weekend_notice');
    await tester.tap(find.text('주말 일정 1개가 숨어 있어요'));
    await settle(tester);
    expect(find.text('도서관'), findsOneWidget);
    await shot(tester, 'weekend_open');
    await finish(tester);
  });

  test('붙여넣기: 새 시간표를 만들고, 그 앱이 더 새 형식이면 쓰지 않는다', () async {
    final store = _Memory();
    final kid = tt.Child.fromJson(sampleSchedule['children']!.first);
    final t = parseTimetableText(
      '[가족시간표]\n아이: 첫째\n시간표: 4학년 1학기\n월 | 15:00-16:00 | 학원 | 피아노\n[끝]',
    ).single;
    final writer = PasteWriter(store, actorName: '엄마');
    store.schema = 4;
    await expectLater(
      writer.applyPaste(kid, t, versionName: t.versionName!, makeCurrent: true),
      throwsA(isA<PasteFormatError>()),
    );
    expect(store.docs['versions'], hasLength(2));
    store.schema = 3;
    await writer.applyPaste(kid, t, versionName: t.versionName!, makeCurrent: true);
    final made = TimetableVersion.fromJson(store.docs['versions']!.values.last);
    expect((made.name, made.entries.single.title), ('4학년 1학기', '피아노'));
    expect(made.entries.single.id, isNotEmpty);
    expect(store.docs['children']!['s0']!['currentVersionId'], made.id);
    expect(store.docs['children']!['s0']!['name'], '첫째');
  });
}
