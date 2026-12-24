import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/app_database.dart';
import '../providers/heart_provider.dart';
import '../providers/settings_provider.dart';
import 'life_shell.dart';
import 'settings_screen.dart';
import 'video_screen.dart';

/// 지도 파일에 밝기와 배운 만큼을 끼워 넣는다. 약속은 `docs/MAPS.md`.
String mapPage(String html, {required bool dark, String? state}) {
  Object saved = const <String, Object?>{};
  try {
    final decoded = jsonDecode(state ?? '{}');
    if (decoded is Map) saved = decoded;
  } on FormatException {
    // 깨진 기록이면 처음부터 시작한다.
  }
  final life = jsonEncode({'dark': dark, 'state': saved}).replaceAll('<', r'\u003c');
  return html.replaceFirst('<!--LIFE-->', '<script>window.LIFE=$life</script>');
}

/// 지도가 보낸 기록이 저장해도 되는 모양인지
bool isMapState(String message) {
  if (message.length > 60000) return false;
  try {
    return jsonDecode(message) is Map;
  } on FormatException {
    return false;
  }
}

/// 수학·과학 지도. 인터넷 없이 앱에 든 파일(`assets/maps/{과목}.html`)을 연다.
/// 아이가 푼 기록은 가족 동기화로 남고, 부모 폰에서는 보기만 하고 저장하지 않는다.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, required this.child, required this.mode, required this.active});
  final Child child;
  final AppMode mode;

  /// 지금 보이는 모드인지. 안 보이면 뒤로가기를 처리하지 않는다.
  final bool active;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  WebViewController? _web;
  bool? _dark;

  String get _subject => widget.mode.name;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_dark == dark) return;
    final first = _dark == null;
    _dark = dark;
    first ? _load() : _web?.runJavaScript('window.lifeDark && lifeDark($dark)');
  }

  Future<void> _load() async {
    final id = widget.child.id;
    final bundle = DefaultAssetBundle.of(context);
    final saved = await ref.read(heartServiceProvider).mapState(id, _subject);
    final html = await bundle.loadString('assets/maps/$_subject.html');
    if (!mounted) return;
    final web = WebViewController();
    await web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await web.setBackgroundColor(Colors.transparent);
    await web.addJavaScriptChannel('LifeSave', onMessageReceived: (m) => _save(m.message));
    await web.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (r) {
          final uri = Uri.tryParse(r.url);
          if (uri == null || !uri.isScheme('https')) {
            return uri?.scheme == 'about' || uri?.scheme == 'data'
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          }
          final video = youtubeId(uri);
          if (video != null) {
            // 아이 폰에서 유튜브가 막혀 있어도 볼 수 있게 앱 안에서 연다.
            if (mounted) {
              Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => VideoPage(id: video)));
            }
          } else {
            launchUrl(uri, mode: LaunchMode.externalApplication);
          }
          return NavigationDecision.prevent;
        },
      ),
    );
    await web.loadHtmlString(mapPage(html, dark: _dark!, state: saved));
    if (mounted) setState(() => _web = web);
  }

  void _save(String message) {
    final settings = ref.read(settingsProvider);
    if (!settings.isChild || !isMapState(message)) return;
    ref
        .read(heartServiceProvider)
        .saveMap(widget.child.id, _subject, message, by: settings.deviceOwner ?? '');
  }

  Future<void> _back() async {
    if (!widget.active) return;
    final closed = await _web?.runJavaScriptReturningResult(
      'window.lifeBack ? lifeBack() === true : false',
    );
    if (!mounted || closed == true || closed == 'true') return;
    ref.read(appModeProvider.notifier).state = AppMode.heart;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final web = _web;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        // 지도 바탕과 같은 색
        backgroundColor: dark ? const Color(0xFF141B32) : const Color(0xFFF3F7FF),
        appBar: LifeTopBar(
          child: widget.child,
          onSettings: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => SettingsPage(child: widget.child))),
        ),
        body: SafeArea(
          top: false,
          child: web == null
              ? const Center(child: CircularProgressIndicator())
              : WebViewWidget(controller: web),
        ),
      ),
    );
  }
}
