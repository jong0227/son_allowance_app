import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/app_database.dart';
import '../practice.dart';
import '../providers/heart_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/ticket_provider.dart';
import '../services/heart_calc.dart';
import '../services/heart_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ticket_strip.dart';
import '../widgets/ticket_toast.dart';
import 'life_shell.dart';
import 'settings_screen.dart';
import 'video_screen.dart';

/// 지도 파일에 밝기와 배운 만큼을 끼워 넣는다. 약속은 `docs/MAPS.md`.
/// [open]은 곧바로 열 놀이 id(경제 놀이터). [paced]면 놀이터를 하루에 놀이 하나만 연다.
String mapPage(String html, {required bool dark, String? state, String? open, bool paced = false}) {
  Object saved = const <String, Object?>{};
  try {
    final decoded = jsonDecode(state ?? '{}');
    if (decoded is Map) saved = decoded;
  } on FormatException {
    // 깨진 기록이면 처음부터 시작한다.
  }
  final life = jsonEncode({
    'dark': dark,
    'state': saved,
    'open': ?open,
    if (paced) 'paced': true,
  }).replaceAll('<', r'\u003c');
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

/// 앱에 든 지도 파일(`assets/maps/{과목}.html`)을 인터넷 없이 여는 웹 화면.
/// 아이가 해 본 기록은 가족 동기화로 남고, 부모 폰에서는 보기만 하고 저장하지 않는다.
class MapWeb extends ConsumerStatefulWidget {
  const MapWeb({super.key, required this.childId, required this.subject, this.open});
  final String childId;
  final String subject;
  final String? open;

  @override
  ConsumerState<MapWeb> createState() => MapWebState();
}

class MapWebState extends ConsumerState<MapWeb> {
  /// 이보다 오래 걸리면 멈춘 것으로 보고 다시 열기를 보여 준다.
  static const patience = Duration(seconds: 15);

  WebViewController? _web;
  bool? _dark;
  bool _stuck = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_dark == dark) return;
    final first = _dark == null;
    _dark = dark;
    first ? _open() : _web?.runJavaScript('window.lifeDark && lifeDark($dark)');
  }

  /// 여는 중에 무엇이 잘못되어도 끝없이 돌지 않게, 까닭을 남기고 다시 열기를 보여 준다.
  Future<void> _open() async {
    if (_stuck) setState(() => _stuck = false);
    try {
      final web = await _load().timeout(patience);
      if (mounted && web != null) setState(() => _web = web);
    } catch (e, st) {
      debugPrint('지도 열기 실패(${widget.subject}): $e\n$st');
      if (mounted) setState(() => _stuck = true);
    }
  }

  Future<WebViewController?> _load() async {
    final id = widget.childId;
    final bundle = DefaultAssetBundle.of(context);
    final saved = await ref.read(heartServiceProvider).mapState(id, widget.subject);
    final html = await bundle.loadString('assets/maps/${widget.subject}.html');
    if (!mounted) return null;
    final web = WebViewController();
    await web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await web.setBackgroundColor(Colors.transparent);
    await web.addJavaScriptChannel('LifeSave', onMessageReceived: (m) => _save(m.message));
    await web.addJavaScriptChannel('LifeDone', onMessageReceived: (m) => _done(m.message));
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
    // 부모가 미리 볼 때와 체험에서는 하루 하나로 막지 않는다.
    final paced = ref.read(settingsProvider).isChild && ref.read(practiceProvider) == null;
    await web.loadHtmlString(
      mapPage(html, dark: _dark!, state: saved, open: widget.open, paced: paced),
    );
    return web;
  }

  void _save(String message) {
    final settings = ref.read(settingsProvider);
    if (!settings.isChild || !isMapState(message)) return;
    ref
        .read(heartServiceProvider)
        .saveMap(widget.childId, widget.subject, message, by: settings.deviceOwner ?? '');
  }

  /// 놀이나 심화 문제를 끝냈다는 알림(`{"id":"play.gacha","miss":[안 만져 본 장면]}`) → 뽑기권.
  Future<void> _done(String message) async {
    final settings = ref.read(settingsProvider);
    if (!settings.isChild || !isMapState(message)) return;
    final data = jsonDecode(message) as Map;
    final (id, miss) = (data['id'], data['miss']);
    if (id is! String || !RegExp(r'^(play|topic)\.[\w.-]{1,60}$').hasMatch(id) || miss is! List) return;
    final what = '${widget.subject}.$id';
    if (miss.isNotEmpty) {
      final mine = HeartService.ticketId(widget.childId, what);
      final notes = ref.read(heartNotesProvider(widget.childId)).valueOrNull ?? const [];
      final open =
          (ref.read(spinGiftsProvider).valueOrNull ?? const []).length >= HeartRules.spinMinGifts;
      if (open && !notes.any((n) => n.id == mine)) {
        ticketToast(context, '${miss.join(', ')}번 장면도 만져 보면 뽑기권을 받을 수 있어!');
      }
      return;
    }
    final gain = await ref
        .read(heartServiceProvider)
        .earnTicket(widget.childId, what, by: settings.deviceOwner ?? '');
    if (!mounted) return;
    showTicket(context, gain);
    if (gain == null && ref.read(ticketGuideProvider(widget.childId)) != null) {
      ticketToast(context, '이걸로는 뽑기권을 이미 받았어. 새로운 걸 해 봐!');
    }
  }

  /// 지도 안에서 닫을 것이 있었으면 닫고 true
  Future<bool> back() async {
    final closed = await _web?.runJavaScriptReturningResult(
      'window.lifeBack ? lifeBack() === true : false',
    );
    return closed == true || closed == 'true';
  }

  @override
  Widget build(BuildContext context) {
    // 뽑기권 안내에 쓰는 것들을 미리 받아 둔다.
    ref.watch(heartNotesProvider(widget.childId));
    ref.watch(spinGiftsProvider);
    return Column(
      children: [
        TicketStrip(childId: widget.childId, subject: widget.subject),
        Expanded(child: _view()),
      ],
    );
  }

  Widget _view() {
    final web = _web;
    if (web != null) return WebViewWidget(controller: web);
    if (!_stuck) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('화면을 열지 못했어.', style: TextStyle(fontSize: AppText.titleLg)),
          const SizedBox(height: AppGap.md),
          FilledButton(onPressed: _open, child: const Text('다시 열기')),
        ],
      ),
    );
  }
}

