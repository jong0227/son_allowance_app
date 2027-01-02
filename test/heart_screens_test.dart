import 'dart:io';
import 'dart:math' show Random;
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/playgrounds.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/heart_prompts.dart';
import 'package:son_allowance_app/data/stickers.dart';
import 'package:son_allowance_app/data/wish_ideas.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/providers/buddy_provider.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/news_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/services/family_news.dart';
import 'package:son_allowance_app/widgets/life_art.dart' show PixelIcon;
import 'package:son_allowance_app/screens/heart/story_book.dart';
import 'package:son_allowance_app/screens/heart/ask_screen.dart';
import 'package:son_allowance_app/screens/heart/week_pitch.dart';
import 'package:son_allowance_app/screens/heart/coupon_box.dart';
import 'package:son_allowance_app/screens/heart/buddy_screen.dart';
import 'package:son_allowance_app/screens/heart/heart_shell.dart';
import 'package:son_allowance_app/screens/heart/heart_widgets.dart';
import 'package:son_allowance_app/screens/heart/shop_screen.dart';
import 'package:son_allowance_app/screens/heart/sticker_screen.dart';
import 'package:son_allowance_app/screens/heart/story_screen.dart';
import 'package:son_allowance_app/screens/life_shell.dart' show LifeWordmark;
import 'package:son_allowance_app/screens/settings_screen.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/screens/heart/duel_arena.dart';
import 'package:son_allowance_app/screens/heart/duel_stage.dart';
import 'package:son_allowance_app/screens/heart/roulette_screen.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/services/key_box.dart';
import 'package:son_allowance_app/widgets/character_pop.dart';
import 'package:son_allowance_app/theme/app_theme.dart';

class _FixedMeeting extends MeetingTimeNotifier {
  _FixedMeeting(this.on);
  final bool on;
  @override
  bool build() => on;
}

class _FixedToday extends TodayNotifier {
  _FixedToday(this.day);
  final DateTime day;
  @override
  DateTime build() => day;
}

