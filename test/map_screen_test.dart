import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/app.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/data/economy_topics.dart';
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:son_allowance_app/screens/map_screen.dart';
import 'package:son_allowance_app/screens/topic_explainer_screen.dart';
import 'package:son_allowance_app/services/heart_service.dart';
import 'package:son_allowance_app/theme/app_theme.dart';
import 'package:son_allowance_app/screens/video_screen.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// 큰 파일은 다른 일꾼(isolate)이 읽어서 가짜 시간으로는 끝나지 않는다. 지도만 작은 글로 바꾼다.
class _Assets extends CachingAssetBundle {
  static const maps = {
    'assets/maps/math.html',
    'assets/maps/science.html',
    'assets/maps/economy.html',
  };

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      maps.contains(key) ? '<head><!--LIFE--></head><body>$key</body>' : rootBundle.loadString(key);
}

/// 처음에는 파일을 읽지 못하거나([hang]이면 끝나지 않는다) 두 번째에는 되는 앱 파일
class _Broken extends _Assets {
  _Broken({required this.hang});
  final bool hang;
  int tries = 0;
  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (!key.startsWith('assets/maps/') || tries++ > 0) return super.loadString(key);
    return hang ? Completer<String>().future : Future.error(FlutterError('없는 파일'));
  }
}

/// 진짜 웹 화면 대신 앱이 보낸 것만 적어 둔다.
class _Web extends WebViewPlatform {
  final pages = <_Page>[];

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    pages.add(_Page(params));
    return pages.last;
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => _Nav(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(PlatformWebViewWidgetCreationParams params) =>
      _View(params);
}

class _Page extends PlatformWebViewController {
  _Page(super.params) : super.implementation();
  String html = '';
  bool canClose = false;
  final channels = <String, JavaScriptChannelParams>{};
  void say(String name, String message) =>
      channels[name]!.onMessageReceived(JavaScriptMessage(message: message));
  _Nav? nav;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      channels[params.name] = params;
  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async =>
      nav = handler as _Nav;
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async => this.html = html;
  @override
  Future<Object> runJavaScriptReturningResult(String script) async {
    final closed = canClose;
    canClose = false;
    return closed;
  }
}

class _Nav extends PlatformNavigationDelegate {
  _Nav(super.params) : super.implementation();
  late NavigationRequestCallback ask;
  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback callback) async => ask = callback;
}