/// 지도 바탕과 같은 색
Color _mapColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF141B32)
    : const Color(0xFFF3F7FF);

/// 수학·과학 지도 모드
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
  final _web = GlobalKey<MapWebState>();

  Future<void> _back() async {
    if (!widget.active) return;
    final closed = await _web.currentState?.back() ?? false;
    if (!mounted || closed) return;
    ref.read(appModeProvider.notifier).state = AppMode.heart;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    // 여러 모드가 겹쳐 있어, 뽑기권 알림이 다른 모드에도 함께 뜨지 않게 따로 둔다.
    child: ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: _mapColor(context),
        appBar: LifeTopBar(
          child: widget.child,
          onSettings: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => SettingsPage(child: widget.child))),
        ),
        body: SafeArea(
          top: false,
          child: MapWeb(key: _web, childId: widget.child.id, subject: widget.mode.name),
        ),
      ),
    ),
  );
}

/// 경제상식 주제 id → 그 개념을 만져 보는 놀이 id(`economy.html`)
const economyPlays = {
  'supply_demand': 'price',
  'market': 'price',
  'scarcity': 'price',
  'competition': 'price',
  'unit_price': 'deals',
  'discount_trap': 'deals',
  'smart_spending': 'deals',
  'game_items': 'gacha',
  'inflation': 'infl',
  'money_value': 'infl',
  'price_index': 'infl',
  'trade': 'trade',
  'comparative_advantage': 'trade',
  'division_labor': 'trade',
  'barter': 'trade',
  'risk_return': 'risk',
  'insurance': 'risk',
  'etf': 'risk',
};

/// 경제왕의 '만져 보는 경제 놀이터'. [open]이 있으면 그 놀이부터 열고, 뒤로가기로 부른 화면에 돌아간다.
class EconomyPlayScreen extends StatefulWidget {
  const EconomyPlayScreen({super.key, required this.childId, this.open});
  final String childId;
  final String? open;

  @override
  State<EconomyPlayScreen> createState() => _EconomyPlayScreenState();
}

class _EconomyPlayScreenState extends State<EconomyPlayScreen> {
  final _web = GlobalKey<MapWebState>();

  Future<void> _back() async {
    final closed = await _web.currentState?.back() ?? false;
    if (mounted && !closed) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => MoneySurface(
    child: PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: _mapColor(context),
        appBar: AppBar(title: const Text('경제 놀이터')),
        body: SafeArea(
          top: false,
          child: MapWeb(
            key: _web,
            childId: widget.childId,
            subject: 'economy',
            open: widget.open,
          ),
        ),
      ),
    ),
  );
}

/// 경제상식 글 아래의 '직접 해 보기'. 짝이 되는 놀이가 없으면 아무것도 없다.
class TryPlayButton extends ConsumerWidget {
  const TryPlayButton({super.key, required this.topicId});
  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final play = economyPlays[topicId];
    final childId = ref.watch(currentChildIdProvider);
    if (play == null || childId == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppGap.md),
      child: FilledButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EconomyPlayScreen(childId: childId, open: play),
          ),
        ),
        icon: const Icon(Icons.touch_app_outlined),
        label: const Text('직접 만져 보며 알아보기'),
      ),
    );
  }
}