/// 늘 같은 칸이 나오는 룰렛
class _Always implements Random {
  _Always(this.value);
  final int value;
  @override
  int nextInt(int max) => value;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

/// 아이 '오늘'·'이야기', 부모 '칭찬하기'·'할 일·소원'를 일반 폰 크기(360×740)에서 써 본다.
///
/// 화면을 그림으로 보고 싶으면(윈도우): SHOT_DIR=<폴더> flutter test test/heart_screens_test.dart
/// (그림은 나오지만, 테스트가 인터넷 글꼴을 못 받아 실패로 표시된다. 결과는 SHOT_DIR 없이 볼 것)
/// 그 요일에 나오는 기본 할 일 수
int basicsOn(DateTime d) => d.weekday == 6 ? 5 : 6;
int startersOn(DateTime d) =>
    HeartService.starters.length -
    switch (d.weekday) {
      7 => 2,
      6 => 4,
      _ => 3,
    };

void main() {
  final shotDir = Platform.environment['SHOT_DIR'];

  setUpAll(() async {
    if (shotDir == null) return;
    // google_fonts가 쓰는 글꼴 이름에 윈도우의 같은 글꼴을 넣어 준다.
    for (final v in ['regular', '500', '600', '700', '800', '900']) {
      final font = FontLoader('NotoSansKR_$v');
      for (final w in ['Regular', 'Medium', 'Bold']) {
        final bytes = File('C:/Windows/Fonts/NotoSansKR-$w.ttf').readAsBytesSync();
        font.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await font.load();
    }
    final logo = FontLoader('LifeLogo')
      ..addFont(rootBundle.load('assets/fonts/LifeLogo-Black.ttf'));
    await logo.load();
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<HeartService> open(
    WidgetTester tester,
    String owner, {
    Future<void> Function(HeartService s)? seed,
    Size size = const Size(360, 740),
    DateTime? today,
    bool buddy = false,
    bool meeting = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    // 진짜 폰처럼 위 상태바와 아래 제스처 줄 자리를 뺀다.
    const bars = FakeViewPadding(top: 24, bottom: 24);
    tester.view.padding = bars;
    tester.view.viewPadding = bars;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'deviceOwner': owner});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(
      ChildrenCompanion.insert(id: 'k', name: '첫째', heartEnabled: const Value(true)),
    );
    final service = HeartService(db);
    await seed?.call(service);
    final child = (await db.allChildrenRaw()).single;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          if (buddy) buddyOnProvider.overrideWithValue(true),
          meetingTimeProvider.overrideWith(() => _FixedMeeting(meeting)),
          if (today != null) todayProvider.overrideWith(() => _FixedToday(today)),
        ],
        child: RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            home: HeartShell(child: child),
          ),
        ),
      ),
    );
    await settle(tester);
    return service;
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (shotDir == null) return;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(tester);
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
    await tester.runAsync(() async {
      final image = await box.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shotDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> finish(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(tester);
  }

  /// 이야기를 남기고, 새 스티커 창이 뜨면 닫는다.
  Future<void> leave(WidgetTester tester) async {
    await tester.tap(find.text('남기기'));
    await settle(tester);
    if (find.text('나중에 고를래').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('나중에 고를래'));
      await settle(tester);
      await tester.tap(find.text('나중에 고를래'));
      await settle(tester);
    }
  }

  ScrollPosition bodyScroll(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: find.byType(HeartBody), matching: find.byType(Scrollable)).first,
      )
      .position;

  Future<void> full(HeartService s) async {
    await s.addStarters('k', by: '엄마');
    await s.praise('k', message: '말 안 했는데 먼저 방을 정리했구나!', hearts: 7, power: 1, by: '엄마');
    await s.saveNote('k', kind: 'brag', message: '동생이 넘어져서 일으켜 줬어', power: 3, by: '아들');
    await s.saveActivity('k', type: 'english', body: 'Today I played soccer with my friends.');
  }

  testWidgets('시험용 앱: 예시 기록이 들어 있고, 맨 위 줄에서 아이·부모 화면을 오간다', (tester) async {
    tester.view.physicalSize = const Size(393, 850);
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
    final child = (await db.allChildrenRaw()).single;
    expect(await HeartService(db).balance(child.id), 22);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            navigatorKey: nav,
            builder: (_, c) => DemoFrame(navigator: nav, child: c!),
            home: HeartShell(child: child),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('새 칭찬 카드 1장'), findsOneWidget);
    await shot(tester, 'demo_child');

    // 따로 적은 일·그래프·이야기 책도 예시 기록으로 바로 볼 수 있다
    await tester.tap(find.text('먼저').first);
    await settle(tester);
    expect(find.text('게임하기 전에 방 정리 먼저 했어'), findsOneWidget);
    await shot(tester, 'z2_tab');
    await tab(tester, '내 기록');
    await tester.tap(find.text('지난주').first);
    await settle(tester);
    await shot(tester, 'z3_record');
    await tester.tap(find.text('이번 달').first);
    await settle(tester);
    await shot(tester, 'z4_month');
    await tab(tester, '이야기');
    await tester.ensureVisible(find.textContaining('개 모두 보기'));
    await settle(tester);
    await tester.tap(find.textContaining('개 모두 보기'));
    await settle(tester);
    expect(find.textContaining('이런 날도 있었어'), findsOneWidget);
    await shot(tester, 'z5_book');
    await tester.pageBack();
    await settle(tester);

    // 글을 쓰던 중에 바꿔도 바로 부모 화면으로 간다
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('영어 일기').first);
    await tester.tap(find.text('영어 일기').first);
    await settle(tester);
    expect(find.byType(StoryPage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.text('부모 화면'));
    await settle(tester);
    expect(find.byType(StoryPage), findsNothing);
    expect(find.text('칭찬 카드 쓰기'), findsOneWidget);
    await shot(tester, 'demo_parent');

    await tester.tap(find.text('아이 화면'));
    await settle(tester);
    expect(find.text('기본 할 일'), findsOneWidget);
    await tester.tap(find.text('처음으로'));
    await settle(tester);
    expect(find.text('처음으로 되돌릴까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await settle(tester);
    await finish(tester);
  });

  testWidgets('오늘: 다 채워져도 스크롤 없이 한 화면에 들어간다', (tester) async {
    await open(tester, AppSettings.childRole, seed: full);
    for (final t in [
      '오늘',
      '기본 할 일',
      '0 / ${basicsOn(DateTime.now())}',
      '방 정리하기',
      '20:30',
      '오늘의 도전 · 해 봤으면 체크',
      '오늘의 이야기 · 2개 남겼어',
      '사이',
      '내 돈 ›',
      '새 칭찬 카드 1장',
    ]) {
      expect(find.text(t), findsWidgets, reason: t);
    }
    expect(find.text('1개'), findsOneWidget); // 마음 헤아리기 자랑
    await shot(tester, '1_today');
    expect(bodyScroll(tester).maxScrollExtent, 0);
    await finish(tester);
  });

  testWidgets('오늘: 폰 길이가 달라도, 질문·도전이 긴 날에도 바닥까지 딱 맞는다', (tester) async {
    final days = [for (var i = 0; i < 400; i++) DateTime(2027, 1, 1 + i)];
    int length(DateTime d) =>
        pickOfDay(dailyQuestions, d).length + pickOfDay(dailyChallenges, d).$2.length;
    days.sort((a, b) => length(b).compareTo(length(a)));
    for (final (size, name) in const [
      (Size(360, 740), 's'),
      (Size(360, 780), 'm'),
      (Size(360, 820), 'l'),
      (Size(360, 880), 'flip'),
      (Size(411, 960), 'fold'),
      (Size(411, 1010), 'cover'),
    ]) {
      for (final day in [days.first, days.last]) {
        await open(tester, AppSettings.childRole, seed: full, size: size, today: day);
        await shot(tester, 'n_${name}_${day == days.first ? 'long' : 'short'}');
        expect(bodyScroll(tester).maxScrollExtent, 0, reason: '$size $day');
        final panel = find.ancestor(of: find.text('전체'), matching: find.byType(LifeCard)).last;
        final nav = tester.getTopLeft(find.byType(NavigationBar)).dy;
        expect(nav - tester.getBottomLeft(panel).dy, closeTo(12, 1), reason: '$size $day');
        await finish(tester);
      }
    }
  });

  testWidgets('기다리는 날: 아이가 생일을 넣고, 오늘 화면에 가까운 날이 나오고, 당일엔 축하한다', (tester) async {
    final s = await open(tester, AppSettings.childRole, today: DateTime(2026, 12, 23));
    expect(find.text('크리스마스'), findsOneWidget);
    await tester.tap(find.text('크리스마스'));
    await settle(tester);
    expect(find.text('2밤 자면 크리스마스'), findsOneWidget);
    expect(find.text('어린이날'), findsOneWidget);
    await shot(tester, 'd_list');

    await tester.tap(find.text('기다리는 날 추가'));
    await settle(tester);
    await tester.tap(find.text('내 생일'));
    await settle(tester);
    Future<void> pick(String hint, String value) async {
      await tester.tap(find.text(hint));
      await settle(tester);
      await tester.tap(find.text(value).last);
      await settle(tester);
    }

    await pick('월', '1월');
    await pick('일', '2일');
    expect(find.textContaining('10밤 자면 돼!'), findsOneWidget);
    await shot(tester, 'd_form');
    await tester.tap(find.text('추가'));
    await settle(tester);
    expect(find.text('D-10'), findsOneWidget);
    expect(await s.balance('k'), 0);

    // 보고 싶은 날을 고르면 오늘 화면에도 그날이 나온다. 다시 '가장 가까운 날'로 돌릴 수 있다.
    await tester.ensureVisible(find.text('내 생일'));
    await tester.tap(find.text('내 생일'));
    await settle(tester);
    expect(find.text('10밤 자면 내 생일'), findsOneWidget);
    await shot(tester, 'd_pick');
    await tester.pageBack();
    await settle(tester);
    expect(find.text('크리스마스'), findsNothing);
    await tester.tap(find.text('내 생일'));
    await settle(tester);
    await tester.tap(find.text('가장 가까운 날'));
    await settle(tester);
    expect(find.text('2밤 자면 크리스마스'), findsOneWidget);
    // 연필은 고치는 화면으로 간다.
    await tester.ensureVisible(find.byTooltip('내 생일 고치기'));
    await tester.tap(find.byTooltip('내 생일 고치기'));
    await settle(tester);
    expect(find.text('기다리는 날 고치기'), findsOneWidget);
    await finish(tester);

    await open(tester, AppSettings.childRole, today: DateTime(2026, 12, 25));
    expect(find.text('드디어 오늘!'), findsOneWidget);
    expect(find.text('크리스마스!'), findsOneWidget);
    await shot(tester, 'd_today');
    await finish(tester);
  });

  testWidgets('부모: 할 일이 하나도 없으면 빈 칸을 눌러 바로 넣으러 간다', (tester) async {
    Future<void> money(HeartService s) => s.db.upsertTransaction(
      TransactionEntriesCompanion.insert(
        id: 'm',
        childId: 'k',
        date: DateTime(2026, 1, 2),
        flow: 'income',
        category: '생일',
        amount: 1370264,
      ),
    );
    // 좁은 폰에서 잔액이 커도 하트와 돈이 붙거나 넘치지 않는다.
    await open(tester, '아빠', size: const Size(344, 740), seed: money);
    await tab(tester, '아이 기록');
    final gap =
        tester.getTopLeft(find.text('1,370,264원')).dx -
        tester.getTopRight(find.byType(HeartCount).first).dx;
    expect(gap, greaterThanOrEqualTo(24));
    await shot(tester, 'p_narrow');
    await finish(tester);

    await open(tester, '아빠', size: const Size(411, 960), seed: money);
    await tab(tester, '아이 기록');
    await tester.tap(find.text('스스로'));
    await settle(tester);
    await shot(tester, 'p_empty');
    await tester.tap(find.textContaining('정해 둔 할 일이 없어요'));
    await settle(tester);
    expect(find.text('기본 할 일을 넣고 시작할까요?'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('가족 소식 알림: 종류를 끄고 조용한 시간을 바꾼다', (tester) async {
    await open(tester, '아빠', size: const Size(411, 1500));
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    final c = ProviderScope.containerOf(nav.context);
    final child = (await c.read(databaseProvider).allChildrenRaw()).single;
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(child: child, group: SettingsGroup.display),
      ),
    );
    await settle(tester);
    expect(find.text('밤 9시 30분'), findsOneWidget);
    expect(find.text('아침 7시 30분'), findsOneWidget);
    expect(find.text('칭찬 카드와 하트'), findsNothing); // 아이 폰에만
    await shot(tester, 'news_parent');
    await tester.tap(find.text('새 이야기'));
    await settle(tester);
    expect(c.read(newsSettingsProvider).off, {NewsKind.story});
    await tester.tap(find.text('끄는 시각'));
    await settle(tester);
    await shot(tester, 'news_time');
    await tester.tap(find.text('확인'));
    await settle(tester);
    expect(c.read(newsSettingsProvider).quietFrom, 21 * 60 + 30);
    await tester.tap(find.text('밤에는 알리지 않기'));
    await settle(tester);
    expect(find.text('끄는 시각'), findsNothing);
    expect(NewsSettings.load(c.read(sharedPreferencesProvider)).quiet, isFalse);
    await finish(tester);
  });

  for (final (owner, size) in [
    ('아빠', const Size(411, 960)),
    ('아빠', const Size(344, 740)),
    (AppSettings.childRole, const Size(360, 740)),
  ]) {
    testWidgets('설정: 톱니바퀴로 열고 묶음마다 들어가 볼 수 있다 ($owner ${size.width})', (tester) async {
      await open(tester, owner, size: size);
      await tester.tap(find.byTooltip('설정 열기'));
      await settle(tester);
      final parent = owner == '아빠';
      final name = parent ? 'dad${size.width.toInt()}' : 'kid';
      expect(find.text('자주 쓰는 설정'), findsOneWidget);
      await shot(tester, 'set_$name');
      for (final g in SettingsGroup.values) {
        final row = find.widgetWithText(ListTile, g.title);
        if (!parent && g.parentOnly) {
          expect(row, findsNothing, reason: g.title);
          continue;
        }
        await tester.scrollUntilVisible(row, 120, scrollable: find.byType(Scrollable).last);
        await settle(tester);
        await tester.tap(row);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: g.title);
        expect(find.widgetWithText(AppBar, g.title), findsOneWidget);
        await shot(tester, 'set_${name}_${g.name}');
        // 끝까지 내려 봐도 넘치는 곳이 없어야 한다.
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -1500));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: g.title);
        await tester.pageBack();
        await settle(tester);
      }
      await finish(tester);
    });
  }

  testWidgets('쓰던 가족에게는 새 기본 할 일을 부모에게 물어보고, 답하면 사라진다', (tester) async {
    final s = await open(
      tester,
      '엄마',
      seed: (s) async {
        await s.addStarters('k', by: '엄마');
        await (s.db.delete(s.db.heartTasks)..where((t) => t.id.equals('ht_k_s11'))).go();
      },
    );
    await tab(tester, '할 일·소원');
    expect(find.text('새 기본 할 일'), findsOneWidget);
    await shot(tester, 'd_offer');
    await tester.tap(find.text('넣기'));
    await settle(tester);
    expect(find.text('새 기본 할 일'), findsNothing);
    expect(await s.tasksFor('k', DateTime.now()), hasLength(startersOn(DateTime.now())));
    await tester.tap(find.text('디데이'));
    await settle(tester);
    expect(find.text('기다리는 날 추가'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('여섯 가지 힘: 처음엔 전체 통계, 탭을 누르면 그 자리에서 바뀌고 체크된다', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: full, size: const Size(411, 960));
    expect(find.text('0/4'), findsOneWidget);
    expect(find.text('마음 헤아리기'), findsOneWidget);
    await tester.tap(find.text('스스로').first);
    await settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.text('밥 스스로 먹기'));
    await settle(tester);
    await shot(tester, 'n_self');
    await tester.tap(find.text('전체'));
    await settle(tester);
    expect(find.text('1/4'), findsOneWidget);
    expect(await s.balance('k'), 7);
    await finish(tester);
  });

  testWidgets('부모가 마음 힘에 넣은 일도 체크하고, 어땠는지 이야기로 남긴다', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await full(s);
        await s.saveTask('k', title: '동생 숙제 도와주기', power: 6, by: '엄마');
      },
      size: const Size(411, 960),
    );
    await tester.tap(find.text('사이'));
    await settle(tester);
    expect(find.text('동생 숙제 도와주기'), findsOneWidget);
    await shot(tester, 'n_try');
    await tester.tap(find.text('동생 숙제 도와주기'));
    await settle(tester);
    expect(find.text('해냈구나! 체크해 뒀어'), findsOneWidget);
    await shot(tester, 'n_ask');
    await tester.tap(find.text('이야기 쓰기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '같이 풀었어');
    await settle(tester);
    await leave(tester);
    expect(
      (await s.db.select(s.db.heartChecks).get()).where((c) => c.deletedAt == null),
      hasLength(1),
    );
    expect(
      (await s.db.select(s.db.heartNotes).get()).where((n) => n.message.startsWith('같이 풀었어')),
      hasLength(1),
    );
    await finish(tester);
  });

  testWidgets('오늘의 이야기: 눌러서 바로 답하고, 다른 이야기도 바로 쓴다', (tester) async {
    await open(tester, AppSettings.childRole, size: const Size(411, 960));
    await tester.tap(find.text('답하기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '축구할 때 웃었어');
    await settle(tester);
    await leave(tester);
    expect(find.text('오늘의 이야기 · 1개 남겼어'), findsOneWidget);
    await shot(tester, 'n_answered');
    await tester.tap(find.text('독서 기록'));
    await settle(tester);
    expect(find.byType(StoryPage), findsOneWidget);
    await finish(tester);
  });

  testWidgets('스티커: 이야기를 남길 때마다 새것이 열리고, 하루 세 개까지, 고치면 안 준다', (tester) async {
    Future<void> write(String text) async {
      await tester.tap(find.text('자랑하기'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), text);
      await settle(tester);
      await tester.tap(find.text('남기기'));
      await settle(tester);
    }

    final s = await open(tester, AppSettings.childRole, size: const Size(411, 960));
    await tab(tester, '이야기');
    expect(find.text('0개 모았어'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await write('이야기 $i');
      await tester.tap(find.text('숲속 친구들'));
      for (var k = 0; k < 4; k++) {
        await settle(tester);
      }
      expect(find.text('새 스티커가 왔어!'), findsOneWidget);
      expect(find.text('숲속 친구들 ${i + 1} / 12'), findsOneWidget);
      if (i == 2) await shot(tester, 'k_new');
      await tester.tap(find.text('좋아!'));
      await settle(tester);
    }
    await write('이야기 3');
    expect(find.text('어느 세트에서 받을까?'), findsNothing);
    expect(find.text('3개 모았어'), findsOneWidget);
    expect(await s.balance('k'), 0);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    await shot(tester, 'k_story');
    await tester.tap(find.text('이야기 0'));
    await settle(tester);
    await tester.tap(find.text('고치기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '고친 이야기');
    await settle(tester);
    await tester.tap(find.text('고치기'));
    await settle(tester);
    expect(find.text('어느 세트에서 받을까?'), findsNothing);
    expect(find.text('고친 이야기'), findsOneWidget); // 읽던 화면으로 돌아온다
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('스티커 도감'));
    await settle(tester);
    expect(find.text('오늘 스티커는 다 모았어. 내일 또 만나자!'), findsOneWidget);
    expect(find.text('3 / 12'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('점검표: 칸을 누르면 오늘 화면의 그날 그 할 일로 간다', (tester) async {
    final now = DateTime.now();
    final wed = DateTime(now.year, now.month, now.day - now.weekday + 1 - 7 + 2);
    final mon = DateTime(wed.year, wed.month, wed.day - 2);
    await open(
      tester,
      AppSettings.childRole,
      today: wed,
      seed: (s) async {
        for (var i = 1; i <= 6; i++) {
          await s.saveTask(
            'k',
            title: '할일$i',
            by: '엄마',
            now: DateTime(mon.year, mon.month, mon.day - 3),
          );
        }
      },
    );
    await tab(tester, '내 기록');
    // 여섯째 할 일은 오늘 화면의 네 칸에 원래 안 보인다
    await tester.ensureVisible(find.text('칸을 누르면 그날 할 일로 가'));
    await settle(tester);
    await shot(tester, 't_table');
    final name = tester.getRect(find.text('할일6'));
    final monday = tester.getCenter(find.text('월').last).dx;
    await tester.tapAt(Offset(monday, name.center.dy));
    await settle(tester);
    expect(find.text('월요일'), findsOneWidget);
    final focused = find.byKey(const Key('focusedTask'));
    expect(find.descendant(of: focused, matching: find.text('할일6')), findsOneWidget);
    await shot(tester, 't_focus');
    // 다시 들어오면 평소의 오늘이다
    await tab(tester, '내 기록');
    await tab(tester, '오늘');
    expect(focused, findsNothing);
    expect(find.text('월요일'), findsNothing);
    // 이름을 누르면 오늘의 그 할 일
    await tab(tester, '내 기록');
    await tester.ensureVisible(find.text('할일2'));
    await settle(tester);
    await tester.tap(find.text('할일2'));
    await settle(tester);
    expect(find.descendant(of: focused, matching: find.text('할일2')), findsOneWidget);
    expect(find.text('월요일'), findsNothing);
    await tester.tap(find.text('할일2'));
    await settle(tester);
    expect(focused, findsNothing);
    await finish(tester);
  });

  testWidgets('등급 스티커: 용돈을 모으면 열리고, 써도 남고, 축하는 한 번만', (tester) async {
    await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await s.db.seedTiersIfEmpty();
        Future<void> tx(String id, String flow, String category, int amount, int day) =>
            s.db.upsertTransaction(
              TransactionEntriesCompanion.insert(
                id: id,
                childId: 'k',
                date: DateTime(2026, 9, day),
                flow: flow,
                category: category,
                amount: amount,
              ),
            );
        await tx('a', 'income', AppDatabase.kRegularAllowance, 41000, 1);
        await tx('b', 'expense', '간식', 20000, 2);
      },
    );
    await tab(tester, '이야기');
    expect(find.text('새 등급 스티커가 왔어! 눌러 봐'), findsOneWidget);
    expect(find.text('4 / 31'), findsOneWidget);
    await shot(tester, 't_story');
    await tester.tap(find.text('스티커 도감'));
    await settle(tester);
    expect(find.text('등급 스티커 4장이 왔어!'), findsOneWidget);
    await shot(tester, 't_cheer');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.textContaining('다음은 유리, 24,000점 더!'), findsOneWidget);
    await tester.ensureVisible(find.text('저축 등급'));
    await settle(tester);
    await tester.drag(find.byType(HeartBody).last, const Offset(0, -700));
    await settle(tester);
    await shot(tester, 't_tiers');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('저축 등급 스티커'), findsOneWidget);
    await tester.tap(find.text('스티커 도감'));
    await settle(tester);
    expect(find.textContaining('왔어!'), findsNothing);
    await finish(tester);
  });

  testWidgets('스티커: 세트를 고르면 그 안에서 하나가 나오고, 다 채우면 금빛이 시작된다', (tester) async {
    for (final before in [11, 20, stickerCountOnce]) {
      final s = await open(
        tester,
        AppSettings.childRole,
        size: const Size(411, 960),
        seed: (s) async {
          for (var i = 0; i < before; i++) {
            final at = DateTime.now().subtract(Duration(days: i + 1));
            await s.saveNote('k', kind: 'brag', message: '$i', by: '아들', now: at);
          }
        },
      );
      await tab(tester, '이야기');
      await tester.tap(find.text('자랑하기').first);
      await settle(tester);
      await tester.enterText(find.byType(TextField), '또 해냈어');
      await settle(tester);
      await tester.tap(find.text('남기기'));
      await settle(tester);
      expect(find.text('어느 세트에서 받을까?'), findsOneWidget);
      await shot(tester, 'k_sets$before');
      // 20장: 바다 여행을 모으는 중에 고대 이집트로 갈아탄다.
      final set = stickerPages[before == 20 ? 6 : 0];
      await tester.ensureVisible(find.text(set.title));
      await settle(tester);
      await tester.tap(find.text(set.title));
      await settle(tester);
      if (before == 20) await shot(tester, 'k_reel');
      expect(find.text('두구두구…'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await settle(tester);
      }
      expect(
        find.text(switch (before) {
          11 => '숲속 친구들 다 모았어!',
          20 => '새 스티커가 왔어!',
          _ => '금빛 스티커가 왔어!',
        }),
        findsOneWidget,
      );
      final got = (await s.db.select(s.db.heartNotes).get()).singleWhere(
        (n) => n.kind == 'sticker',
      );
      expect(set.stickers.map((x) => x.id), contains(got.message.replaceAll('*', '')));
      expect(got.message.endsWith('*'), before == stickerCountOnce);
      await shot(tester, 'k_cheer$before');
      await tester.ensureVisible(find.text('좋아!'));
      await settle(tester);
      await tester.tap(find.text('좋아!'));
      await settle(tester);
      expect(find.text('${before + 1}개 모았어'), findsOneWidget);
      await tester.tap(find.text('스티커 도감'));
      await settle(tester);
      await shot(tester, 'k_album$before');
      if (before == stickerCountOnce) {
        for (final name in ['블랙홀', '뫼비우스 띠', '칼슘', '호루스의 눈', '물고기']) {
          await tester.scrollUntilVisible(find.text(name).last, 300);
          await tester.ensureVisible(find.text(name).last);
          await settle(tester);
          await tester.tap(find.text(name).last);
          await settle(tester);
          final id = [
            for (final p in stickerPages.skip(3)) ...p.stickers,
          ].firstWhere((s) => s.name == name).id;
          expect(find.text(stickerFacts[id]!), findsOneWidget);
          await tester.tap(find.text('닫기'));
          await settle(tester);
        }
      }
      await finish(tester);
    }
  });

  testWidgets('스티커: 나중에 고르면 이야기 탭에서 받는다', (tester) async {
    await open(tester, AppSettings.childRole, size: const Size(411, 960));
    await tab(tester, '이야기');
    await tester.tap(find.text('자랑하기').first);
    await settle(tester);
    await tester.enterText(find.byType(TextField), '해냈어');
    await settle(tester);
    await leave(tester);
    await tester.ensureVisible(find.text('스티커 받기 (1장)'));
    await settle(tester);
    await shot(tester, 'k_later');
    await tester.tap(find.text('스티커 받기 (1장)'));
    await settle(tester);
    expect(find.text('어느 세트에서 받을까?'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('쿠폰 합치기: 같은 두 장이 다음 단계가 되고, 마지막은 히든 쿠폰', (tester) async {
    Future<void> gift(HeartService s, String id, String title) => s.db
        .into(s.db.wishOrders)
        .insert(
          WishOrdersCompanion.insert(
            id: id,
            childId: 'k',
            wishId: HeartService.spinGift,
            titleAtOrder: title,
            priceAtOrder: 0,
            requestedAt: Value(DateTime.now()),
          ),
        );
    final s = await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await full(s);
        await gift(s, 'a', '아빠 코스터 4단계 1회권');
        await gift(s, 'b', '아빠 코스터 4단계 1회권');
        await gift(s, 'c', '간식 하나 고르기');
        await gift(s, 'd', '간식 하나 고르기');
        await gift(s, 'e', '댄스타임 10분');
      },
    );
    await tab(tester, '하트 가게');
    await tester.tap(find.text('내 쿠폰함 5'));
    await settle(tester);
    expect(find.text('합치기'), findsNWidgets(2));
    await shot(tester, 'cm_box');
    await tester.tap(find.text('합치기').first);
    await settle(tester);
    await shot(tester, 'cm_ask');
    await tester.tap(find.text('합치기!'));
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 3; i++) {
      await settle(tester);
    }
    expect(find.text('히든 쿠폰이 나타났어!'), findsOneWidget);
    await shot(tester, 'cm_hidden');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.bySemanticsLabel(RegExp('히든 아빠 코스터 집 전체 놀이공원 모드')), findsWidgets);
    await shot(tester, 'cm_after');
    final rows = await s.db.select(s.db.wishOrders).get();
    expect(rows.where((o) => o.status == 'merged').map((o) => o.id), ['a', 'b']);
    await finish(tester);

    await open(
      tester,
      '아빠',
      seed: (s) async {
        await full(s);
        await gift(s, 'a', '히든 아빠 코스터 집 전체 놀이공원 모드');
        await gift(s, 'b', '모험 놀이 아빠 바닷속 보물 왕국 탐험권');
        await gift(s, 'c', '간식 하나 고르기');
        await gift(s, 'd', '간식 하나 고르기');
      },
    );
    await tester.tap(find.text('쿠폰함 4'));
    await settle(tester);
    expect(find.text('합치기'), findsNothing); // 합치는 것은 아이만
    await shot(tester, 'cm_parent');
    await finish(tester);
  });

  testWidgets('쿠폰함: 초기화는 아이가 바로 쓰고, 등급 보상은 부탁하고, 다른 두 장은 섞는다', (tester) async {
    Future<void> fill(HeartService s) async {
      await full(s);
      await s.addSpinStarters(by: '엄마');
      for (final (id, title) in [
        ('a', '이번 주 뽑기 초기화'),
        ('b', '히든 이번 주 자유 뽑기'),
        ('tc_k_x', '치킨 or 피자'),
        ('c', '간식 세 개 고르기'),
        ('d', '댄스타임 20분'),
      ]) {
        await s.db
            .into(s.db.wishOrders)
            .insert(
              WishOrdersCompanion.insert(
                id: id,
                childId: 'k',
                wishId: HeartService.spinGift,
                titleAtOrder: title,
                priceAtOrder: 0,
                requestedAt: Value(DateTime.now()),
              ),
            );
      }
    }

    const size = Size(411, 1000);
    final s = await open(tester, AppSettings.childRole, size: size, seed: fill);
    Future<WishOrder> row(String id) async =>
        (await s.db.select(s.db.wishOrders).get()).firstWhere((o) => o.id == id);
    await tab(tester, '하트 가게');
    await tester.tap(find.text('내 쿠폰함 5'));
    await settle(tester);
    await shot(tester, 'cb_child');
    expect(find.textContaining('용돈 저축 등급 보상'), findsOneWidget);

    await tester.tap(find.text('섞으러 가기'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('간식 세 개 고르기')));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('댄스타임 20분')));
    await settle(tester);
    await shot(tester, 'cb_pick');
    await tester.tap(find.text('다 골랐어'));
    await settle(tester);
    await shot(tester, 'cb_mix');
    await tester.tap(find.text('섞기!'));
    for (var i = 0; i < 4; i++) {
      await settle(tester);
    }
    expect(find.text('새 쿠폰이 나왔어!'), findsOneWidget);
    await shot(tester, 'cb_new');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect((await row('c')).status, 'merged');

    // 히든 초기화를 쓰면 뽑기권이 네 장 생긴다.
    await tester.ensureVisible(find.text('지금 쓰기').last);
    await settle(tester);
    final hidden = find.descendant(
      of: find.ancestor(
        of: find.bySemanticsLabel('히든 이번 주 자유 뽑기'),
        matching: find.byType(GiftCard),
      ),
      matching: find.text('지금 쓰기'),
    );
    await tester.tap(hidden);
    await settle(tester);
    await shot(tester, 'cb_reset');
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('지금 쓰기')));
    await settle(tester);
    expect((await row('b')).status, 'done');
    final notes = await s.db.select(s.db.heartNotes).get();
    expect(notes.where((n) => n.kind == 'ticket'), hasLength(4));
    await finish(tester);

    await open(tester, '아빠', size: size, seed: fill);
    await tester.tap(find.text('쿠폰함 5'));
    await settle(tester);
    expect(find.text('섞으러 가기'), findsNothing);
    expect(find.text('지금 쓰기'), findsNothing);
    await shot(tester, 'cb_parent');
    await tester.tap(find.text('이미 줬어요'));
    await settle(tester);
    expect(find.text('이미 준 보상인가요?'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('하트 가게: 뽑기권을 사면 바로 쓸 수 있고 내역에 남는다', (tester) async {
    Future<void> fill(HeartService s) async {
      await s.addWishStarters(by: '엄마');
      await s.addSpinStarters(by: '엄마');
      await s.praise('k', message: '잘했어', hearts: 45, by: '엄마');
    }

    final s = await open(tester, AppSettings.childRole, size: const Size(320, 740), seed: fill);
    await tab(tester, '하트 가게');
    await shot(tester, 'buy_shop');
    await tester.tap(find.text('5장'));
    await settle(tester);
    expect(find.text('하트 5개를 더 모으면 살 수 있어'), findsOneWidget);
    await tester.tap(find.text('3장'));
    await settle(tester);
    expect(find.textContaining('하트 40개를 쓰고 5개가 남아'), findsOneWidget);
    await shot(tester, 'buy_ask');
    await tester.tap(find.text('살래'));
    await settle(tester);
    expect(await s.balance('k'), 5);
    expect(find.textContaining('뽑기권 3장 · '), findsOneWidget); // 하트 게임 칸
    await shot(tester, 'buy_done');
    await tester.tap(find.text('하트 내역'));
    await settle(tester);
    expect(find.textContaining('하트로 삼'), findsOneWidget);
    expect(find.text('-40'), findsOneWidget);
    await finish(tester);

    await open(tester, '아빠', seed: fill);
    await tab(tester, '아이 기록');
    await tester.tap(find.text('하트 가게'));
    await settle(tester);
    await tester.tap(find.text('1장'));
    await settle(tester);
    expect(find.text('살래'), findsNothing); // 부모는 보기만 한다
    await finish(tester);
  });

  testWidgets('룰렛: 부모가 켜면 아이가 돌리고, 결과가 가게나 기다리는 중에 남는다', (tester) async {
    final s = await open(tester, '엄마', size: const Size(411, 960));
    await tab(tester, '할 일·소원');
    await tester.tap(find.text('소원'));
    await settle(tester);
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    await tester.tap(find.text('기본 선물 7개로 켜기'));
    await settle(tester);
    expect(find.text('선물 7개'), findsOneWidget);
    await shot(tester, 'r_manage');
    expect(await s.db.select(s.db.wishes).get(), hasLength(7));
    await finish(tester);

    final c = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await s.addWishStarters(by: '엄마');
        await s.addSpinStarters(by: '엄마');
        await s.praise('k', message: '잘했어', hearts: 30, by: '엄마');
      },
    );
    await tab(tester, '하트 가게');
    expect(find.text('간식 하나 고르기'), findsNothing); // 선물은 소원 목록에 섞이지 않는다
    await shot(tester, 'r_shop');
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    await shot(tester, 'g_hub');
    await tester.tap(find.text('하트 룰렛'));
    await settle(tester);
    await shot(tester, 'r_wheel');
    await tester.tap(find.text('돌리기'));
    await settle(tester);
    expect(find.text('두근두근…'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await settle(tester);
    }
    expect(find.text('하트 룰렛에서 나왔어!'), findsOneWidget);
    await shot(tester, 'r_result');
    final order = (await c.db.select(c.db.wishOrders).get()).single;
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text(keepWords(order.titleAtOrder))),
      findsOneWidget,
    );
    expect(await c.balance('k'), 30); // 하트를 쓰지 않는다
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.text('이번 주 1번 남았어'), findsOneWidget);
    await c.earnTicket('k', 'math.play.nines', by: '아들');
    await settle(tester);
    expect(find.text('이번 주 1번 + 뽑기권 1장 남았어'), findsOneWidget);
    await shot(tester, 'r_after');
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('뽑기권 1장'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await shot(tester, 'g_ticket');
    await finish(tester);
  });

  for (final (title, pick, go) in [
    ('구슬 오래 버티기', null, '구슬 떨어뜨리기'),
    ('사다리 타기', '2', '출발하기'),
    ('선물 낚시', null, '낚싯줄 내리기'),
    ('선물 상자', '3', '상자 열기'),
    ('친구들 대결', null, '대결 시작!'),
    ('보물 광산', null, '광산 들어가기!'),
  ]) {
    testWidgets('하트 게임 $title: 저장된 선물이 그대로 나온다', (tester) async {
      final s = await open(
        tester,
        AppSettings.childRole,
        size: const Size(411, 960),
        seed: (s) async {
          await s.addSpinStarters(by: '엄마');
          await s.praise('k', message: '잘했어', hearts: 30, by: '엄마');
        },
      );
      await tab(tester, '하트 가게');
      await tester.tap(find.text('하트 게임'));
      await settle(tester);
      await tester.ensureVisible(find.text(title));
      await settle(tester);
      await tester.tap(find.text(title));
      await settle(tester);
      if (pick != null) {
        expect(find.text(go), findsNothing); // 먼저 골라야 한다
        await tester.tap(find.text(pick).first);
        await settle(tester);
      }
      await shot(tester, '${title}_1');
      await tester.tap(find.text(go));
      await settle(tester);
      expect(find.text('두근두근…'), findsOneWidget);
      for (var i = 0; i < 60 && find.byType(Dialog).evaluate().isEmpty; i++) {
        await settle(tester);
        if (const {1, 2, 3, 6, 12, 22, 26}.contains(i)) await shot(tester, '${title}_run$i');
      }
      expect(find.text('$title에서 나왔어!'), findsOneWidget);
      final order = (await s.db.select(s.db.wishOrders).get()).single;
      expect(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text(keepWords(order.titleAtOrder)),
        ),
        findsOneWidget,
      );
      expect(await s.balance('k'), 30);
      await tester.tap(find.text('좋아!'));
      await settle(tester);
      expect(find.text('이번 주 1번 남았어'), findsOneWidget);
      // 같은 게임은 다른 게임을 다 할 때까지 잠긴다.
      expect(find.text('이제 다른 게임을 해 봐'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      expect(find.text('했어! 다른 게임을 다 하면 다시 열려'), findsOneWidget);
      await shot(tester, '${title}_locked');
      expect(tester.takeException(), isNull);
      await finish(tester);
    });
  }

  testWidgets('영어 일기를 이어 쓴 날이 불꽃으로 보인다', (tester) async {
    final now = DateTime.now();
    await open(
      tester,
      AppSettings.childRole,
      size: const Size(360, 740),
      seed: (s) async {
        for (var i = 1; i <= 3; i++) {
          await s.saveActivity(
            'k',
            type: 'english',
            body: 'I am happy.',
            now: DateTime(now.year, now.month, now.day - i, 12),
          );
        }
      },
    );
    await tab(tester, '이야기');
    expect(find.text('3일 연속'), findsOneWidget);
    await shot(tester, 'streak_story');
    await tester.tap(find.text('3일 연속'));
    await settle(tester);
    expect(find.text('영어 일기 3일 연속! 오늘 쓰면 4일이야'), findsOneWidget);
    await shot(tester, 'streak_write');
    await finish(tester);
  });

  testWidgets('부모가 대결 난이도를 고르면 저장된다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      size: const Size(360, 740),
      seed: (s) => s.addSpinStarters(by: '엄마'),
    );
    openHeartPage(tester.element(find.byType(Scaffold).first), const GameManagePage());
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('어려움'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('어려움'));
    await settle(tester);
    expect(find.textContaining('가끔 피하고'), findsOneWidget, reason: '처음에는 보통');
    await tester.tap(find.text('어려움'));
    await settle(tester);
    expect(find.textContaining('총알을 자주 피해요'), findsOneWidget);
    await shot(tester, 'duel_level');
    final row = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'duel');
    expect((row.id, row.message), (HeartService.duelId('k'), 'hard'));
    await finish(tester);
  });

  testWidgets('친구들 대결: 일주일 일기를 다 쓰면 제목이 바뀌고, 일곱 번 누르면 직접 한다', (tester) async {
    // 금요일 저녁이 지난 가장 최근의 토~금
    final now = DateTime.now();
    var friday = DateTime(now.year, now.month, now.day - (now.weekday - 5) % 7);
    if (now.isBefore(friday.add(const Duration(hours: 18)))) {
      friday = DateTime(friday.year, friday.month, friday.day - 7);
    }
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(360, 740),
      seed: (s) async {
        await s.addSpinStarters(by: '엄마');
        for (var i = 0; i < 7; i++) {
          await s.saveActivity(
            'k',
            type: 'english',
            body: 'I am happy.',
            now: DateTime(friday.year, friday.month, friday.day - i, 12),
          );
        }
      },
    );
    await tab(tester, '하트 가게');
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('친구들 대결'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await settle(tester);
    await tester.tap(find.text('친구들 대결'));
    await settle(tester);
    expect(find.byType(DuelTitle), findsOneWidget);
    await shot(tester, 'duel_title');
    for (var i = 0; i < 7; i++) {
      expect(find.text('비밀 조종기를 찾았다!'), findsNothing);
      await tester.tap(find.byType(DuelTitle));
      await tester.pump(const Duration(milliseconds: 120));
    }
    await settle(tester);
    expect(find.text('비밀 조종기를 찾았다!'), findsOneWidget);
    await shot(tester, 'duel_found');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.text('받고 싶은 선물을 든 친구를 골라!'), findsOneWidget);
    await shot(tester, 'duel_gifts');
    await tester.ensureVisible(find.text('직접 대결하기!'));
    await settle(tester);
    await tester.tap(find.text('직접 대결하기!'));
    await settle(tester);
    expect(find.byType(DuelArenaPage), findsOneWidget);
    expect(tester.takeException(), isNull, reason: '가로로 돌지 않는 화면에서도 넘치지 않는다');
    await shot(tester, 'arena_tall');
    tester.view.physicalSize = const Size(740, 360);
    await settle(tester);
    final finger = await tester.startGesture(const Offset(120, 250));
    await finger.moveBy(const Offset(10, -45));
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tapAt(const Offset(650, 280)); // 움직이는 동안 오른손으로 구른다
    await tester.pump(const Duration(milliseconds: 60));
    await shot(tester, 'arena_play');
    await finger.up();
    Future<void> until(Finder f) async {
      for (var i = 0; i < 400 && f.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await settle(tester);
      expect(f, findsOneWidget);
    }

    Future<String> row() async =>
        (await tester.runAsync(() => s.db.select(s.db.wishOrders).get()))!.single.titleAtOrder;
    await until(find.text('첫 판 선물이야!'));
    expect(find.text(keepWords(await row())), findsOneWidget, reason: '첫 판 선물은 바로 저장된다');
    await shot(tester, 'arena_again');
    await tester.tap(find.text('한 판 더!'));
    await settle(tester);
    await shot(tester, 'arena_pick');
    await tester.tap(find.text('둘째 판 시작!'));
    await settle(tester);
    expect(find.text('둘째 판 시작!'), findsNothing);
    // 나가기를 누르면 판이 멈추고 묻는다.
    await tester.tap(find.byTooltip('나가기'));
    await settle(tester);
    await tester.tap(find.text('계속하기'));
    final board = find.byWidgetPredicate(
      (w) => w is Text && (w.data == '하나만 골라!' || w.data == '두 판 다 같은 선물이네!'),
    );
    await until(board);
    await shot(tester, 'arena_choose');
    if (find.text('좋아!').evaluate().isNotEmpty) {
      await tester.tap(find.text('좋아!'));
    } else {
      await tester.tap(
        find.descendant(of: find.byType(DuelArenaPage), matching: find.byType(LifeCard)).last,
      );
    }
    await settle(tester);
    expect(find.byType(DuelArenaPage), findsNothing);
    tester.view.physicalSize = const Size(360, 740);
    await settle(tester);
    expect(find.text('친구들 대결에서 나왔어!'), findsOneWidget);
    final got = (await s.db.select(s.db.wishOrders).get()).single; // 한 번만 쓴다
    expect(
      find.descendant(of: find.byType(Dialog), matching: find.text(keepWords(got.titleAtOrder))),
      findsOneWidget,
      reason: '이긴 친구의 선물이 그대로 저장된다',
    );
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.byType(DuelTitle), findsNothing, reason: '그 주의 것은 한 번 쓰면 끝');
    await finish(tester);
  });

  testWidgets('게임 도중에 나가도 오류 없이 결과가 남는다', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await s.addSpinStarters(by: '엄마');
        await s.praise('k', message: '잘했어', hearts: 30, by: '엄마');
      },
    );
    await tab(tester, '하트 가게');
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    await tester.tap(find.text('구슬 오래 버티기'));
    await settle(tester);
    await tester.tap(find.text('구슬 떨어뜨리기'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.byType(Dialog), findsNothing);
    expect(await s.db.select(s.db.wishOrders).get(), hasLength(1));
    await finish(tester);
  });

  testWidgets('가족회의 준비: 분류별로 골라 발표하고, 부모 회의 화면에 나온다', (tester) async {
    final monday = mondayOf(DateTime.now());
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await full(s);
        final day = dayOf(DateTime.now());
        for (final t in (await s.tasksFor('k', day)).take(3)) {
          await s.check('k', day, t.id, by: '아들', isParent: true);
        }
        await s.addDid('k', day, message: '동생 숙제를 도와줬어', power: 6, by: '아들');
        await s.praise('k', message: '끝까지 해냈구나', power: 4, by: '아빠');
      },
    );
    await tab(tester, '가족회의');
    await shot(tester, 'p_tab');
    await tester.tap(find.text('보여 주고 싶은 일 고르기'));
    await settle(tester);
    await shot(tester, 'p_pick');
    Future<void> pick(String text) async {
      await tester.ensureVisible(find.text(text));
      await settle(tester);
      await tester.tap(find.text(text));
      await settle(tester);
    }

    await pick('동생 숙제를 도와줬어');
    // 아빠가 써 준 말은 내 자랑이 아니라, 누가 썼는지와 함께 카드로 나온다
    expect(find.text('끝까지 해냈구나'), findsNothing);
    expect(find.text('아빠가 써 준 카드'), findsOneWidget);
    await pick('“끝까지 해냈구나”');
    await tester.ensureVisible(find.byKey(const Key('ownProof')));
    await tester.enterText(find.byKey(const Key('ownProof')), '줄넘기를 백 번 했어');
    await settle(tester);
    await pick('넣기');
    expect(find.text('2/7'), findsOneWidget);
    expect(find.text('줄넘기를 백 번 했어'), findsOneWidget);
    await pick('힘별로 모아 보기');
    expect(find.text(HeartPower.of(6)!.title), findsOneWidget);
    await shot(tester, 'p_picked');
    await tester.tap(find.text('다음: 내 말로 쓰기'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('why')), '동생이 울어서 같이 풀었어');
    await settle(tester);
    await shot(tester, 'p_polish');
    await tester.tap(find.text('다음: 발표하기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, '제일 뿌듯했던 건 도와준 거예요');
    await settle(tester);
    await shot(tester, 'p_say');
    await tester.tap(find.text('발표 화면 보기'));
    await settle(tester);
    expect(find.text('나, 이만큼 했어!'), findsOneWidget);
    await shot(tester, 'p_show');
    Future<void> next() async {
      await tester.tap(find.byTooltip('다음 장'));
      await settle(tester);
    }

    await next();
    expect(find.text('첫 번째 자랑은 “동생 숙제를 도와줬어”입니다. 동생이 울어서 같이 풀었어'), findsOneWidget);
    await shot(tester, 'p_show1');
    await next();
    expect(find.textContaining('두 번째 자랑은 “줄넘기를 백 번 했어”입니다.'), findsOneWidget);
    await next();
    expect(find.text('아빠가 해 준 말'), findsOneWidget);
    await shot(tester, 'p_show2');
    await next();
    await next();
    expect(find.text('이제 엄마 아빠 차례!'), findsOneWidget);
    expect(find.text('6 / 6'), findsOneWidget);
    final note = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'week');
    expect(note.id, HeartService.pitchId('k', monday));
    final saved = WeekPitch.decode(note.message);
    expect(saved.picks, ['동생 숙제를 도와줬어', '줄넘기를 백 번 했어']);
    expect(saved.powers, {'동생 숙제를 도와줬어': 6});
    expect(saved.why, {'동생 숙제를 도와줬어': '동생이 울어서 같이 풀었어'});
    expect(saved.cards, hasLength(1));
    await finish(tester);

    final m = await open(
      tester,
      '엄마',
      size: const Size(411, 960),
      seed: (s) async {
        await s.praise('k', message: '끝까지 해냈구나', power: 4, by: '아빠');
        // 예전 버전은 아빠의 칭찬 글을 자랑과 섞어 저장했다
        await s.savePitch(
          'k',
          monday,
          const WeekPitch(say: '열심히 했어요', picks: ['방 정리 3번', '끝까지 해냈구나']),
          by: '아들',
        );
      },
    );
    await tab(tester, '가족회의');
    expect(find.text('첫째의 발표'), findsOneWidget);
    expect(find.text('방 정리 3번'), findsOneWidget);
    expect(find.text('끝까지 해냈구나'), findsNothing);
    expect(find.text('아빠가 해 준 말'), findsOneWidget);
    await shot(tester, 'p_parent');
    await tester.ensureVisible(find.byKey(const Key('feedback')));
    await tester.enterText(find.byKey(const Key('feedback')), '방을 먼저 치운 게 기뻤어');
    await settle(tester);
    await tester.ensureVisible(find.text('보내기'));
    await tester.tap(find.text('보내기'));
    await settle(tester);
    await tester.ensureVisible(find.text('마인크래프트 하기'));
    await settle(tester);
    await tester.tap(find.text('마인크래프트 하기'));
    await settle(tester);
    await shot(tester, 'p_parent2');
    final rows = await m.db.select(m.db.heartNotes).get();
    expect(rows.singleWhere((n) => n.kind == 'weekback').message, '방을 먼저 치운 게 기뻤어');
    expect(rows.singleWhere((n) => n.kind == 'weekgift').message, '["마인크래프트 하기"]');
    await finish(tester);

    // 아이 폰: 선물은 오늘 화면에 한 번 크게, 한마디와 선물은 내 기록에 남는다
    await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await full(s);
        await s.saveFeedback('k', monday, '방을 먼저 치운 게 기뻤어', by: '엄마');
        await s.saveWeekendGift('k', monday, ['마인크래프트 하기'], by: '엄마');
      },
    );
    expect(find.text('주말 선물이 정해졌어!'), findsOneWidget);
    expect(bodyScroll(tester).maxScrollExtent, 0);
    await shot(tester, 'p_gift');
    await tab(tester, '내 기록');
    expect(find.text('엄마의 한마디'), findsOneWidget);
    expect(find.text('마인크래프트 하기'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('쿠폰함: 새 쿠폰 수가 뜨고, 부탁한 것만 부모 화면 위로 올라간다', (tester) async {
    Future<void> gift(HeartService s, String id, String title) => s.db
        .into(s.db.wishOrders)
        .insert(
          WishOrdersCompanion.insert(
            id: id,
            childId: 'k',
            wishId: HeartService.spinGift,
            titleAtOrder: title,
            priceAtOrder: 0,
            requestedAt: Value(DateTime.now()),
          ),
        );
    Future<void> seed(HeartService s) async {
      await full(s);
      await gift(s, 'g1', '아이스크림 먹기');
      await gift(s, 'g2', '보드게임 한 판');
    }

    final s = await open(tester, AppSettings.childRole, seed: seed);
    await tab(tester, '하트 가게');
    await shot(tester, 'cp_shop');
    expect(find.text('새 쿠폰 2개를 받았어!'), findsOneWidget);
    await tester.tap(find.text('내 쿠폰함 2'));
    await settle(tester);
    await shot(tester, 'cp_box');
    await tester.tap(find.text('쓰고 싶어!').first);
    await settle(tester);
    expect(find.text('부탁했어 · 답을 기다리는 중'), findsOneWidget);
    final asked = (await s.db.select(s.db.wishOrders).get()).where((o) => o.status == 'asked');
    expect(asked, hasLength(1));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.textContaining('새 쿠폰'), findsNothing); // 열어 봤으니 새것이 아니다
    await finish(tester);

    final p = await open(
      tester,
      '아빠',
      seed: (s) async {
        await seed(s);
        await s.askGift('g2', by: '아들');
      },
    );
    await shot(tester, 'cp_parent');
    expect(find.text('쿠폰을 쓰고 싶대요'), findsOneWidget);
    expect(find.text('보드게임 한 판'), findsOneWidget);
    await tester.tap(find.text('다음에'));
    await settle(tester);
    await tester.tap(find.text('다음에 할게요'));
    await settle(tester);
    expect(find.text('쿠폰을 쓰고 싶대요'), findsNothing);
    await tester.tap(find.text('쿠폰함 2')); // 없어지지 않고 돌아갔다
    await settle(tester);
    await shot(tester, 'cp_parent_box');
    await tester.tap(find.text('들어줬어요').first);
    await settle(tester);
    await tester.tap(find.text('들어줬어요').last);
    await settle(tester);
    final left = await p.db.select(p.db.wishOrders).get();
    expect(left.map((o) => o.status).toSet(), {'done', 'requested'});
    await finish(tester);
  });

  testWidgets('이야기 댓글: 하트·답글·지우기, 읽으면 새 댓글이 아니다', (tester) async {
    late String story;
    DateTime at(int h) => dayOf(DateTime.now()).subtract(Duration(hours: 24 - h));
    Future<void> seed(HeartService s) async {
      story = await s.saveActivity('k', type: 'english', body: 'I played soccer with my friends.');
      final c = await s.addComment('k', story, '골 넣었어?', by: '아빠', isParent: true, now: at(9));
      await s.addComment('k', story, '응! 한 골', replyTo: c, by: '아들', isParent: false, now: at(10));
      await s.addComment('k', story, '멋지다', by: '엄마', isParent: true, now: at(11));
    }

    final s = await open(tester, AppSettings.childRole, size: const Size(411, 960), seed: seed);
    await tab(tester, '이야기');
    expect(find.text('댓글 3'), findsOneWidget);
    await tester.ensureVisible(find.text('댓글 3'));
    await shot(tester, 't_list');
    await tester.tap(find.text('댓글 3'));
    await settle(tester);
    expect(find.text('골 넣었어?'), findsOneWidget);
    await tester.tap(find.byTooltip('하트 누르기').first);
    await settle(tester);
    expect(find.text('첫째 하트를 눌렀어요'), findsOneWidget);
    await tester.ensureVisible(find.text('답글 달기').last);
    await settle(tester);
    await tester.tap(find.text('답글 달기').last);
    await settle(tester);
    expect(find.text('엄마에게 답글'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('comment')), '고마워!');
    await settle(tester);
    await tester.tap(find.byTooltip('댓글 보내기'));
    await settle(tester);
    expect(find.text('고마워!'), findsOneWidget);
    await shot(tester, 't_talk');
    final ref = ProviderScope.containerOf(tester.element(find.byType(StoryReadPage)));
    expect(ref.read(newCommentsProvider('k')), isEmpty);
    // 아이는 자기 댓글만 지운다
    expect(find.text('지우기'), findsNWidgets(3));
    await tester.ensureVisible(find.text('지우기').last);
    await tester.tap(find.text('지우기').last);
    await settle(tester);
    expect(find.text('이 이야기를 지울까?'), findsOneWidget);
    await tester.tap(find.text('지우기').last);
    await settle(tester);
    expect(find.byType(StoryReadPage), findsNothing);
    expect((await s.db.select(s.db.heartActivities).get()).single.deletedAt, isNotNull);
    await finish(tester);

    await open(tester, '아빠', size: const Size(411, 960), seed: seed);
    await tester.tap(find.text('이야기 1'));
    await settle(tester);
    await shot(tester, 't_parent_tab');
    await tester.tap(find.text('댓글 3'));
    await settle(tester);
    await shot(tester, 't_parent');
    expect(find.text('이야기 지우기'), findsOneWidget);
    expect(find.text('칭찬 카드 쓰기'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('영어 일기 단추: 한 번씩만 들어가고, 단추만으로는 남길 수 없다', (tester) async {
    await open(tester, AppSettings.childRole, size: const Size(411, 960), seed: full);
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('영어 일기').first);
    await tester.tap(find.text('영어 일기').first);
    await settle(tester);
    final chip = find.widgetWithText(ActionChip, englishStarters.first);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await settle(tester);
    await tester.tap(chip, warnIfMissed: false);
    await settle(tester);
    final field = tester.widget<TextField>(find.byType(TextField).last).controller!;
    final word = starterText(englishStarters.first).trim();
    expect(word.allMatches(field.text), hasLength(1));
    PillButton save() => tester.widget<PillButton>(find.widgetWithText(PillButton, '남기기'));
    expect(save().onPressed, isNull);
    expect(find.text('버튼으로 넣은 말 뒤에 내 이야기를 이어 써 봐!'), findsOneWidget);
    await shot(tester, 'e_once');
    field.text = '${field.text} running in the park';
    await settle(tester);
    expect(save().onPressed, isNotNull);
    await finish(tester);
  });

  testWidgets('이미 칭찬한 이야기: 누가 칭찬했는지 보이고, 나도 칭찬할 수 있다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      seed: (s) async {
        await s.saveActivity('k', type: 'mind', body: '친구가 연필을 빌려줘서 고마웠다');
        final story = (await s.db.select(s.db.heartActivities).get()).single;
        await s.praise('k', message: '고마움을 알아챘구나', replyTo: story.id, by: '엄마');
      },
    );
    await tester.tap(find.text('이야기'));
    await settle(tester);
    openHeartPage(
      tester.element(find.byType(HeartShell)),
      StoryReadPage(childId: 'k', ids: [(await s.db.select(s.db.heartActivities).get()).single.id]),
    );
    await settle(tester);
    expect(find.text('엄마가 이미 칭찬했어요'), findsOneWidget);
    expect(find.widgetWithText(PillButton, '칭찬하기'), findsNothing);
    await shot(tester, 'praised_already');
    await tester.tap(find.text('나도 칭찬하기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '연필 이야기를 들려줘서 좋았어');
    await settle(tester);
    await tester.tap(find.text('카드 보내기'));
    await settle(tester);
    final notes = await s.db.select(s.db.heartNotes).get();
    expect(notes.where((n) => n.kind == 'praise').map((n) => n.author).toSet(), {'엄마', '아빠'});
    // 엄마의 답은 그대로 남는다.
    final seen = notes.singleWhere((n) => n.kind == 'seen');
    expect((seen.author, seen.message), ('엄마', '고마움을 알아챘구나'));
    await finish(tester);
  });

  testWidgets('놀이터 현황: 부모가 과목마다 얼마나 했는지 본다', (tester) async {
    final now = DateTime.now();
    await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) => s.saveMap(
        'k',
        'science',
        '{"play":{"ai":[0,1,2,3,4,5,6],"chip":[0,1]},"fin":{"ai":"${ymd(now)}"}}',
        by: '아들',
      ),
    );
    final [math, science, economy] = [for (final s in PlaySubject.values) s.games.length];
    expect(find.text('수학 0/$math · 과학 1/$science · 경제 0/$economy'), findsOneWidget);
    final ref = ProviderScope.containerOf(tester.element(find.byType(HeartShell)));
    expect(ref.read(newlyPlayedProvider('k')).single.$2.title, 'AI는 어떻게 다음 말을 맞힐까?');
    await tester.tap(find.text('놀이터'));
    await settle(tester);
    expect(find.text('남은 놀이 ${science - 1}개'), findsOneWidget);
    expect(find.text('장면 7개 중 2개를 해 봤어요'), findsOneWidget);
    await shot(tester, 'g_status');
    await finish(tester);
  });

  testWidgets('AI 영어 친구: 암호 없이 부모 폰에 부탁하고, 부모는 숫자를 보고 보낸다', (tester) async {
    final dir = Directory.systemTemp.createTempSync('buddy');
    addTearDown(() => dir.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    Future<void> work() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await settle(tester);
      }
    }

    final s = await open(tester, AppSettings.childRole, size: const Size(411, 960), seed: full);
    await work();
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('영어 일기').first);
    await tester.tap(find.text('영어 일기').first);
    await settle(tester);
    expect(find.text('눌러서 엄마 아빠에게 켜 달라고 하자'), findsOneWidget);
    await tester.tap(find.text('AI 친구랑 이야기하며 쓰기'));
    // 열쇠를 파일에 쓰는 시간은 컴퓨터가 바쁘면 길어진다.
    for (var i = 0; i < 20 && find.text('엄마 아빠에게 부탁했어!').evaluate().isEmpty; i++) {
      await work();
    }
    expect(find.text('부모 암호 입력'), findsNothing);
    expect(find.text('엄마 아빠에게 부탁했어!'), findsOneWidget);
    final lock = (await s.db.select(s.db.heartNotes).get())
        .singleWhere((n) => n.kind == 'keyask')
        .message;
    expect(find.text(KeyBox.code(lock)), findsOneWidget);
    await shot(tester, 'key_child');
    await finish(tester);

    for (final has in [false, true]) {
      if (has) File('${dir.path}/ai_key.txt').writeAsStringSync('sk-ant-test');
      final p = await open(
        tester,
        '아빠',
        size: const Size(411, 960),
        seed: (s) => s.askKey('k', lock, by: '아들'),
      );
      await work();
      await tester.tap(find.text('AI 영어 친구를 켜 달래요'));
      await work();
      expect(find.text('이 폰에는 인증키가 없어요'), has ? findsNothing : findsOneWidget);
      if (has) {
        expect(find.text(KeyBox.code(lock)), findsOneWidget);
        await shot(tester, 'key_parent');
        await tester.tap(find.text('숫자가 같아요. 보내기'));
        await work();
        expect(find.text('AI 영어 친구를 켜 달래요'), findsNothing);
        final mail = (await p.db.select(p.db.heartNotes).get()).singleWhere(
          (n) => n.kind == 'keymail',
        );
        expect(KeyBox.sealedFor(mail.message), lock);
      }
      await finish(tester);
    }
  });

  testWidgets('뽑기권 안내: 지금 무엇을 하면 받는지, 받았으면 언제 또 받는지', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await s.addSpinStarters(by: '엄마');
        await full(s);
      },
    );
    await tab(tester, '하트 가게');
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    expect(find.text('아래에서 하나를 끝까지 하면 뽑기권 1장!'), findsOneWidget);
    expect(find.text('지금 1장!'), findsAtLeastNWidgets(3));
    await shot(tester, 'guide_open');
    await tester.tap(find.text('놀이터'));
    await settle(tester);
    for (final s in PlaySubject.values) {
      expect(find.text('새 놀이 ${s.games.length}개'), findsAtLeastNWidgets(1));
    }
    await shot(tester, 'guide_where');
    await tester.tapAt(const Offset(200, 60));
    await settle(tester);

    await s.earnTicket('k', 'math.play.nines', by: '아들');
    await settle(tester);
    expect(find.text('오늘은 1장 받았어. 퀴즈를 다 풀면 더 받아!'), findsOneWidget);
    expect(find.text('내일 또'), findsAtLeastNWidgets(2));
    expect(find.text('지금 1장!'), findsOneWidget);
    await shot(tester, 'guide_today');
    await tester.tap(find.text('경제 퀴즈'));
    await settle(tester);
    expect(find.text('이번 주 3문제를 다 풀면 뽑기권 1장!'), findsOneWidget);
    await shot(tester, 'guide_quiz');
    await finish(tester);
  });

  testWidgets('AI 영어 친구: 이야기하며 일기를 만들고, 대화가 남는다', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: full,
      buddy: true,
    );
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('영어 일기').first);
    await tester.tap(find.text('영어 일기').first);
    await settle(tester);
    await shot(tester, 'e_story');
    await tester.tap(find.text('AI 친구랑 이야기하며 쓰기'));
    await settle(tester);
    await shot(tester, 'e_start');
    // 처음에는 마음껏. 아이가 스스로 횟수를 정할 수도 있다.
    await tester.tap(find.text('오늘 0번 이야기했어'));
    await settle(tester);
    expect(tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add)).onPressed, isNull);
    expect(find.text('마음껏'), findsOneWidget);
    for (var i = 0; i < 17; i++) {
      await tester.tap(find.byTooltip('줄이기'));
      await settle(tester);
    }
    await shot(tester, 'e_limit');
    await tester.tapAt(const Offset(200, 60));
    await settle(tester);
    expect(find.text('오늘 4번 남았어'), findsOneWidget);
    await tester.tap(find.text('I played …'));
    await settle(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'I played ');
    for (final (i, t) in [
      '오늘 축구 했어',
      'I play 축구 today',
      'I played with my friends.',
      'happy because win',
    ].indexed) {
      await tester.enterText(find.byType(TextField), t);
      await settle(tester);
      await tester.tap(find.byTooltip('보내기'));
      await settle(tester);
      await settle(tester);
      await shot(tester, 'e_chat$i');
    }
    expect(find.textContaining('더 멋지게:'), findsOneWidget);
    expect(find.text('오늘 하기로 한 만큼 다 했어!'), findsOneWidget);
    expect(find.byType(TextField), findsNothing); // 정한 만큼 하면 더 보낼 수 없다
    await tester.tap(find.text('이야기한 걸로 일기 만들기'));
    await settle(tester);
    expect(find.textContaining('I was happy because we won.'), findsOneWidget);
    await shot(tester, 'e_diary');
    final chat = (await s.db.select(s.db.heartNotes).get()).where((n) => n.kind == 'chat');
    expect(chat, hasLength(1)); // 주고받을 때마다 같은 줄에 덮어쓴다
    final lines = ChatLine.decode(chat.single.message);
    expect(lines, hasLength(9));
    expect((lines[1].better, lines[1].tip.contains('soccer')), ('', true)); // 한국어로만 쓰면 힌트만
    await finish(tester);
  });

  testWidgets('금요일 저녁: AI는 한 주를 정리하고 묻기만 하고, 고르기와 쓰기는 아이가 한다', (tester) async {
    final monday = mondayOf(DateTime.now());
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      buddy: true,
      meeting: true,
      seed: (s) async {
        await s.addStarters('k', by: '엄마', now: DateTime(2026, 1, 1));
        final day = dayOf(DateTime.now());
        for (final t in (await s.tasksFor('k', day)).take(3)) {
          await s.check('k', day, t.id, by: '아들', isParent: true);
        }
        await s.addDid('k', day, message: '동생 숙제를 도와줬어', power: 6, by: '아들');
      },
    );
    await shot(tester, 'r_today');
    await tester.tap(find.text('가족회의 준비할 시간이야!'));
    await settle(tester);
    await shot(tester, 'r_look');
    await tester.tap(find.text('AI가 정리한 이번 주'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.text('AI가 모아 본 한 주'), findsOneWidget);
    expect(find.text('생각해 보기'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '줄넘기도 열심히 했다고 넣어 줘');
    await settle(tester);
    await tester.tap(find.byTooltip('보내기'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.text('내가 더 넣은 것'), findsOneWidget);
    await shot(tester, 'r_report');
    Future<void> press(String text) async {
      await tester.ensureVisible(find.text(text));
      await settle(tester);
      await tester.tap(find.text(text));
      await settle(tester);
    }

    await press('이제 내가 골라 볼래');
    await shot(tester, 'r_tab');
    // 정리만으로는 아무것도 골라지거나 쓰이지 않는다
    expect((await s.db.select(s.db.heartNotes).get()).where((n) => n.kind == 'week'), isEmpty);
    await press('보여 주고 싶은 일 고르기');
    expect(find.text('0/7'), findsOneWidget);
    // 날마다 하는 일은 몇 번 중 몇 번으로, 특별한 일은 요일에
    expect(find.text('꾸준히 한 일'), findsOneWidget);
    expect(find.textContaining('번 중 1번'), findsWidgets);
    await press('동생 숙제를 도와줬어');
    await press('다음: 내 말로 쓰기');
    expect(
      find.byWidgetPredicate((w) => w is Text && w.semanticsLabel == '이 일을 할 때 어떤 마음이었어?'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('why')), '같이 풀어서 좋았어');
    await settle(tester);
    await shot(tester, 'r_polish');
    await press('다음: 발표하기');
    await tester.enterText(find.byType(TextField).last, '다음 주에도 도와줄 거예요');
    await settle(tester);
    await press('꾸준히 한 일');
    await shot(tester, 'r_say');
    await press('발표 화면 보기');
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    final notes = await s.db.select(s.db.heartNotes).get();
    final pitch = WeekPitch.decode(notes.singleWhere((n) => n.kind == 'week').message);
    expect(pitch.powerOf('동생 숙제를 도와줬어'), HeartPower.siblings);
    expect((pitch.say, pitch.show.join()), ('다음 주에도 도와줄 거예요', '꾸준히 한 일'));
    final report = WeekReport.decode(notes.singleWhere((n) => n.kind == 'report').message)!;
    expect(report.asks, ['줄넘기도 열심히 했다고 넣어 줘']);
    expect(ChatLine.decode(notes.singleWhere((n) => n.kind == 'chat').message), hasLength(3));
    await shot(tester, 'r_done');
    await tab(tester, '오늘');
    expect(find.text('가족회의 준비할 시간이야!'), findsNothing, reason: '다 준비하면 알림이 사라진다');
    await finish(tester);

    await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) async {
        await s.savePitch('k', monday, pitch, by: '아들');
        await s.saveReport('k', monday, report, by: '아들');
      },
    );
    await tab(tester, '가족회의');
    await shot(tester, 'r_parent');
    await tester.tap(find.text('발표 화면 같이 보기'));
    await settle(tester);
    expect(find.text('아이가 할 말'), findsOneWidget);
    await tester.tap(find.byTooltip('다음 장'));
    await settle(tester);
    expect(find.text('AI가 모아 본 한 주'), findsOneWidget);
    expect(find.text('내가 더 넣은 것'), findsNothing, reason: '아이가 고른 칸만 보인다');
    await shot(tester, 'r_show1');
    await tester.tap(find.byTooltip('다음 장'));
    await settle(tester);
    await shot(tester, 'r_show2');
    await finish(tester);
  });

  testWidgets('금요일 저녁 전에는 알림이 없고 정리도 아직 못 연다', (tester) async {
    await open(tester, AppSettings.childRole, buddy: true, seed: full);
    expect(find.text('가족회의 준비할 시간이야!'), findsNothing);
    await tab(tester, '가족회의');
    expect(find.text('금요일 저녁 6시부터 볼 수 있어'), findsOneWidget);
    await tester.tap(find.text('금요일 저녁 6시부터 볼 수 있어'));
    await settle(tester);
    expect(find.text('한 주 정리'), findsNothing);
    await finish(tester);
  });

  testWidgets('숙제가 없던 날: 없었다고 적으면 세지 않고, 다시 누르면 돌아온다', (tester) async {
    await open(tester, AppSettings.childRole, size: const Size(411, 960), seed: full);
    await tester.tap(find.text('먼저').first);
    await settle(tester);
    await shot(tester, 'n_before');
    await tester.tap(find.text('숙제가 없었어'));
    await settle(tester);
    expect(find.text('숙제 먼저 하기'), findsNothing);
    await shot(tester, 'n_after');
    await tester.tap(find.text('숙제가 없었어'));
    await settle(tester);
    expect(find.text('숙제 먼저 하기'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('AI가 꺼진 폰에서는 정리 칸 없이 준비한다', (tester) async {
    await open(tester, AppSettings.childRole, size: const Size(411, 960), seed: full);
    await tab(tester, '가족회의');
    expect(find.text('AI가 정리한 이번 주'), findsNothing);
    await tester.tap(find.text('발표하기'));
    await settle(tester);
    expect(find.text('마지막에 하고 싶은 말'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('원하는 소원 물어보기: 묻고, 답을 받고, 지울 수 있다', (tester) async {
    final s = await open(tester, AppSettings.childRole, size: const Size(360, 740), seed: full);
    await tab(tester, '하트 가게');
    await tester.ensureVisible(find.text('원하는 소원 물어보기'));
    await settle(tester);
    await shot(tester, 'ask_shop');
    await tester.tap(find.text('원하는 소원 물어보기'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('askText')), '캠핑 가기');
    await tester.enterText(find.byKey(const Key('askWhy')), '별을 보고 싶어서');
    await settle(tester);
    await tester.tap(find.text('엄마 아빠에게 물어보기'));
    await settle(tester);
    expect(find.textContaining('생각하는 중'), findsOneWidget);
    final id = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'ask').id;
    await s.answerAsk(id, AskStatus.later, reply: '봄에 가자', by: '엄마');
    await settle(tester);
    expect(find.text('“봄에 가자”'), findsOneWidget);
    expect(find.text('엄마의 답'), findsOneWidget);
    await shot(tester, 'ask_answer');
    await tester.pageBack();
    await settle(tester);
    expect(find.text('답이 왔어! 눌러서 봐'), findsOneWidget);
    await tester.tap(find.text('원하는 소원 물어보기'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('답이 왔어! 눌러서 봐'), findsNothing);
    final note = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'ask');
    expect(note.author, AppSettings.childRole, reason: '답해도 쓴 사람은 그대로');
    await finish(tester);
  });

  testWidgets('부모: 물어본 소원을 하트 수를 정해 가게에 넣는다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) async {
        await s.saveAsk('k', AskKind.wish, '캠핑 가기', why: '별을 보고 싶어서', by: '아들');
        await s.saveAsk('k', AskKind.wish, '강아지 키우기', by: '아들');
      },
    );
    expect(find.text('가게에 넣기'), findsNWidgets(2));
    await shot(tester, 'ask_parent');
    final card = find.ancestor(of: find.text('캠핑 가기'), matching: find.byType(LifeCard)).first;
    await tester.tap(find.descendant(of: card, matching: find.text('가게에 넣기')));
    await settle(tester);
    expect(find.widgetWithText(TextField, '캠핑 가기'), findsOneWidget);
    await tester.tap(find.text('100개'));
    await settle(tester);
    await tester.tap(find.text('추가'));
    await settle(tester);
    final wish = (await s.db.select(s.db.wishes).get()).singleWhere((w) => w.title == '캠핑 가기');
    expect(wish.price, 100);
    expect(find.text('가게에 넣기'), findsOneWidget);
    await tester.tap(find.text('답하기'));
    await settle(tester);
    await tester.tap(find.text('좋은 생각이야. 가족회의에서 같이 정하자.'));
    await settle(tester);
    await tester.tap(find.text('답 보내기'));
    await settle(tester);
    expect(find.text('가게에 넣기'), findsNothing);
    final asks = [
      for (final n in await s.db.select(s.db.heartNotes).get())
        if (n.kind == 'ask') Ask.decode(n.id, n.author, n.date, n.message)!,
    ];
    expect(
      {for (final a in asks) a.text: a.status},
      {'캠핑 가기': AskStatus.yes, '강아지 키우기': AskStatus.later},
    );
    await finish(tester);
  });

  testWidgets('특별 뽑기권: 부모가 주면 아이 오늘 화면에서 알려 준다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) => s.addSpinStarters(by: '엄마'),
    );
    await tab(tester, '할 일·소원');
    await tester.tap(find.text('소원').last);
    await settle(tester);
    await shot(tester, 'ticket_card');
    await tester.tap(find.text('특별 뽑기권 주기'));
    await settle(tester);
    await tester.tap(find.text('2장'));
    await tester.enterText(find.byKey(const Key('ticketWords')), '이번 주 고마웠어');
    await settle(tester);
    await shot(tester, 'ticket_sheet');
    await tester.tap(find.text('주기'));
    await settle(tester);
    expect(find.text('아이가 아직 안 쓴 뽑기권 2장'), findsOneWidget);
    await tester.tap(find.text('특별 뽑기권 주기'));
    await settle(tester);
    await tester.tap(find.byTooltip('거두기').first);
    await settle(tester);
    expect(find.text('아직 안 쓴 특별 뽑기권 1장'), findsOneWidget);
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    await shot(tester, 'ticket_rules');
    expect(
      (await s.db.select(s.db.heartNotes).get()).where(
        (n) => n.kind == 'ticket' && n.deletedAt == null,
      ),
      hasLength(1),
    );
    await finish(tester);

    await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await s.addSpinStarters(by: '엄마');
        await s.giveTickets('k', 2, words: '이번 주 고마웠어', by: '아빠');
      },
    );
    expect(find.text('아빠가 특별 뽑기권 2장을 줬어!'), findsOneWidget);
    await shot(tester, 'ticket_child');
    await tester.tap(find.text('이번 주 고마웠어'));
    await settle(tester);
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.text('아빠가 특별 뽑기권 2장을 줬어!'), findsNothing);
    await tab(tester, '하트 가게');
    await tester.tap(find.text('하트 게임'));
    await settle(tester);
    expect(find.textContaining('뽑기권 2장'), findsWidgets);
    await finish(tester);
  });

  testWidgets('앱에 바라는 점: 두 번 눌러 열고, 댓글을 달고, 해결 중·해결했어요로 바꾼다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) => s.saveAsk('k', AskKind.idea, '스티커가 더 많으면 좋겠어', area: '하트', by: '아들'),
    );
    final c = ProviderScope.containerOf(tester.element(find.byType(LifeWordmark)));
    expect(c.read(ideaNewsProvider).marks, hasLength(1)); // 아이가 올린 새 글
    await tester.tap(find.byType(LifeWordmark));
    await settle(tester);
    expect(find.byType(IdeaPage), findsNothing); // 한 번으로는 열리지 않는다
    await tester.tap(find.byType(LifeWordmark));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byType(LifeWordmark));
    await settle(tester);
    expect(find.byType(IdeaPage), findsOneWidget);
    expect(c.read(ideaNewsProvider).marks, isEmpty); // 열어 봤다
    await tester.tap(find.text('다른 앱'));
    await tester.enterText(find.byKey(const Key('ideaText')), '시간표 앱 글씨를 크게');
    await settle(tester);
    await tester.tap(find.text('보내기'));
    await settle(tester);
    expect(find.text('모인 요청 2개'), findsOneWidget);
    await shot(tester, 'idea');
    await tester.ensureVisible(find.text('스티커가 더 많으면 좋겠어'));
    await tester.tap(find.text('스티커가 더 많으면 좋겠어'));
    await settle(tester);
    await tester.tap(find.text('해결 중이에요'));
    await tester.enterText(find.byKey(const Key('comment')), '어떤 스티커가 좋아?');
    await settle(tester);
    await tester.tap(find.byTooltip('댓글 보내기'));
    await settle(tester);
    expect(find.text('어떤 스티커가 좋아?'), findsOneWidget);
    await shot(tester, 'idea_talk');
    Future<List<HeartNote>> notes() => s.db.select(s.db.heartNotes).get();
    expect((await notes()).where((n) => n.kind == 'seen'), isEmpty); // 이야기가 아니다
    // 아이가 답글을 달면 새 소식이 되고, 펼쳐 둔 화면에서는 바로 읽은 것이 된다.
    final id = (await notes()).firstWhere((n) => n.message.contains('스티커가 더')).id;
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await s.addComment('k', id, '우주!', by: '아들', isParent: false);
    await settle(tester);
    expect(c.read(ideaNewsProvider).talks[id], hasLength(1));
    expect(find.text('댓글 2'), findsOneWidget);
    expect(find.text('모인 요청 2개'), findsOneWidget); // 해결 중은 아직 남아 있다
    await tester.ensureVisible(find.text('스티커가 더 많으면 좋겠어'));
    await tester.tap(find.text('스티커가 더 많으면 좋겠어'));
    await settle(tester);
    expect(c.read(ideaNewsProvider).talks, isEmpty);
    await tester.tap(find.text('해결했어요'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('모인 요청 1개'), findsOneWidget);
    expect(find.text('해결한 요청'), findsOneWidget);
    await shot(tester, 'idea_done');
    expect((await notes()).where((n) => n.kind == 'idea'), hasLength(2));
    await finish(tester);
  });

  testWidgets('앱에 바라는 점: 아이는 어디까지 됐는지 보기만 하고 댓글을 단다', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        final id = await s.saveAsk(
          'k',
          AskKind.idea,
          '스티커가 더 많으면 좋겠어',
          area: '하트',
          by: AppSettings.childRole,
        );
        await s.answerAsk(id, AskStatus.later, by: '아빠');
      },
    );
    final c = ProviderScope.containerOf(tester.element(find.byType(LifeWordmark)));
    expect(c.read(ideaNewsProvider).marks, hasLength(1)); // 아빠가 바꿨다
    await shot(tester, 'idea_badge');
    await tester.tap(find.byType(LifeWordmark));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byType(LifeWordmark));
    await settle(tester);
    expect(find.text('해결 중이에요'), findsOneWidget);
    await tester.ensureVisible(find.text('스티커가 더 많으면 좋겠어'));
    await tester.tap(find.text('스티커가 더 많으면 좋겠어'));
    await settle(tester);
    expect(find.text('해결했어요'), findsNothing); // 고르는 단추는 부모만
    await tester.enterText(find.byKey(const Key('comment')), '고마워!');
    await settle(tester);
    await tester.tap(find.byTooltip('댓글 보내기'));
    await settle(tester);
    await shot(tester, 'idea_child');
    final notes = await s.db.select(s.db.heartNotes).get();
    expect(notes.where((n) => n.kind == 'comment'), hasLength(1));
    await finish(tester);
  });

  testWidgets('AI 영어 친구: 부모가 하루 횟수와 한 달 토큰을 정한다', (tester) async {
    await open(tester, '아빠', seed: full);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    final c = ProviderScope.containerOf(nav.context);
    final child = (await c.read(databaseProvider).allChildrenRaw()).single;
    nav.push(MaterialPageRoute<void>(builder: (_) => BuddySettingsPage(childId: child.id)));
    await settle(tester);
    c.read(buddyUseProvider.notifier).add(48200);
    await tester.ensureVisible(find.text('5번'));
    await tester.tap(find.text('5번'));
    await settle(tester);
    await tester.ensureVisible(find.text('50만'));
    await tester.tap(find.text('50만'));
    await settle(tester);
    final use = c.read(buddyUseProvider);
    expect((use.dailyMax, use.monthlyMax, use.leftToday), (5, 500000, 4));
    expect(find.textContaining('451,800개 남았어요'), findsOneWidget);
    await shot(tester, 'e_parent');
    await finish(tester);
  });

  testWidgets('할인권: 소원을 신청할 때 골라 쓴다', (tester) async {
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) async {
        await s.addWishStarters(by: '엄마');
        await s.addSpinStarters(by: '엄마');
        await s.praise('k', message: '잘했어', hearts: 20, by: '엄마');
        await s.spin('k', by: '아들', random: _Always(3)); // 두 번째 할인권 칸
      },
    );
    await tab(tester, '하트 가게');
    await tester.tap(find.text('거실에서 다 같이 자기'));
    await settle(tester);
    expect(find.text('신청하기'), findsNothing); // 하트 20개로는 모자라다
    await tester.tap(find.text('하트 5개 할인권 쓰기'));
    await settle(tester);
    await shot(tester, 'r_coupon');
    await tester.tap(find.text('신청하기'));
    await settle(tester);
    expect(await s.balance('k'), 0);
    await finish(tester);
  });

  testWidgets('칭찬 카드: 처음엔 이번 주, 앞의 주와 월별·전체로 넘겨 본다', (tester) async {
    await open(
      tester,
      AppSettings.childRole,
      today: DateTime(2026, 9, 9),
      size: const Size(411, 960),
      seed: (s) async {
        for (final (d, m) in [
          (DateTime(2026, 9, 8), '이번 주 것'),
          (DateTime(2026, 9, 2), '지난주 것'),
          (DateTime(2026, 8, 5), '지난달 것'),
        ]) {
          await s.praise('k', message: m, hearts: 5, power: 1, by: '엄마', now: d);
        }
      },
    );
    await tab(tester, '내 기록');
    expect(find.text('이번 주 것'), findsOneWidget);
    expect(find.text('지난주 것'), findsNothing);
    await shot(tester, 'p_week');
    await tester.ensureVisible(find.byTooltip('앞의 주'));
    await tester.tap(find.byTooltip('앞의 주'));
    await settle(tester);
    expect(find.text('지난주 것'), findsOneWidget);
    await tester.tap(find.byTooltip('앞의 주'));
    await settle(tester);
    expect(find.textContaining('받은 카드는 없어'), findsOneWidget);
    await tester.tap(find.text('월별'));
    await settle(tester);
    expect(find.text('이번 주 것'), findsOneWidget);
    expect(find.text('지난주 것'), findsOneWidget);
    expect(find.text('지난달 것'), findsNothing);
    await shot(tester, 'p_month');
    await tester.tap(find.text('전체'));
    await settle(tester);
    expect(find.text('지난달 것'), findsOneWidget);
    await shot(tester, 'p_all');
    await finish(tester);
  });

  testWidgets('오늘: 체크하고, 다 하면 그 주 첫날은 크게 축하한다', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: full, size: const Size(411, 960));
    final titles = [
      for (final t in await s.tasksFor('k', DateTime.now()))
        if (t.power == null) t.title,
    ];
    expect(titles, hasLength(basicsOn(DateTime.now())));
    for (final t in titles) {
      await tester.tap(find.text(t));
      await settle(tester);
      // 마지막은 튀어나오는 친구 대신 축하 창이 뜬다.
      expect(find.byType(SpeechBubble), t == titles.last ? findsNothing : findsOneWidget);
    }
    expect(await s.mark('k', DateTime.now()), DayMark.full);
    expect(find.text('이번 주 첫 번째!'), findsOneWidget);
    await shot(tester, '2_cheer');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    final n = titles.length;
    expect(find.text('$n / $n'), findsOneWidget);
    // 다시 누르면 해제
    await tester.tap(find.text('밥 잘 먹기'));
    await settle(tester);
    expect(find.text('${n - 1} / $n'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('스티커: 모은 것을 눌러 갤러리에 저장한다', (tester) async {
    final saved = <Map<Object?, Object?>>[];
    const channel = MethodChannel('lifecraft/gallery');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      saved.add(call.arguments as Map<Object?, Object?>);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
    );
    await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) => s.saveNote('k', kind: 'brag', message: '줄넘기를 했어', by: '아들'),
    );
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('스티커 도감'));
    await settle(tester);
    await tester.tap(find.text('스티커 도감'));
    await settle(tester);
    await tester.tap(find.text('?').first);
    await settle(tester);
    expect(find.text('사진으로 저장하기'), findsNothing);
    await tester.tap(find.text('도토리'));
    await settle(tester);
    await shot(tester, 'sticker_big');
    final real = stickerPng;
    addTearDown(() => stickerPng = real);
    stickerPng = (box) async {
      expect(box.size.width, box.size.height);
      return Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);
    };
    await tester.tap(find.text('사진으로 저장하기'));
    await settle(tester);
    expect(saved.single['name'], 'Lifecraft 도토리');
    expect((saved.single['png']! as Uint8List).take(4), [0x89, 0x50, 0x4E, 0x47]);
    expect(find.text('갤러리에 저장했어!'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('부모: 하트를 깜빡한 칭찬 카드에 나중에 하트를 준다', (tester) async {
    final s = await open(
      tester,
      '아빠',
      size: const Size(411, 960),
      seed: (s) => s.praise('k', message: '끝까지 해냈구나', power: 4, by: '아빠'),
    );
    await tab(tester, '가족회의');
    await tester.tap(find.text('한 주 기록'));
    await settle(tester);
    await tester.ensureVisible(find.text('끝까지 해냈구나'));
    await settle(tester);
    expect(find.text('하트 없음'), findsOneWidget);
    await tester.tap(find.text('끝까지 해냈구나'));
    await settle(tester);
    await shot(tester, 'fix_card');
    await tester.ensureVisible(find.text('하트 주기'));
    await tester.tap(find.text('하트 주기'));
    await settle(tester);
    await tester.tap(find.byTooltip('하트 하나 더하기'));
    await tester.pump();
    await tester.tap(find.byTooltip('하트 하나 더하기'));
    await settle(tester);
    await shot(tester, 'fix_sheet');
    await tester.tap(find.text('이대로 고치기'));
    await settle(tester);
    expect(await s.balance('k'), 2);
    expect(find.text('하트 고치기'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('아이: 받은 칭찬 카드를 가족회의에서 말할 것으로 골라 둔다', (tester) async {
    final monday = mondayOf(DateTime.now());
    final s = await open(
      tester,
      AppSettings.childRole,
      size: const Size(411, 960),
      seed: (s) => s.praise('k', message: '끝까지 해냈구나', power: 4, by: '아빠'),
    );
    final note = (await s.db.select(s.db.heartNotes).get()).single;
    final at = tester.element(find.byType(HeartShell));
    final ref = ProviderScope.containerOf(at);
    ref.read(openedCardsProvider.notifier).open(note.id);
    await tab(tester, '내 기록');
    await tester.ensureVisible(find.text('끝까지 해냈구나').first);
    await settle(tester);
    await tester.tap(find.text('끝까지 해냈구나').first);
    await settle(tester);
    expect(find.text('하트 주기'), findsNothing);
    await tester.ensureVisible(find.text('가족회의에서 보여 주기'));
    await tester.tap(find.text('가족회의에서 보여 주기'));
    await settle(tester);
    expect(find.text('가족회의에서 보여 줄 카드 ✓'), findsOneWidget);
    final week = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'week');
    expect(week.id, HeartService.pitchId('k', monday));
    expect(WeekPitch.decode(week.message).cards, [note.id]);
    await finish(tester);
  });

  testWidgets('새 칭찬 카드를 펼치면 더는 새 카드가 아니다', (tester) async {
    await open(tester, AppSettings.childRole, seed: full);
    await tester.tap(find.text('새 칭찬 카드 1장'));
    await settle(tester);
    // 처음 여는 카드는 봉투부터. 봉투만 보고 닫으면 아직 새 카드다.
    await shot(tester, '3_envelope');
    expect(find.text('말 안 했는데 먼저 방을 정리했구나!'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    await tester.tap(find.text('새 칭찬 카드 1장'));
    await settle(tester);
    await tester.tap(find.text('열어 보기'));
    await settle(tester);
    // 카드에 붙은 하트 수도 보여야 한다.
    expect(find.descendant(of: find.byType(Dialog), matching: find.text('7')), findsOneWidget);
    await shot(tester, '3_card');
    await tester.tap(find.text('닫기'));
    await settle(tester);
    expect(find.text('새 칭찬 카드 1장'), findsNothing);
    await finish(tester);
  });

  testWidgets('넣은 일이 없는 마음 힘은 이야기로 이어진다', (tester) async {
    await open(tester, AppSettings.childRole, seed: full);
    await tester.tap(find.text('마음'));
    await settle(tester);
    expect(find.text('이야기 남기기'), findsOneWidget);
    expect(find.byType(TickMark), findsNWidgets(basicsOn(DateTime.now()) + 1)); // 기본 할 일과 오늘의 도전
    await finish(tester);
  });

  testWidgets('오늘의 도전: 누르면 바로 체크되고, 이야기는 쓰고 싶을 때만', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: full);
    final (power, text) = pickOfDay(dailyChallenges, dayOf(DateTime.now()));
    await tester.tap(find.text('오늘의 도전 · 해 봤으면 체크'));
    await settle(tester);
    await tester.tap(find.text('괜찮아'));
    await settle(tester);
    expect(find.text('오늘의 도전 · 해냈어!'), findsOneWidget);
    // 다시 누르면 풀린다
    await tester.tap(find.text('오늘의 도전 · 해냈어!'));
    await settle(tester);
    await tester.tap(find.text('오늘의 도전 · 해 봤으면 체크'));
    await settle(tester);
    await tester.tap(find.text('이야기 쓰기'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '생각보다 쉬웠어');
    await settle(tester);
    await shot(tester, '1c_challenge');
    await leave(tester);
    expect(find.text('오늘의 도전 · 해냈어!'), findsOneWidget);
    final note = (await s.db.select(s.db.heartNotes).get()).singleWhere(
      (n) => n.message.startsWith('생각보다'),
    );
    expect(note.power, power.no);
    expect(splitChallenge(note.message), (text: '생각보다 쉬웠어', challenge: text));
    expect(await s.balance('k'), 7); // 도전해도 하트가 저절로 생기지 않는다
    await finish(tester);
  });

  testWidgets('이야기: 오늘의 질문에 기분과 함께 답하고, 고쳐도 그대로 남는다', (tester) async {
    final s = await open(tester, AppSettings.childRole);
    final question = pickOfDay(dailyQuestions, dayOf(DateTime.now()));
    await tab(tester, '이야기');
    await tester.tap(find.text('한 줄로 답하기 ›'));
    await settle(tester);
    await tester.tap(find.text('신나'));
    await tester.enterText(find.byType(TextField), '축구할 때 웃었어');
    await settle(tester);
    await shot(tester, '5b_question');
    await leave(tester);
    expect(find.text('답했어! 내일 새 질문이 와.'), findsOneWidget);
    expect(find.text('축구할 때 웃었어'), findsOneWidget);
    await tester.ensureVisible(find.text('축구할 때 웃었어'));
    await settle(tester);
    await tester.tap(find.text('축구할 때 웃었어'));
    await settle(tester);
    await tester.tap(find.text('고치기'));
    await settle(tester);
    await tester.tap(find.text('고마워'));
    await settle(tester);
    await tester.tap(find.text('고치기'));
    await settle(tester);
    final row = (await s.db.select(s.db.heartActivities).get()).single;
    expect(row.title, '고마워 · $question');
    expect(row.body, '축구할 때 웃었어');
    await finish(tester);
  });

  testWidgets('이야기: 독서 기록에 별점을, 마음 일기에 기분만 남길 수 있다', (tester) async {
    final s = await open(tester, AppSettings.childRole);
    await tab(tester, '이야기');
    await tester.tap(find.text('독서 기록'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '어린 왕자');
    await tester.tap(find.byTooltip('별 4개'));
    await tester.enterText(find.byType(TextField).last, '여우가 나오는 장면');
    await settle(tester);
    await shot(tester, '5c_reading');
    await leave(tester);
    await tester.tap(find.text('마음 일기'));
    await settle(tester);
    await tester.tap(find.text('피곤해'));
    await settle(tester);
    await leave(tester);
    expect(find.text('어린 왕자 ★★★★☆ · 여우가 나오는 장면'), findsOneWidget);
    expect(find.text('오늘 기분은 피곤해'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2)); // 아래 알림이 사라진 뒤
    await settle(tester);
    await shot(tester, '4b_story');
    expect(await s.db.select(s.db.heartActivities).get(), hasLength(2));
    await finish(tester);
  });

  testWidgets('이야기: 영어 일기를 쓰면 목록에 남는다', (tester) async {
    final s = await open(tester, AppSettings.childRole);
    await tab(tester, '이야기');
    await tester.tap(find.text('영어 일기'));
    await settle(tester);
    await tester.tap(find.text('Today I …'));
    await settle(tester);
    final (word, _) = pickOfDay(dailyWords, DateTime.now()).first;
    await tester.tap(find.text(word));
    await settle(tester);
    expect(find.text('Today I $word '), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Today I learned the word "$word".');
    await settle(tester);
    expect(find.byIcon(Icons.check_circle), findsOneWidget); // 쓴 단어에 체크
    final typed = 'Today I learned the word "$word".';
    expect(find.text('${typed.length}/$englishGoal'), findsOneWidget);
    expect(find.text('한두 문장이면 충분해'), findsOneWidget);

    // 권장보다 길어지면 주황색으로 알려 주고, 그래도 남길 수 있다
    await tester.enterText(find.byType(TextField), 'I like it. ' * 12);
    await settle(tester);
    final over = tester.widget<Text>(find.text('131/$englishGoal'));
    expect(over.style!.color, LifeColors.over);
    expect(find.text('권장보다 길어졌어. 그대로 남겨도 돼!'), findsOneWidget);
    expect(tester.widget<PillButton>(find.byType(PillButton)).onPressed, isNotNull);
    await shot(tester, '5d_over');
    await tester.enterText(find.byType(TextField), typed);
    await settle(tester);
    await shot(tester, '5_write');
    await tester.enterText(find.byType(TextField), 'Today I made a cake.');
    await settle(tester);
    // 쓰던 중에 뒤로 가면 한 번 묻는다
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('계속 쓰기'), findsOneWidget);
    await tester.tap(find.text('계속 쓰기'));
    await settle(tester);
    await leave(tester);
    expect(find.text('Today I made a cake.'), findsOneWidget);
    expect((await s.db.select(s.db.heartActivities).get()).single.type, 'english');
    expect(await s.balance('k'), 0); // 쓰는 것만으로 하트가 생기지 않는다
    await settle(tester);
    await shot(tester, '4_story');
    await finish(tester);
  });

  testWidgets('칭찬하기: 이야기에 칭찬 카드로 답하면 봤어요가 된다', (tester) async {
    final s = await open(
      tester,
      '엄마',
      seed: (s) async {
        await s.addStarters('k', by: '엄마');
        await s.check('k', DateTime.now(), 'ht_k_s0', by: '아들');
        await s.check('k', DateTime.now(), 'ht_k_s7', by: '아들');
        await s.saveActivity('k', type: 'mind', body: '친구가 연필을 빌려줘서 고마웠다');
      },
    );
    await shot(tester, '6_praise');
    await tester.tap(find.text('이야기 1'));
    await settle(tester);
    await tester.tap(find.textContaining('친구가 연필을'));
    await settle(tester);
    await tester.ensureVisible(find.widgetWithText(PillButton, '칭찬하기'));
    await settle(tester);
    await tester.tap(find.widgetWithText(PillButton, '칭찬하기'));
    await settle(tester);
    // 첫마디만으로는 보낼 수 없다(말이 끊긴 카드가 된다)
    await tester.tap(find.text('말 안 했는데 먼저 …'));
    await settle(tester);
    expect(tester.widget<PillButton>(find.widgetWithText(PillButton, '카드 보내기')).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '고마움을 알아챘구나');
    await settle(tester);
    // 하트 고르는 칸까지 스크롤 없이 보인다
    expect(bodyScroll(tester).maxScrollExtent, 0);
    await tester.tap(find.text('5개'));
    await settle(tester);
    await shot(tester, '7_compose');
    await tester.tap(find.text('하트 5개와 보내기'));
    await settle(tester);
    expect(await s.balance('k'), 5);
    final notes = await s.db.select(s.db.heartNotes).get();
    expect(notes.singleWhere((n) => n.kind == 'seen').message, '고마움을 알아챘구나');
    expect(find.text('이야기 1'), findsNothing);
    await finish(tester);
  });

  testWidgets('자랑에 답할 때는 하트 칸이 없다', (tester) async {
    await open(
      tester,
      '아빠',
      seed: (s) => s.saveNote('k', kind: 'brag', message: '혼자 했어', power: 1, by: '아들'),
    );
    await tester.tap(find.text('이야기 1'));
    await settle(tester);
    await tester.tap(find.textContaining('혼자 했어'));
    await settle(tester);
    await tester.tap(find.widgetWithText(PillButton, '칭찬하기'));
    await settle(tester);
    expect(find.text('카드 보내기'), findsOneWidget);
    expect(find.text('특별히 칭찬하고 싶을 때 하트'), findsNothing);
    await finish(tester);
  });

  testWidgets('할 일·소원: 한 번에 넣고, 하나 추가한다', (tester) async {
    final s = await open(tester, '엄마');
    await tab(tester, '할 일·소원');
    await tester.tap(find.text('한 번에 넣기'));
    await settle(tester);
    expect(await s.tasksFor('k', DateTime.now()), hasLength(startersOn(DateTime.now())));
    await shot(tester, '8_tasks');
    await tester.ensureVisible(find.text('할 일 추가'));
    await tester.tap(find.text('할 일 추가'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '화분에 물 주기');
    await settle(tester);
    await shot(tester, '9_task_form');
    await tester.tap(find.text('추가'));
    await settle(tester);
    expect((await s.tasksFor('k', DateTime.now())).last.title, '화분에 물 주기');
    await finish(tester);
  });

  /// 지난 며칠의 기록까지 있는 아이
  Future<void> history(HeartService s) async {
    final today = dayOf(DateTime.now());
    DateTime ago(int n) => DateTime(today.year, today.month, today.day - n, 18);
    await s.addStarters('k', by: '엄마', now: ago(20));
    await s.addWishStarters(by: '엄마');
    for (var i = 20; i >= 0; i--) {
      for (var t = 0; t < 4; t++) {
        if (i % 4 == 0 || t < i % 4) {
          await s.check('k', ago(i), 'ht_k_s$t', by: '엄마', isParent: true, now: ago(i));
        }
      }
    }
    await s.setRest('k', ago(5), true, by: '엄마');
    for (var i = 0; i < 5; i++) {
      await s.praise(
        'k',
        message: '칭찬 $i번',
        hearts: i == 0 ? 0 : 8,
        power: 1 + i % 3,
        by: '엄마',
        now: ago(i),
      );
    }
  }

  testWidgets('내 기록: 칭찬을 힘별로 모으고, 날짜를 누르면 그날이 나온다', (tester) async {
    await open(tester, AppSettings.childRole, seed: history);
    await tab(tester, '내 기록');
    expect(find.text('모두 5장'), findsOneWidget);
    await tester.ensureVisible(find.text('전체'));
    await tester.tap(find.text('전체'));
    await settle(tester);
    expect(find.text('5장'), findsOneWidget);
    expect(find.text('5장 모두 보기'), findsOneWidget);
    await shot(tester, 'a_record');
    await tester.ensureVisible(find.text('마음 헤아리기'));
    await tester.tap(find.text('마음 헤아리기'));
    await settle(tester);
    expect(find.text('칭찬 2번'), findsOneWidget);
    expect(find.text('칭찬 0번'), findsNothing);
    // 아이 화면에서는 빠진 할 일을 짚어 말하지 않는다
    expect(find.textContaining('가장 많이 빠진'), findsNothing);
    final today = find.text('${DateTime.now().day}');
    await tester.ensureVisible(find.text('이번 주 점검표'));
    await settle(tester);
    await shot(tester, 'b_record2');
    await tester.ensureVisible(today.last);
    await settle(tester);
    await tester.tap(today.last);
    await settle(tester);
    expect(find.text(dayLabel(DateTime.now())), findsOneWidget);
    await finish(tester);
  });

  testWidgets('하트 가게: 모으기로 정하고, 신청하고, 취소하면 돌아온다', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: history);
    expect(await s.balance('k'), 32);
    await tab(tester, '하트 가게');
    await tester.tap(find.text('무비데이'));
    await settle(tester);
    expect(find.text('신청하기'), findsNothing); // 하트가 모자라면 신청 버튼이 없다
    await tester.tap(find.text('이 소원 모으기'));
    await settle(tester);
    expect(find.text('32 / 50 · 18개 남았어'), findsOneWidget);
    await shot(tester, 'c_shop');

    await tester.ensureVisible(find.text('거실에서 다 같이 자기'));
    await settle(tester);
    await tester.tap(find.text('거실에서 다 같이 자기'));
    await settle(tester);
    await shot(tester, 'd_wish');
    await tester.tap(find.text('신청하기'));
    await settle(tester);
    expect(await s.balance('k'), 7);
    await tester.ensureVisible(find.text('기다리는 중 1'));
    await settle(tester);
    await tester.tap(find.text('기다리는 중 1'));
    await settle(tester);
    await tester.tap(find.text('취소'));
    await settle(tester);
    await tester.tap(find.text('취소하기'));
    await settle(tester);
    expect(await s.balance('k'), 32);
    await tester.tap(find.text('하트 내역'));
    await settle(tester);
    expect(find.textContaining('취소해서 돌아옴'), findsOneWidget);
    await shot(tester, 'e_history');
    await finish(tester);
  });

  testWidgets('부모가 소원을 들어주면 아이 오늘 화면에서 한 번 축하한다', (tester) async {
    late String order;
    final s = await open(
      tester,
      '엄마',
      seed: (s) async {
        await history(s);
        order = await s.requestWish('k', 'wi_s1', by: '아들');
      },
    );
    await shot(tester, 'f_request');
    await tester.tap(find.text('들어줬어요'));
    await settle(tester);
    await tester.tap(find.text('들어줬어요').last);
    await settle(tester);
    expect((await s.db.select(s.db.wishOrders).get()).single.status, 'done');
    expect(await s.balance('k'), 7);
    expect(order, isNotEmpty);
    await finish(tester);

    await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await history(s);
        await s.fulfillWish(await s.requestWish('k', 'wi_s1', by: '아들'), by: '엄마');
      },
    );
    await tester.tap(find.text('소원이 이루어졌어!'));
    await settle(tester);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.text('소원이 이루어졌어!'), findsNothing);
    await finish(tester);
  });

  testWidgets('가족회의: 한 주를 같이 보고 미뤄 둔 제안을 정한다', (tester) async {
    late String idea;
    final s = await open(
      tester,
      '엄마',
      seed: (s) async {
        await history(s);
        await s.saveNote('k', kind: 'brag', message: '동생이랑 나눠 먹었어', power: 6, by: '아들');
        idea = await s.saveNote('k', kind: 'suggest', message: '화분에 물 주기', by: '아들');
        await s.markSeen('k', idea, reply: suggestLaterReply, by: '아빠');
      },
    );
    await tab(tester, '가족회의');
    await tester.tap(find.text('한 주 기록'));
    await settle(tester);
    expect(find.text('이번 주 점검표'), findsOneWidget);
    expect(find.text('동생이랑 나눠 먹었어'), findsOneWidget);
    await shot(tester, 'm1_meeting');
    // 지난주는 7일이 다 지났으므로 빠진 할 일이 꼭 있다(4일에 한 번만 다 했다)
    await tester.tap(find.text('지난주'));
    await settle(tester);
    expect(find.text('지난주 점검표'), findsOneWidget);
    expect(find.textContaining('가장 많이 빠진 할 일'), findsOneWidget);
    await tester.ensureVisible(find.text('지난주 점검표'));
    await settle(tester);
    await shot(tester, 'm2_meeting');
    await tester.ensureVisible(find.text('같이 정하기 1'));
    await tester.tap(find.text('같이 정하기 1'));
    await settle(tester);
    await tester.ensureVisible(find.text('지금 가진 하트'));
    await settle(tester);
    await shot(tester, 'm3_meeting');
    await tester.ensureVisible(find.text('정하기'));
    await settle(tester);
    await tester.tap(find.text('정하기'));
    await settle(tester);
    await tester.tap(find.text('할 일에 넣기'));
    await settle(tester);
    await tester.tap(find.text('추가'));
    await settle(tester);
    expect((await s.tasksFor('k', DateTime.now())).last.title, '화분에 물 주기');
    expect(find.text('같이 정할 제안'), findsNothing);
    await finish(tester);
  });

  testWidgets('졸업한 할 일은 내 기록에 블록으로 쌓인다', (tester) async {
    await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await history(s);
        for (final t in (await s.tasksFor('k', DateTime.now())).take(2)) {
          await s.graduateTask(t, by: '엄마');
        }
      },
    );
    await tab(tester, '내 기록');
    await tester.ensureVisible(find.text('습관 졸업'));
    await settle(tester);
    expect(find.text('블록 2개'), findsOneWidget);
    await tester.drag(find.byType(HeartBody), const Offset(0, -400));
    await settle(tester);
    await shot(tester, 'm4_blocks');
    await finish(tester);
  });

  testWidgets('또 한 일: 새로 적으면 다음엔 한 번 눌러 적고, 다시 누르면 지워진다', (tester) async {
    final today = dayOf(DateTime.now());
    final s = await open(
      tester,
      AppSettings.childRole,
      seed: (s) => s.addDid(
        'k',
        DateTime(today.year, today.month, today.day - 3),
        message: '내 컵을 스스로 씻었어',
        power: 1,
        by: '아이',
        isParent: true,
      ),
    );
    Future<List<HeartNote>> dids() async => [
      for (final n in await s.db.select(s.db.heartNotes).get())
        if (n.kind == 'did' && n.deletedAt == null && !n.date.isBefore(today)) n,
    ];
    await tester.tap(find.text('+ 또 한 일'));
    await settle(tester);
    await shot(tester, 'd1_sheet');
    // 전에 한 일은 누르면 바로 적히고, 다시 누르면 지워진다
    await tester.tap(find.text('내 컵을 스스로 씻었어'));
    await settle(tester);
    expect((await dids()).single.power, 1);
    await tester.tap(find.text('내 컵을 스스로 씻었어'));
    await settle(tester);
    expect(await dids(), isEmpty);
    // 새로 적기: 글을 보고 힘을 골라 둔다
    await tester.enterText(find.byType(TextField), '게임하기 전에 방 정리 먼저 했어');
    await settle(tester);
    await shot(tester, 'd2_new');
    await tester.ensureVisible(find.text('적기'));
    await tester.tap(find.text('적기'));
    await settle(tester);
    expect((await dids()).single.power, HeartPower.first.no);
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    // 힘 탭에도 나오고, 거기서도 한 번에 지우고 적는다
    await tester.tap(find.text('먼저').first);
    await settle(tester);
    await shot(tester, 'd3_tab');
    expect(find.text('게임하기 전에 방 정리 먼저 했어'), findsOneWidget);
    await tester.tap(find.text('게임하기 전에 방 정리 먼저 했어'));
    await settle(tester);
    expect(await dids(), isEmpty);
    await tester.tap(find.text('되돌리기'));
    await settle(tester);
    expect(await dids(), hasLength(1));
    expect(await s.balance('k'), 0); // 적는 것만으로 하트가 생기지 않는다
    await finish(tester);
  });

  testWidgets('부모: 안 한 일과 한 일이 모두 보이고, 한 일을 누르면 칭찬 카드를 쓴다', (tester) async {
    await open(
      tester,
      '엄마',
      seed: (s) async {
        await full(s);
        final day = dayOf(DateTime.now());
        final first = (await s.db.select(s.db.heartTasks).get()).firstWhere(
          (t) => t.title == '방 정리하기',
        );
        await s.check('k', day, first.id, by: '아이', isParent: true);
      },
    );
    expect(find.textContaining('아직 안 한 일'), findsOneWidget);
    expect(find.text('한 일 1'), findsOneWidget);
    expect(find.text('체크한 일이 없어요.'), findsNothing);
    await shot(tester, 'p_day');
    await tester.ensureVisible(find.text('방 정리하기').first);
    await settle(tester);
    await tester.tap(find.text('방 정리하기').first);
    await settle(tester);
    expect(find.text('오늘 · 방 정리하기'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('부모: 아이 기록은 네 화면을 보기만 한다', (tester) async {
    final s = await open(tester, '아빠', seed: full);
    final before = (await s.db.select(s.db.heartChecks).get()).length;
    await tab(tester, '아이 기록');
    await shot(tester, 'p_child_today');
    await tester.ensureVisible(find.text('방 정리하기').first);
    await settle(tester);
    await tester.tap(find.text('방 정리하기').first);
    await settle(tester);
    expect(find.text('보기만 할 수 있어요. 아이 폰에서 해요.'), findsOneWidget);
    expect((await s.db.select(s.db.heartChecks).get()).length, before);
    expect(find.text('+ 또 한 일'), findsNothing);
    for (final (t, name) in const [
      ('내 기록', 'p_child_record'),
      ('이야기', 'p_child_story'),
      ('하트 가게', 'p_child_shop'),
    ]) {
      await tester.tap(find.text(t).first);
      await settle(tester);
      await shot(tester, name);
      expect(tester.takeException(), isNull, reason: t);
    }
    await finish(tester);
  });

  testWidgets('부모: 아이가 따로 적은 일로 칭찬 카드를 쓴다', (tester) async {
    final today = DateTime.now();
    await open(
      tester,
      '엄마',
      seed: (s) =>
          s.addDid('k', today, message: '할머니께 먼저 전화했어', power: 3, by: '아이', isParent: true),
    );
    await tester.tap(find.text('할머니께 먼저 전화했어'));
    await settle(tester);
    expect(find.text('오늘 · 할머니께 먼저 전화했어'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('내 기록 그래프: 이번 주·지난주·이번 달을 넘겨 보고, 힘을 누르면 무엇을 했는지 나온다', (tester) async {
    await open(tester, AppSettings.childRole, seed: history);
    await tab(tester, '내 기록');
    expect(find.text('할 일을 이만큼 해냈어'), findsOneWidget);
    await shot(tester, 'g1_week');
    await tester.tap(find.text('지난주').first);
    await settle(tester);
    await shot(tester, 'g2_last');
    await tester.tap(find.text('이번 달').first);
    await settle(tester);
    await shot(tester, 'g3_month');
    await tester.ensureVisible(find.text('스스로').first);
    await tester.tap(find.text('스스로').first);
    await settle(tester);
    expect(find.text('스스로 하기'), findsOneWidget);
    await shot(tester, 'g4_power');
    await finish(tester);
  });

  testWidgets('이야기 책: 종류별로 보고, 낱말로 찾고, 넘겨 읽는다', (tester) async {
    final today = DateTime.now();
    DateTime ago(int n) => DateTime(today.year, today.month, today.day - n, 18);
    await open(
      tester,
      AppSettings.childRole,
      seed: (s) async {
        await s.saveActivity('k', type: 'english', body: "I can't stop. It is fun.", now: ago(40));
        final id = await s.saveActivity(
          'k',
          type: 'reading',
          title: bookTitle('어린 왕자', 5),
          body: '여우가 나오는 장면이 좋았어',
          now: ago(3),
        );
        await s.markSeen('k', id, reply: '나도 그 장면이 좋아', by: '엄마');
        await s.saveActivity(
          'k',
          type: 'reading',
          title: bookTitle('무지개 물고기', 4),
          body: '비늘',
          now: ago(2),
        );
        await s.saveActivity(
          'k',
          type: 'mind',
          title: mindTitle('신나', null),
          body: '눈이 왔어',
          now: ago(1),
        );
        await s.saveNote('k', kind: 'brag', message: '줄넘기 스무 번', by: '아이', now: ago(0));
      },
    );
    await tab(tester, '이야기');
    await tester.ensureVisible(find.text('5개 모두 보기'));
    await settle(tester);
    await shot(tester, 'k0_story');
    await tester.tap(find.text('5개 모두 보기'));
    await settle(tester);
    expect(find.textContaining('이런 날도 있었어'), findsOneWidget);
    await shot(tester, 'k1_book');
    await tester.enterText(find.byType(TextField), '여우');
    await settle(tester);
    expect(find.text('여우가 나오는 장면이 좋았어'), findsOneWidget);
    expect(find.text('눈이 왔어'), findsNothing);
    await tester.tap(find.byTooltip('지우기'));
    await settle(tester);
    await tester.tap(find.text('영어 일기 1'));
    await settle(tester);
    expect(find.text('일기 1편, 낱말 6개'), findsOneWidget);
    await tester.tap(find.text('독서 기록 2'));
    await settle(tester);
    expect(find.text('책 2권, 별 다섯 개는 1번'), findsOneWidget);
    await shot(tester, 'k2_shelf');
    await tester.tap(find.text('무지개 물고기'));
    await settle(tester);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('고치기'), findsOneWidget); // 아직 부모가 안 본 이야기
    await tester.tap(find.byTooltip('더 옛날 이야기'));
    await settle(tester);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('나도 그 장면이 좋아'), findsOneWidget);
    expect(find.text('고치기'), findsNothing);
    await shot(tester, 'k3_read');
    await finish(tester);
  });

  testWidgets('추천 소원: 누르면 가게에 들어가고 다시 누르면 빠진다', (tester) async {
    final s = await open(tester, '엄마');
    await tab(tester, '할 일·소원');
    await tester.tap(find.text('소원'));
    await settle(tester);
    await tester.tap(find.text('추천 소원'));
    await settle(tester);
    Future<List<Wish>> live() async => [
      for (final w in await s.db.select(s.db.wishes).get())
        if (w.deletedAt == null && w.enabled) w,
    ];
    await tester.tap(find.text('업어 주기 이용권'));
    await settle(tester);
    expect((await live()).single.price, 10);
    await shot(tester, 'w1_ideas');
    await tester.tap(find.text('업어 주기 이용권'));
    await settle(tester);
    expect(await live(), isEmpty);
    await tester.tap(find.text('업어 주기 이용권'));
    await settle(tester);
    expect(await live(), hasLength(1));
    await finish(tester);
  });

  test('추천 소원: 열쇠가 겹치지 않고 가격은 여섯 칸, 그림은 아는 것만', () {
    final all = [for (final (_, list) in wishIdeas) ...list];
    expect({for (final i in all) i.key}, hasLength(all.length));
    expect({for (final i in all) i.title}, hasLength(all.length));
    for (final i in all) {
      expect(HeartRules.wishPrices, contains(i.price), reason: i.title);
      expect(wishIcons, contains(i.icon), reason: i.title);
    }
  });

  testWidgets('부모: 소원을 한 번에 넣고, 하나 추가한다', (tester) async {
    final s = await open(tester, '엄마');
    await tab(tester, '할 일·소원');
    await tester.tap(find.text('소원'));
    await settle(tester);
    await tester.tap(find.text('소원 한 번에 넣기'));
    await settle(tester);
    await shot(tester, 'g_wishes');
    await tester.ensureVisible(find.text('소원 추가'));
    await settle(tester);
    await tester.tap(find.text('소원 추가'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '둘이 산책하기');
    await tester.tap(find.text('25개'));
    await tester.tap(find.byWidgetPredicate((w) => w is PixelIcon && w.name == 'movie_screen'));
    await settle(tester);
    await shot(tester, 'h_wish_form');
    await tester.tap(find.text('추가'));
    await settle(tester);
    final all = await s.db.select(s.db.wishes).get();
    expect(all, hasLength(HeartService.wishStarters.length + 1));
    final added = all.singleWhere((w) => w.title == '둘이 산책하기');
    expect((added.price, added.icon), (25, 'movie_screen'));
    await finish(tester);
  });

  testWidgets('글씨를 키운 폰·플립 접힘 폭·폴드 펼침에서도 넘치지 않는다', (tester) async {
    for (final (size, scale) in const [
      (Size(320, 640), 1.0),
      (Size(360, 740), 1.3),
      (Size(720, 760), 1.0),
    ]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, AppSettings.childRole, seed: full, size: size);
      await shot(tester, 'x_${size.width.toInt()}_$scale');
      await tab(tester, '이야기');
      for (final kind in ['영어 일기', '독서 기록', '마음 일기']) {
        await tester.tap(find.text(kind));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$kind $size $scale');
        await tester.binding.handlePopRoute();
        await settle(tester);
      }
      await finish(tester);
      await open(tester, AppSettings.childRole, seed: history, size: size);
      await tab(tester, '내 기록');
      await shot(tester, 'y_${size.width.toInt()}_$scale');
      await tab(tester, '하트 가게');
      await finish(tester);
      await open(tester, '엄마', seed: full, size: size);
      await tab(tester, '할 일·소원');
      await tester.tap(find.text('소원'));
      await settle(tester);
      await tab(tester, '가족회의');
      await finish(tester);
    }
  });

  testWidgets('칭찬하기: 보통 폰에서 한 화면쯤이고, 새 화면들이 작은 폰·큰 글씨에서 넘치지 않는다', (tester) async {
    final monday = mondayOf(DateTime.now());
    Future<void> seed(HeartService s) async {
      await history(s);
      await full(s);
      final id = await s.saveActivity('k', type: 'mind', body: '친구가 연필을 빌려줘서 고마웠다');
      await s.addComment('k', id, '정말 고마웠겠다. 다음에 우리도 빌려주자', by: '아빠', isParent: true);
      await s.savePitch(
        'k',
        monday,
        const WeekPitch(
          say: '다음 주에는 줄넘기를 더 할 거야',
          picks: ['동생이 울 때 옆에 앉아서 끝까지 이야기를 들어 줬어'],
          why: {'동생이 울 때 옆에 앉아서 끝까지 이야기를 들어 줬어': '처음에는 어려웠지만 천천히 물어봤어'},
        ),
        by: '아들',
      );
      await s.saveFeedback('k', monday, '끝까지 들어 준 게 고마웠어', by: '아빠');
      await s.saveWeekendGift('k', monday, ['마인크래프트 하기', '앱 만들기'], by: '아빠');
    }

    await open(tester, '엄마', seed: seed, size: const Size(393, 850));
    await shot(tester, 'pr_today');
    expect(bodyScroll(tester).maxScrollExtent, lessThan(420));
    await finish(tester);

    for (final (size, scale) in [(const Size(320, 640), 1.0), (const Size(360, 740), 1.3)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, '엄마', seed: seed, size: size);
      expect(tester.takeException(), isNull, reason: '칭찬하기 $size $scale');
      for (final t in ['어제', '보낸 카드']) {
        await tester.ensureVisible(find.text(t).first);
        await tester.tap(find.text(t).first);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$t $size $scale');
      }
      await tab(tester, '가족회의');
      await shot(tester, 'pm_${size.width.toInt()}');
      expect(tester.takeException(), isNull, reason: '가족회의 $size $scale');
      await finish(tester);

      await open(tester, AppSettings.childRole, seed: seed, size: size);
      final nav = Navigator.of(tester.element(find.byType(HeartBody).first));
      final ref = ProviderScope.containerOf(tester.element(find.byType(HeartShell)));
      final ids = [for (final x in ref.read(storiesProvider('k'))) x.id];
      for (final (name, page) in [
        ('준비', const PitchPage(childId: 'k')),
        ('발표', PitchShowPage(childId: 'k', monday: monday)),
        ('쿠폰함', const CouponBoxPage(childId: 'k')),
        ('읽기', StoryReadPage(childId: 'k', ids: ids, start: 0)),
      ]) {
        nav.push(MaterialPageRoute<void>(builder: (_) => page));
        await settle(tester);
        await shot(tester, 'n_${name}_${size.width.toInt()}');
        expect(tester.takeException(), isNull, reason: '$name $size $scale');
        if (name == '발표') {
          for (var i = 0; i < 3; i++) {
            await tester.tap(find.byTooltip('다음 장'));
            await settle(tester);
            expect(tester.takeException(), isNull, reason: '발표 $i $size $scale');
          }
        }
        nav.pop();
        await settle(tester);
      }
      await finish(tester);
    }
  });

  test('스티커 도감: 판마다 열두 장, 그림이 모두 있고, 하루 세 개까지 센다', () {
    final all = [for (final p in stickerPages) ...p.stickers];
    expect(stickerPages.every((p) => p.stickers.length == 12), isTrue);
    expect({for (final s in all) s.id}, hasLength(stickerCountOnce));
    expect(stickerFacts.keys, all.skip(36).map((s) => s.id)); // 새 세트에는 모두 한 줄이 있다
    for (final s in all) {
      expect(File('assets/heart/stickers/${s.id}.svg').existsSync(), isTrue, reason: s.id);
    }
    DateTime at(int day, int hour) => DateTime(2026, 9, day, hour);
    expect(stickerCount([]), 0);
    expect(stickerCount([for (var h = 0; h < 5; h++) at(1, h), at(3, 1)]), 4);
    expect(stickerCount([for (var d = 0; d < 400; d++) at(1 + d, 9)]), stickerMax);

    // 세트를 고르기 전에는 차례대로, 고른 뒤에는 고른 것만 더해진다.
    expect(StickerBook(earned: 40).count, 40);
    expect(StickerBook(earned: 40).waiting, 0);
    final b = StickerBook(earned: 42, base: 40, picks: ['hg_owl']);
    expect(
      (b.count, b.waiting, b.has('hg_owl'), b.current?.title),
      (41, 1, true, stickerPages[6].title),
    );
    // 이야기를 지워도 모은 스티커는 남는다.
    expect(StickerBook(earned: 10, base: 40, picks: ['hg_owl']).count, 41);
    final full = StickerBook(earned: stickerMax + 9, base: 96, picks: ['acorn*']);
    expect((full.gold, full.left(stickerPages[0]).length), (true, 11));
  });

  group('날마다 바뀌는 글', () {
    test('같은 날은 같고, 다음 날은 다르고, 힘이 날마다 바뀐다', () {
      final d = DateTime(2026, 12, 22);
      expect(pickOfDay(dailyQuestions, d), pickOfDay(dailyQuestions, DateTime(2026, 12, 22, 23)));
      for (var i = 0; i < 60; i++) {
        final a = DateTime(2026, 12, 1 + i), b = DateTime(2026, 12, 2 + i);
        expect(pickOfDay(dailyQuestions, a), isNot(pickOfDay(dailyQuestions, b)));
        expect(pickOfDay(dailyChallenges, a).$1, isNot(pickOfDay(dailyChallenges, b).$1));
      }
      expect(dailyQuestions.toSet(), hasLength(dailyQuestions.length));
    });

    test('기분·질문·별점·도전을 합쳤다가 그대로 나눈다', () {
      expect(splitMindTitle(mindTitle('신나', 'A · B?')), (mood: '신나', question: 'A · B?'));
      expect(splitMindTitle(mindTitle(null, '뭐야?')), (mood: null, question: '뭐야?'));
      expect(splitMindTitle(mindTitle('화나', null)), (mood: '화나', question: null));
      expect(splitMindTitle(null), (mood: null, question: null));
      for (var i = 0; i <= 5; i++) {
        expect(splitBookTitle(bookTitle('어린 왕자', i)), (book: '어린 왕자', stars: i));
      }
      expect(splitBookTitle(bookTitle('', 3)), (book: '', stars: 3));
      expect(splitChallenge('그냥 글'), (text: '그냥 글', challenge: null));
    });
  });

  group('데이터', () {
    late HeartService s;
    final now = DateTime(2026, 9, 9, 18); // 수요일

    setUp(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
      s = HeartService(db);
    });

    test('기본 할 일 넣기는 두 번 눌러도 한 벌', () async {
      await s.addStarters('k', by: '엄마', now: now);
      await s.addStarters('k', by: '아빠', now: now);
      expect(await s.tasksFor('k', now), hasLength(startersOn(now)));
    });

    test('같은 소원을 기다리는 중에는 또 신청할 수 없다', () async {
      await s.addWishStarters(by: '엄마');
      await s.addWishStarters(by: '아빠');
      expect(await s.db.select(s.db.wishes).get(), hasLength(HeartService.wishStarters.length));
      await s.praise('k', message: '잘했어', hearts: 30, by: '엄마');
      final order = await s.requestWish('k', 'wi_s0', by: '아들');
      await expectLater(s.requestWish('k', 'wi_s0', by: '아들'), throwsA(isA<HeartRefused>()));
      await s.fulfillWish(order, by: '엄마');
      await s.requestWish('k', 'wi_s0', by: '아들');
      expect(await s.balance('k'), 10);
    });

    test('가장 많이 빠진 할 일: 같은 횟수면 함께 나온다', () {
      DayTask t(String id) => DayTask(id: id, title: id, group: 'basic');
      final all = [t('밥'), t('가방'), t('방')];
      final r = mostMissed([
        (all, {'밥'}),
        (all, {'밥', '방'}),
        (all, {'밥', '가방'}),
      ]);
      expect(r.count, 2);
      expect(r.titles, ['가방', '방']);
      expect(
        mostMissed([
          (all, {'밥', '가방', '방'}),
        ]).count,
        0,
      );
    });

    test('바로잡기로 하트가 0보다 작아지지 않는다', () async {
      await s.praise('k', message: '잘했어', hearts: 5, by: '엄마');
      await expectLater(s.fix('k', -6, reason: '잘못 눌렀어요', by: '엄마'), throwsA(isA<HeartRefused>()));
      await s.fix('k', -5, reason: '두 번 눌렀어요', by: '엄마');
      expect(await s.balance('k'), 0);
    });

    test('룰렛: 하트 없이 일주일 두 번까지, 다음 주에 다시 열린다', () async {
      Future<int> spin(DateTime at) => s.spin('k', by: '아들', random: _Always(1), now: at);
      await expectLater(spin(now), throwsA(isA<HeartRefused>())); // 아직 안 켰다
      await s.addSpinStarters(by: '엄마');
      await s.addSpinStarters(by: '아빠');
      expect(await s.db.select(s.db.wishes).get(), hasLength(HeartService.spinStarters.length));
      await spin(now);
      await spin(now);
      await expectLater(spin(now), throwsA(isA<HeartRefused>()));
      await spin(now.add(const Duration(days: 7)));
      expect(await s.balance('k'), 0);
      expect(await s.db.select(s.db.heartLedger).get(), isEmpty);
    });

    test('룰렛 선물은 아이가 취소할 수 없고, 부모가 미루면 한 번 더 할 수 있다', () async {
      await s.addSpinStarters(by: '엄마');
      Future<int> spin() => s.spin('k', by: '아들', random: _Always(1), now: now);
      await spin();
      final id = (await s.db.select(s.db.wishOrders).get()).single.id;
      await expectLater(s.cancelWish(id, by: '아들'), throwsA(isA<HeartRefused>()));
      await s.rejectWish(id, by: '엄마');
      await spin();
      await spin();
      await expectLater(spin(), throwsA(isA<HeartRefused>()));
      expect(await s.db.select(s.db.wishOrders).get(), hasLength(3));
      expect(await s.balance('k'), 0);
    });

    test('켜 둔 게임 선물을 새 목록에 맞추되, 뺀 것과 직접 넣은 것은 그대로 둔다', () async {
      Future<void> old(String id, String title, {bool gone = false}) => s.db
          .into(s.db.wishes)
          .insert(
            WishesCompanion.insert(
              id: id,
              title: title,
              price: 0,
              enabled: const Value(false),
              updatedAt: Value(now),
              deletedAt: Value(gone ? now : null),
            ),
          );
      await old('sg_s0', '저녁 메뉴 고르기');
      await old('sg_s1', '보드게임 한 판 같이 하기');
      await old('sg_s2', '15분 늦게 자기');
      await old('sg_s3', '간식 하나 고르기');
      await old('sg_s4', '엄마 아빠와 둘이 산책', gone: true);
      await old('mine', '저녁 메뉴 고르기');
      for (var i = 0; i < 2; i++) {
        await s.seedStarters('k', now: now); // 여러 번 열어도 같다
      }
      final rows = await s.db.select(s.db.wishes).get();
      expect(
        {for (final w in rows.where(HeartService.isSpinGift)) w.id: w.title},
        {
          'sg_s2': '잠자는 시간 10분 연장권',
          'sg_s3': '간식 하나 고르기',
          'sg_s5': '아빠 코스터 1회권',
          'sg_s6': '차에서 들을 노래 정하기',
          'sg_s7': '모험 놀이 아빠 이용권',
          'sg_s8': '댄스타임 10분',
          'mine': '저녁 메뉴 고르기',
        },
      );
      expect(
        rows.singleWhere((w) => w.id == 'sg_s2').updatedAt,
        now.add(const Duration(seconds: 1)),
      );
      // 새 선물을 빼면 다시 생기지 않는다
      await s.deleteWish('sg_s5', by: '엄마');
      await s.seedStarters('k', now: now);
      expect(
        (await s.db.select(s.db.wishes).get()).singleWhere((w) => w.id == 'sg_s5').deletedAt,
        isNotNull,
      );
    });

    test('할인권: 한 번만 쓰고, 신청을 취소하면 하트와 함께 돌아온다', () async {
      await s.addSpinStarters(by: '엄마');
      await s.addWishStarters(by: '엄마');
      await s.praise('k', message: '잘했어', hearts: 45, by: '엄마');
      await s.spin('k', by: '아들', random: _Always(3)); // 5개 할인권
      final coupon = (await s.db.select(s.db.wishOrders).get()).single;
      expect((coupon.status, coupon.priceAtOrder), ('coupon', 5));
      final order = await s.requestWish('k', 'wi_s0', by: '아들', couponId: coupon.id);
      expect(await s.balance('k'), 40); // 10개짜리를 5개에
      await expectLater(
        s.requestWish('k', 'wi_s2', by: '아들', couponId: coupon.id),
        throwsA(isA<HeartRefused>()),
      );
      await s.cancelWish(order, by: '아들');
      expect(await s.balance('k'), 45);
      final again = await s.requestWish('k', 'wi_s2', by: '아들', couponId: coupon.id);
      expect(await s.balance('k'), 0);
      await s.fulfillWish(again, by: '엄마');
      final rows = await s.db.select(s.db.wishOrders).get();
      expect(rows.singleWhere((o) => o.id == coupon.id).status, 'used');
    });

    test('졸업하면 목록에서 빠지고 하트 없는 축하 카드가 한 장만 간다', () async {
      await s.saveTask('k', title: '양치하기', by: '엄마', now: now);
      final task = (await s.tasksFor('k', now)).single;
      await s.graduateTask(task, by: '엄마', now: now);
      await s.graduateTask(task, by: '아빠', now: now);
      expect(await s.tasksFor('k', now), isEmpty);
      final note = (await s.db.select(s.db.heartNotes).get()).single;
      expect((note.kind, note.ledgerId), ('praise', null));
      expect(await s.balance('k'), 0);
    });

    test('봤어요는 대상마다 하나, 처음 날짜를 지킨다', () async {
      final id = await s.saveNote('k', kind: 'brag', message: '했다', by: '아들', now: now);
      await s.markSeen('k', id, by: '엄마', now: now);
      await s.markSeen('k', id, reply: '멋져', by: '아빠', now: DateTime(2026, 10, 2));
      final seen = (await s.db.select(s.db.heartNotes).get()).singleWhere((n) => n.kind == 'seen');
      expect((seen.id, seen.message, seen.author, seen.date), ('hs_$id', '멋져', '아빠', now));
    });

    test('화면 목록: 지난 날은 남겨 둔 그대로, 오늘은 지금 할 일', () async {
      final id = await s.saveTask('k', title: '옛 이름', power: 2, by: '엄마', now: now);
      await s.check('k', now, id, by: '아들', now: now);
      await s.deleteTask(id, by: '엄마', now: now);
      await s.saveTask('k', title: '새 일', by: '엄마', now: now);
      final tasks = await s.tasksFor('k', now);
      final day = (await s.db.select(s.db.heartDays).get()).single;
      List<String> view(DateTime today) => HeartService.viewTasks(
        date: now,
        today: today,
        tasks: tasks,
        day: day,
        done: {id},
      ).map((t) => '${t.title}/${t.power}').toList();
      expect(view(now), ['새 일/null', '옛 이름/2']);
      expect(view(DateTime(2026, 9, 12)), ['옛 이름/2']);
    });
  });
}
