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
import 'package:son_allowance_app/screens/life_shell.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// 큰 파일은 다른 일꾼(isolate)이 읽어서 가짜 시간으로는 끝나지 않는다. 지도만 작은 글로 바꾼다.
class _Assets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      key.startsWith('assets/maps/') ? '<head><!--LIFE--></head>' : rootBundle.loadString(key);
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
  late JavaScriptChannelParams channel;
  _Nav? nav;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async => channel = params;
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

      page.channel.onMessageReceived(const JavaScriptMessage(message: '{"v":1,"done":{}}'));
      await settle();
      final saved = (await db.select(db.heartNotes).get()).where((n) => n.kind == 'map');
      expect(saved.length, owner == AppSettings.childRole ? 1 : 0);

      Future<NavigationDecision> go(String url) async =>
          page.nav!.ask(NavigationRequest(url: url, isMainFrame: true));
      expect(await go('http://example.com'), NavigationDecision.prevent);
      expect(await go('intent://x'), NavigationDecision.prevent);
      expect(await go('about:blank'), NavigationDecision.navigate);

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
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await tester.pump(const Duration(seconds: 10));
      await db.close();
    });
  }
}
