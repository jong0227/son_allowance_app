import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../demo.dart';
import '../practice.dart';
import '../services/family_news.dart';
import '../services/news_watch.dart';
import 'database_provider.dart';
import 'settings_provider.dart';

class NewsSettingsNotifier extends Notifier<NewsSettings> {
  @override
  NewsSettings build() => NewsSettings.load(ref.watch(sharedPreferencesProvider));

  Future<void> set(NewsSettings s) {
    state = s;
    return s.save(ref.read(sharedPreferencesProvider));
  }
}

final newsSettingsProvider =
    NotifierProvider<NewsSettingsNotifier, NewsSettings>(NewsSettingsNotifier.new);

/// 앱을 켜 둔 동안 뒤에서 하는 소식 확인을 맞춰 준다(예약, 본 것 적기).
class NewsGate extends ConsumerStatefulWidget {
  const NewsGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<NewsGate> createState() => _NewsGateState();
}

class _NewsGateState extends ConsumerState<NewsGate> with WidgetsBindingObserver {
  /// 시험용 앱과 체험은 가족 기록에 닿지 않는다.
  late final bool _off = kDemo || ref.read(practiceProvider) != null;

  @override
  void initState() {
    super.initState();
    if (_off) return;
    WidgetsBinding.instance.addObserver(this);
    _quietly(() => NewsWatch.opened(ref.read(sharedPreferencesProvider)));
    _start();
  }

  @override
  void dispose() {
    if (!_off) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 알림이 안 되더라도 앱은 그대로 써야 한다.
  Future<void> _quietly(Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      debugPrint('소식 알림 준비 실패: $e');
    }
  }

  void _start() {
    final kids = ref.read(childrenListProvider).valueOrNull;
    if (kids == null) return;
    final s = ref.read(settingsProvider);
    _quietly(() => NewsWatch.start(ref.read(sharedPreferencesProvider), ref.read(newsSettingsProvider), {
          for (final c in kids)
            if (s.isChild ? c.id == s.deviceChildId : c.heartEnabled) c.id: c.name,
        }));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final prefs = ref.read(sharedPreferencesProvider);
    if (state == AppLifecycleState.resumed) {
      _quietly(() => NewsWatch.opened(prefs));
    } else if (state == AppLifecycleState.paused) {
      _quietly(() => NewsWatch.closing(prefs, ref.read(databaseProvider)));
    }
  }

  static String _who(List<Child>? kids) =>
      [for (final c in kids ?? const <Child>[]) '${c.id}/${c.name}/${c.heartEnabled}'].join(',');

  @override
  Widget build(BuildContext context) {
    if (!_off) {
      ref.listen(newsSettingsProvider, (_, _) => _start());
      ref.listen(
        settingsProvider.select((s) => (s.familyCode, s.deviceOwner, s.deviceChildId)),
        (_, _) => _start(),
      );
      ref.listen(childrenListProvider.select((v) => _who(v.valueOrNull)), (_, _) => _start());
    }
    return widget.child;
  }
}
