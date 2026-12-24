import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/app_database.dart';
import 'demo.dart';
import 'providers/database_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/heart/heart_shell.dart';
import 'screens/heart/heart_widgets.dart';
import 'screens/life_shell.dart';
import 'services/heart_calc.dart';
import 'services/heart_service.dart';
import 'theme/app_theme.dart';
import 'widgets/life_art.dart';

// 부모 체험: 아이 폰 화면을 **복사본**으로 열어 게임·가게·이야기를 마음껏 해 본다.
//
// 기록을 메모리 DB에 복사하고 앱 화면을 통째로 바꿔 끼운다. 창과 팝업까지 모두 복사본 위에서
// 뜨므로 진짜 기록·가족 동기화·백업에 닿을 길이 없다. 끝내면 복사본은 사라진다.
// 파일이나 인터넷에 직접 쓰는 기능을 새로 만들면 [practiceProvider]로 막을 것.

/// 체험 중이면 체험을 끝내는 일, 아니면 null.
final practiceProvider = Provider<VoidCallback?>((_) => null);

/// 체험에서는 게임 횟수를 막지 않는다.
const practiceSpins = 9999;

/// 체험에서 게임과 소원에 쓸 하트
const practiceHearts = 300;

/// 앱의 뿌리. 체험하는 동안에도 진짜 쪽 상태와 동기화는 [_real]에 살아 있다.
class PracticeHost extends StatefulWidget {
  const PracticeHost({super.key, required this.overrides, required this.child});
  final List<Override> overrides;
  final Widget child;

  static PracticeHostState? of(BuildContext context) =>
      context.findAncestorStateOfType<PracticeHostState>();

  @override
  State<PracticeHost> createState() => PracticeHostState();
}

class PracticeHostState extends State<PracticeHost> {
  late final _real = ProviderContainer(overrides: widget.overrides);
  ({ProviderContainer container, AppDatabase db, String childId})? _practice;
  bool _starting = false;

  /// [childTab]은 처음 열 아이 화면의 탭.
  Future<void> start(String childId, {int childTab = 0}) async {
    if (_starting || _practice != null) return;
    _starting = true;
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await copyForPractice(_real.read(databaseProvider), db, childId);
      final prefs = PracticePrefs.from(
        _real.read(sharedPreferencesProvider),
        childId: childId,
        // 새로 넣은 체험용 카드만 펼쳐 보게 한다.
        opened: [
          for (final n in await db.select(db.heartNotes).get())
            if (n.kind == 'praise') n.id,
        ],
      );
      await HeartService(db).praise(
        childId,
        message: '체험용 칭찬 카드예요. 받은 하트로 게임과 하트 가게를 써 보세요!',
        hearts: practiceHearts,
        by: _real.read(settingsProvider).deviceOwner ?? '',
      );
      if (!mounted) return await db.close();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          practiceProvider.overrideWithValue(end),
        ],
      );
      container.read(heartTabIndexProvider.notifier).state = childTab;
      setState(() => _practice = (container: container, db: db, childId: childId));
    } catch (_) {
      await db.close();
      rethrow;
    } finally {
      _starting = false;
    }
  }

  Future<void> end() async {
    final p = _practice;
    if (p == null) return;
    setState(() => _practice = null);
    await WidgetsBinding.instance.endOfFrame; // 화면이 내려간 뒤에 닫는다
    p.container.dispose();
    await p.db.close();
  }

  @override
  void dispose() {
    _practice?.container.dispose();
    _practice?.db.close();
    _real.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_practice) {
    null => UncontrolledProviderScope(
      key: const ValueKey('real'),
      container: _real,
      child: widget.child,
    ),
    final p => UncontrolledProviderScope(
      key: const ValueKey('practice'),
      container: p.container,
      child: _PracticeApp(childId: p.childId, onEnd: end),
    ),
  };
}

/// 모든 표를 그대로 옮기고, 하트와 게임이 꺼져 있어도 해 볼 수 있게 켠다. [from]은 읽기만 한다.
Future<void> copyForPractice(AppDatabase from, AppDatabase to, String childId) async {
  final tables = [
    for (final t in from.allTables)
      (t.actualTableName, await from.customSelect('SELECT * FROM "${t.actualTableName}"').get()),
  ];
  await to.transaction(() async {
    for (final (name, rows) in tables) {
      await to.customStatement('DELETE FROM "$name"');
      for (final r in rows) {
        final cols = r.data.keys.toList();
        await to.customInsert(
          'INSERT INTO "$name" (${cols.map((c) => '"$c"').join(', ')}) '
          'VALUES (${List.filled(cols.length, '?').join(', ')})',
          variables: [for (final c in cols) Variable(r.data[c])],
        );
      }
    }
  });
  await to.updateChildPartial(childId, const ChildrenCompanion(heartEnabled: Value(true)));
  final gifts = (await to.select(to.wishes).get()).where(HeartService.isSpinGift);
  if (gifts.length < HeartRules.spinMinGifts) await HeartService(to).addSpinStarters(by: '');
}