class _View extends PlatformWebViewWidget {
  _View(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const Text('지도');
}

void main() {
  test('유튜브 영상 주소만 앱 안에서 연다', () {
    String? id(String url) => youtubeId(Uri.parse(url));
    expect(id('https://www.youtube.com/watch?v=8BbajgRW6Oo'), '8BbajgRW6Oo');
    expect(id('https://youtu.be/8BbajgRW6Oo'), '8BbajgRW6Oo');
    expect(id('http://www.youtube.com/watch?v=8BbajgRW6Oo'), isNull);
    expect(id("https://www.youtube.com/watch?v=');alert(1)"), isNull);
    expect(id('https://www.youtube.com/@channel'), isNull);
    expect(id('https://evil.com/watch?v=8BbajgRW6Oo'), isNull);
  });

  for (final owner in [AppSettings.childRole, '아빠']) {
    testWidgets('지도를 열고, 배운 만큼은 아이 폰에서만 남기고, 뒤로가기로 나온다 ($owner)', (tester) async {
      await initializeDateFormatting('ko_KR');
      await initializeDateFormatting('ko');
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final web = _Web();
      WebViewPlatform.instance = web;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await seedDemo(db, prefs);
      await prefs.setString('deviceOwner', owner);
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
      );
      Future<void> settle() async {
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
      }

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: DefaultAssetBundle(bundle: _Assets(), child: const AllowanceApp()),
        ),
      );
      await settle();
      expect(web.pages, isEmpty); // 누르기 전에는 만들지 않는다
      await tester.tap(find.byType(ModeSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Math'));
      await settle();
      expect(find.text('지도'), findsOneWidget);
      final page = web.pages.single;
      expect(page.html, contains('window.LIFE={"dark":false'));
      expect(page.html, contains('assets/maps/math.html'));

      page.say('LifeSave', '{"v":1,"done":{}}');
      await settle();
      final saved = (await db.select(db.heartNotes).get()).where((n) => n.kind == 'map');
      expect(saved.length, owner == AppSettings.childRole ? 1 : 0);

      // 장면을 다 만져 봐야 뽑기권을 받고, 부모 폰에서는 받지 않는다.
      Future<int> tickets() async =>
          (await db.select(db.heartNotes).get()).where((n) => n.kind == 'ticket').length;
      await HeartService(db).addSpinStarters(by: '엄마');
      final before = await tickets();
      for (final bad in ['깨진 글', '{"id":"../x","miss":[]}', '{"id":"play.nines","miss":[2]}']) {
        page.say('LifeDone', bad);
      }
      await settle();
      expect(await tickets(), before);
      page.say('LifeDone', '{"id":"play.nines","miss":[]}');
      await settle();
      expect(await tickets(), before + (owner == AppSettings.childRole ? 1 : 0));

      // 오늘 받았으면 놀아도 안 나온다고 알려 준다. 닫을 수 있고, 부모 폰에는 없다.
      const full = '오늘 뽑기권은 받았어. 오늘은 놀아도 안 나와!';
      expect(find.text(full), owner == AppSettings.childRole ? findsOneWidget : findsNothing);
      if (owner == AppSettings.childRole) {
        page.say('LifeDone', '{"id":"play.nines","miss":[]}');
        await settle();
        expect(find.text('이걸로는 뽑기권을 이미 받았어. 새로운 걸 해 봐!'), findsOneWidget);
        await tester.tap(find.byTooltip('알림 닫기'));
        await settle();
        expect(find.text(full), findsNothing);
      }

      Future<NavigationDecision> go(String url) async =>
          page.nav!.ask(NavigationRequest(url: url, isMainFrame: true));
      expect(await go('http://example.com'), NavigationDecision.prevent);
      expect(await go('intent://x'), NavigationDecision.prevent);
      expect(await go('about:blank'), NavigationDecision.navigate);

      // 영상은 앱 안에서 열리고, 그 화면에서 다른 곳으로 나가지 못한다.
      expect(await go('https://www.youtube.com/watch?v=8BbajgRW6Oo'), NavigationDecision.prevent);
      await settle();
      expect(find.byType(VideoPage), findsOneWidget);
      final video = web.pages.last;
      expect(video.html, contains("id='8BbajgRW6Oo'"));
      Future<NavigationDecision> out(String url, bool main) async =>
          video.nav!.ask(NavigationRequest(url: url, isMainFrame: main));
      expect(await out('https://www.youtube.com/', true), NavigationDecision.prevent);
      expect(await out('https://www.youtube-nocookie.com/embed/x', false), NavigationDecision.navigate);
      await tester.tap(find.text('크게 보기'));
      await settle();
      expect(find.text('크게 보기'), findsNothing);
      await tester.binding.handlePopRoute();
      await settle();
      expect(find.text('크게 보기'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle();
      expect(find.byType(VideoPage), findsNothing);
      expect(c.read(appModeProvider), AppMode.math);
      web.pages.removeLast();

      // 지도 안에서 닫을 것이 있으면 지도에 남고, 없으면 Heart로 간다.
      page.canClose = true;
      await tester.binding.handlePopRoute();
      await settle();
      expect(c.read(appModeProvider), AppMode.math);
      await tester.binding.handlePopRoute();
      await settle();
      expect(c.read(appModeProvider), AppMode.heart);

      await tester.tap(find.byType(ModeSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Math'));
      await settle();
      expect(web.pages.length, 1); // 다시 와도 보던 자리 그대로
      await tester.tap(find.byType(ModeSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Science'));
      await settle();
      expect(c.read(appModeProvider), AppMode.science);
      expect(web.pages.last.html, contains('assets/maps/science.html'));
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await tester.pump(const Duration(seconds: 10));
      await db.close();
    });
  }

  Future<(ProviderContainer, AppDatabase)> pumpMap(
    WidgetTester tester,
    String subject, {
    AssetBundle? bundle,
    String? owner,
  }) async {
    SharedPreferences.setMockInitialValues({'deviceOwner': ?owner});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
    );
    final app = MaterialApp(
      // 앱 테마는 글꼴을 인터넷에서 받으려 해서, 진짜 시간이 흐르는 이 테스트에서는 쓰지 않는다.
      home: Scaffold(body: MapWeb(childId: 'c1', subject: subject)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: bundle == null ? app : DefaultAssetBundle(bundle: bundle, child: app),
      ),
    );
    return (c, db);
  }

  Future<void> close(WidgetTester tester, ProviderContainer c, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 10));
    await db.close();
  }

  for (final (subject, title) in [('math', '수학 지도'), ('science', '과학'), ('economy', '경제')]) {
    testWidgets('앱에 든 진짜 $subject 파일이 끝까지 열린다', (tester) async {
      final web = _Web();
      WebViewPlatform.instance = web;
      late ProviderContainer c;
      late AppDatabase db;
      await tester.runAsync(() async {
        (c, db) = await pumpMap(tester, subject);
        for (var i = 0; i < 100 && find.text('지도').evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
        }
      });
      expect(find.text('지도'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final html = web.pages.single.html;
      expect(html, contains('window.LIFE={"dark":false'));
      expect(html, contains(title));
      expect(html.trimRight(), endsWith('</html>'));
      await close(tester, c, db);
    });
  }

  testWidgets('놀이터 하루 하나는 아이 폰에서만 켜진다', (tester) async {
    for (final (owner, paced) in [(AppSettings.childRole, true), ('아빠', false)]) {
      final web = _Web();
      WebViewPlatform.instance = web;
      await tester.runAsync(() async {
        final (c, db) = await pumpMap(tester, 'economy', owner: owner);
        for (var i = 0; i < 100 && web.pages.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
        }
        await tester.pumpWidget(const SizedBox());
        c.dispose();
        await db.close();
      });
      expect(web.pages.single.html.contains('"paced":true'), paced, reason: owner);
    }
  });

  for (final hang in [false, true]) {
    testWidgets('열다가 ${hang ? '멈춰도' : '실패해도'} 끝없이 돌지 않고 다시 열 수 있다', (tester) async {
      WebViewPlatform.instance = _Web();
      final (c, db) = await pumpMap(tester, 'math', bundle: _Broken(hang: hang));
      await tester.pump(const Duration(milliseconds: 100));
      if (hang) {
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pump(MapWebState.patience);
      }
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.text('다시 열기'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(find.text('지도'), findsOneWidget);
      await close(tester, c, db);
    });
  }

  test('경제상식과 짝지은 놀이가 모두 진짜로 있다', () {
    final html = File('assets/maps/economy.html').readAsStringSync();
    final topics = {for (final t in kEconomyTopics) t.id};
    for (final MapEntry(:key, :value) in economyPlays.entries) {
      expect(topics, contains(key));
      expect(html, contains('activities.$value='));
    }
  });

  testWidgets('경제상식 글에서 놀이를 바로 열고, 뒤로가기로 글에 돌아온다', (tester) async {
    final web = _Web();
    WebViewPlatform.instance = web;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedDemo(db, prefs);
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ],
    );
    Future<void> settle() async {
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    final topic = kEconomyTopics.firstWhere((t) => t.id == 'game_items');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: DefaultAssetBundle(
          bundle: _Assets(),
          child: MaterialApp(theme: buildLightTheme(), home: TopicExplainerScreen(topic: topic)),
        ),
      ),
    );
    await settle();
    await tester.tap(find.text('직접 만져 보며 알아보기'));
    await settle();
    expect(web.pages.single.html, contains('"open":"gacha"'));
    expect(web.pages.single.html, contains('assets/maps/economy.html'));
    web.pages.single.canClose = true;
    await tester.binding.handlePopRoute();
    await settle();
    expect(find.byType(EconomyPlayScreen), findsOneWidget); // 놀이 안에서 닫을 것이 있었다
    await tester.binding.handlePopRoute();
    await settle();
    expect(find.byType(EconomyPlayScreen), findsNothing);
    expect(find.byType(TopicExplainerScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 10));
    await db.close();
  });
}
