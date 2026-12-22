import 'dart:io';
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/heart_prompts.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/heart/heart_shell.dart';
import 'package:son_allowance_app/screens/heart/heart_widgets.dart';
import 'package:son_allowance_app/screens/heart/story_screen.dart';
import 'package:son_allowance_app/services/heart_calc.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/theme/app_theme.dart';

/// 아이 '오늘'·'이야기', 부모 '칭찬하기'·'할 일·소원'를 일반 폰 크기(360×740)에서 써 본다.
///
/// 화면을 그림으로 보고 싶으면(윈도우): SHOT_DIR=<폴더> flutter test test/heart_screens_test.dart
/// (그림은 나오지만, 테스트가 인터넷 글꼴을 못 받아 실패로 표시된다. 결과는 SHOT_DIR 없이 볼 것)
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
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
    );
    await settle(tester);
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

    // 글을 쓰던 중에 바꿔도 바로 부모 화면으로 간다
    await tab(tester, '이야기');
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
    for (final t in ['오늘', '기본 할 일', '0 / 4', '방 정리하기', '20:30', '오늘의 도전', '사이', '내 돈', '새 칭찬 카드 1장']) {
      expect(find.text(t), findsWidgets, reason: t);
    }
    expect(find.text('1개'), findsOneWidget); // 마음 헤아리기 자랑
    await shot(tester, '1_today');
    expect(bodyScroll(tester).maxScrollExtent, 0);
    await finish(tester);
  });

  testWidgets('오늘: 체크하고, 다 하면 그 주 첫날은 크게 축하한다', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: full);
    final titles = ['밥 잘 먹기', '가방 정리하기', '방 정리하기', '양치하고 샤워하고 자기'];
    for (final t in titles) {
      await tester.tap(find.text(t));
      await settle(tester);
    }
    expect(await s.mark('k', DateTime.now()), DayMark.full);
    expect(find.text('이번 주 첫 번째!'), findsOneWidget);
    await shot(tester, '2_cheer');
    await tester.tap(find.text('좋아!'));
    await settle(tester);
    expect(find.text('4 / 4'), findsOneWidget);
    // 다시 누르면 해제
    await tester.tap(find.text('밥 잘 먹기'));
    await settle(tester);
    expect(find.text('3 / 4'), findsOneWidget);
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

  testWidgets('마음 힘은 체크 대신 이야기로 이어진다', (tester) async {
    await open(tester, AppSettings.childRole, seed: full);
    await tester.tap(find.text('도전'));
    await settle(tester);
    expect(find.text('이야기 남기기'), findsOneWidget);
    expect(find.byType(TickMark), findsNWidgets(4)); // 뒤에 있는 기본 할 일 넷뿐
    await finish(tester);
  });

  testWidgets('오늘의 도전: 해 본 이야기를 남기면 들려줬어로 바뀐다', (tester) async {
    final s = await open(tester, AppSettings.childRole, seed: full);
    final (power, text) = pickOfDay(dailyChallenges, dayOf(DateTime.now()));
    await tester.tap(find.text('해 봤어 ›'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '생각보다 쉬웠어');
    await settle(tester);
    await shot(tester, '1c_challenge');
    await tester.tap(find.text('남기기'));
    await settle(tester);
    expect(find.text('들려줬어'), findsOneWidget);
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
    await tester.tap(find.text('남기기'));
    await settle(tester);
    expect(find.text('답했어! 내일 새 질문이 와.'), findsOneWidget);
    expect(find.text('축구할 때 웃었어'), findsOneWidget);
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
    await tester.tap(find.text('남기기'));
    await settle(tester);
    await tester.tap(find.text('마음 일기'));
    await settle(tester);
    await tester.tap(find.text('피곤해'));
    await settle(tester);
    await tester.tap(find.text('남기기'));
    await settle(tester);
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
    await tester.tap(find.text('남기기'));
    await settle(tester);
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
    await tester.ensureVisible(find.widgetWithText(PillButton, '칭찬하기'));
    await settle(tester);
    await tester.tap(find.widgetWithText(PillButton, '칭찬하기'));
    await settle(tester);
    // 첫마디만으로는 보낼 수 없다(말이 끊긴 카드가 된다)
    await tester.tap(find.text('말 안 했는데 먼저 …'));
    await settle(tester);
    expect(
      tester.widget<PillButton>(find.widgetWithText(PillButton, '카드 보내기')).onPressed,
      isNull,
    );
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
    expect(find.text('새 이야기 1개'), findsNothing);
    await finish(tester);
  });

  testWidgets('자랑에 답할 때는 하트 칸이 없다', (tester) async {
    await open(
      tester,
      '아빠',
      seed: (s) => s.saveNote('k', kind: 'brag', message: '혼자 했어', power: 1, by: '아들'),
    );
    await tester.ensureVisible(find.widgetWithText(PillButton, '칭찬하기'));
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
    expect(await s.tasksFor('k', DateTime.now()), hasLength(HeartService.starters.length));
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
      await s.praise('k',
          message: '칭찬 $i번', hearts: i == 0 ? 0 : 8, power: 1 + i % 3, by: '엄마', now: ago(i));
    }
  }

  testWidgets('내 기록: 칭찬을 힘별로 모으고, 날짜를 누르면 그날이 나온다', (tester) async {
    await open(tester, AppSettings.childRole, seed: history);
    await tab(tester, '내 기록');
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
    await tester.ensureVisible(find.text('졸업한 습관 블록'));
    await settle(tester);
    expect(find.text('2개'), findsOneWidget);
    await tester.drag(find.byType(HeartBody), const Offset(0, -400));
    await settle(tester);
    await shot(tester, 'm4_blocks');
    await finish(tester);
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
    await settle(tester);
    await shot(tester, 'h_wish_form');
    await tester.tap(find.text('추가'));
    await settle(tester);
    final all = await s.db.select(s.db.wishes).get();
    expect(all, hasLength(HeartService.wishStarters.length + 1));
    expect(all.singleWhere((w) => w.title == '둘이 산책하기').price, 25);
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
      expect(await s.tasksFor('k', now), hasLength(HeartService.starters.length));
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
      expect(mostMissed([(all, {'밥', '가방', '방'})]).count, 0);
    });

    test('바로잡기로 하트가 0보다 작아지지 않는다', () async {
      await s.praise('k', message: '잘했어', hearts: 5, by: '엄마');
      await expectLater(
        s.fix('k', -6, reason: '잘못 눌렀어요', by: '엄마'),
        throwsA(isA<HeartRefused>()),
      );
      await s.fix('k', -5, reason: '두 번 눌렀어요', by: '엄마');
      expect(await s.balance('k'), 0);
    });

    test('마음 힘은 할 일로 못 넣는다', () {
      expect(
        () => s.saveTask('k', title: '배려하기', power: 3, by: '엄마'),
        throwsA(isA<HeartRefused>()),
      );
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