/// 체험용 설정. 진짜 설정을 복사해 메모리에만 둔다.
class PracticePrefs implements SharedPreferences {
  PracticePrefs(this._map);
  final Map<String, Object> _map;

  factory PracticePrefs.from(
    SharedPreferences real, {
    required String childId,
    required List<String> opened,
  }) => PracticePrefs(
    {
      for (final k in real.getKeys()) k: real.get(k)!,
      'deviceOwner': AppSettings.childRole,
      'deviceChildId': childId,
      'heartOpenedCards': opened,
      // 알림이 가지 않게
      'notificationsEnabled': false,
      'transferNotified': true,
    }..removeWhere(
      (k, _) => const {'familyCode', 'lockEnabled', 'weeklyReportEnabled'}.contains(k),
    ),
  );

  Future<bool> _put(String key, Object value) async {
    _map[key] = value;
    return true;
  }

  @override
  Set<String> getKeys() => _map.keys.toSet();
  @override
  Object? get(String key) => _map[key];
  @override
  bool? getBool(String key) => _map[key] as bool?;
  @override
  int? getInt(String key) => _map[key] as int?;
  @override
  double? getDouble(String key) => _map[key] as double?;
  @override
  String? getString(String key) => _map[key] as String?;
  @override
  List<String>? getStringList(String key) => (_map[key] as List?)?.cast<String>().toList();
  @override
  bool containsKey(String key) => _map.containsKey(key);
  @override
  Future<bool> setBool(String key, bool value) => _put(key, value);
  @override
  Future<bool> setInt(String key, int value) => _put(key, value);
  @override
  Future<bool> setDouble(String key, double value) => _put(key, value);
  @override
  Future<bool> setString(String key, String value) => _put(key, value);
  @override
  Future<bool> setStringList(String key, List<String> value) => _put(key, value);
  @override
  Future<bool> remove(String key) async {
    _map.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _map.clear();
    return true;
  }

  @override
  Future<bool> commit() async => true;
  @override
  Future<void> reload() async {}
}

class _PracticeApp extends ConsumerStatefulWidget {
  const _PracticeApp({required this.childId, required this.onEnd});
  final String childId;
  final VoidCallback onEnd;

  @override
  ConsumerState<_PracticeApp> createState() => _PracticeAppState();
}

class _PracticeAppState extends ConsumerState<_PracticeApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Lifecraft',
    debugShowCheckedModeBanner: false,
    themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
    theme: buildLightTheme(),
    darkTheme: buildDarkTheme(),
    navigatorKey: _navigator,
    builder: (_, child) => DemoFrame(
      navigator: _navigator,
      childId: widget.childId,
      label: '체험 중',
      onEnd: widget.onEnd,
      child: child!,
    ),
    home: Consumer(
      builder: (_, ref, _) {
        final kids = ref.watch(childrenListProvider).valueOrNull ?? const <Child>[];
        final child = kids.where((c) => c.id == widget.childId).firstOrNull;
        return child == null
            ? const ColoredBox(color: LifeColors.heartBgTop)
            : LifeShell(child: child);
      },
    ),
  );
}

/// 부모 화면의 체험 입구. 시험용 앱과 체험 안에서는 나오지 않는다.
class PracticeCard extends ConsumerWidget {
  const PracticeCard({super.key, this.childTab = 0, this.title = '아이처럼 직접 해 보기'});
  final int childTab;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = PracticeHost.of(context);
    if (host == null || ref.watch(practiceProvider) != null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppGap.sm),
      child: LifeCard(
        color: LifeColors.lav,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () async {
          final id =
              ref.read(selectedChildIdProvider) ??
              ref.read(childrenListProvider).valueOrNull?.firstOrNull?.id;
          if (id == null) return;
          try {
            await host.start(id, childTab: childTab);
          } catch (_) {
            if (context.mounted) heartToast(context, '체험을 열지 못했어요. 다시 눌러 주세요.');
          }
        },
        child: Row(
          children: [
            const PixelIcon('game_marble', size: PixelSize.md),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: lifeText(AppText.title, weight: FontWeight.w800, color: Colors.white),
                  ),
                  Text(
                    '하트 $practiceHearts개로 게임까지. 진짜 기록은 안 바뀌어요',
                    style: lifeText(AppText.label, color: Colors.white),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
