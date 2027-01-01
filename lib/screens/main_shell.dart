import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../classic/screens/economy_screen.dart' as old_economy;
import '../classic/screens/ledger_screen.dart' as old_ledger;
import '../classic/screens/overview_screen.dart' as old_home;
import '../classic/screens/stock_transfer_screen.dart' as old_stock;
import '../data/app_database.dart';
import '../data/changelog.dart';
import '../practice.dart';
import '../providers/classic_provider.dart';
import '../providers/database_provider.dart';
import '../providers/photo_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sync_provider.dart';
import '../services/backup_service.dart';
import '../widgets/release_notes_sheet.dart';
import '../widgets/responsive_scaffold.dart';
import 'economy_screen.dart';
import 'life_shell.dart';
import 'ledger_screen.dart';
import 'overview_screen.dart';
import 'settings_screen.dart';
import 'stock_transfer_screen.dart';

/// 현재 선택된 하단 탭. 다른 화면에서 특정 탭으로 이동시킬 때 사용.
final mainTabIndexProvider = StateProvider<int>((ref) => 0);

class MainShell extends ConsumerStatefulWidget {
  final Child child;

  /// 지금 용돈 모드가 보이는지(하트 모드일 땐 뒤에 살아만 있다). 안 보이면 뒤로가기를 처리하지 않는다.
  final bool active;
  const MainShell({super.key, required this.child, this.active = true});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  final _ledger = GlobalKey<LedgerScreenState>();

  /// 뒤로가기를 마지막으로 누른 시각. 2초 안에 한 번 더 눌러야 앱이 꺼진다.
  /// (주머니 속에서 실수로 눌러 앱이 바로 꺼지던 문제)
  DateTime? _lastBackAt;

  late final AppLifecycleListener _life;

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (!widget.active) return;
    // 홈이 아니면 먼저 홈 탭으로 돌아간다(일반적인 안드로이드 동작).
    if (ref.read(mainTabIndexProvider) != 0) {
      ref.read(mainTabIndexProvider.notifier).state = 0;
      _lastBackAt = null;
      return;
    }
    final now = DateTime.now();
    final last = _lastBackAt;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      if (ref.read(practiceProvider) case final end?) return end();
      // 두 번째 뒤로가기 → 실제로 종료
      Navigator.of(context).maybePop();
      SystemNavigator.pop();
      return;
    }
    _lastBackAt = now;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ref.read(practiceProvider) == null ? '한 번 더 누르면 앱이 꺼져요' : '한 번 더 누르면 체험이 끝나요',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  void initState() {
    super.initState();
    // 앱으로 돌아왔을 때 가족 연결이 끊겨 있으면 다시 잇는다.
    _life = AppLifecycleListener(
      onResume: () {
        if (ref.read(settingsProvider).familyCode == null) return;
        ref.read(familySyncServiceProvider).reconnect();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final db = ref.read(databaseProvider);
      final owner = ref.read(settingsProvider).deviceOwner ?? '';
      // 티어 기본값이 없으면 시드(첫 실행/신규 기기)
      await db.seedTiersIfEmpty();
      // 티어 기본값 버전이 올라갔으면 기존 티어를 새 기본값으로 재구성
      final prefs = ref.read(sharedPreferencesProvider);
      if ((prefs.getInt('tierSeedVersion') ?? 1) <
          AppDatabase.tierSeedVersion) {
        await db.reseedTiers();
        await prefs.setInt('tierSeedVersion', AppDatabase.tierSeedVersion);
      }
      // '기타'로 들어가 있던 과거 지출 일괄을 전용 카테고리로 1회 이관
      if (!(prefs.getBool('pastExpenseReclassified') ?? false)) {
        await db.reclassifyPastExpense(owner);
        await prefs.setBool('pastExpenseReclassified', true);
      }
      // 이자율을 현실적인 수준(은행 = 배수 1, 약속 연 +0.3%p)으로 1회 정규화
      if (!(prefs.getBool('interestNormalizedV1') ?? false)) {
        await db.normalizeInterestRates(owner);
        await prefs.setBool('interestNormalizedV1', true);
      }
      // 앱 시작 시 중복 프로필 정리 + 데이터 있는 프로필 자동 선택(동기화 후 self-heal)
      // 보고 있던 아이가 정리로 지워졌을 때만 대표 프로필로 옮긴다
      // (아이가 둘이면 대표로 자동 전환하면 안 된다 — 보고 있던 아이 화면이 바뀌어 버림).
      final primary = await db.reconcileToSingleChild(owner);
      if (primary != null &&
          primary != widget.child.id &&
          !await db.isChildAlive(widget.child.id)) {
        ref.read(selectedChildIdProvider.notifier).state = primary;
      }
      // 체험 기록이 진짜 백업을 덮으면 안 된다.
      if (ref.read(practiceProvider) == null) {
        const BackupService().autoBackupIfNeeded(db, editedBy: owner);
      }
      // 가족 동기화가 이미 설정되어 있으면 앱을 켤 때마다 조용히 재연결
      final code = ref.read(settingsProvider).familyCode;
      if (code != null) {
        try {
          final sync = ref.read(familySyncServiceProvider);
          sync.onHeartReady = () => ref.read(photoStoreProvider).sendWaiting().ignore();
          await sync.resume(code, owner);
        } catch (_) {
          // 실패해도 앱 사용에는 지장 없음. 재시도는 동기화 서비스가 한다.
        }
      }
      // 정기 용돈 예정 일정 확보. 앱을 켤 때마다 항상 최신 상태로 맞춘다.
      await db.ensureUpcomingSchedule(widget.child, owner);
      // 업데이트 후 처음 켠 것이면 "새로운 소식"을 한 번 띄운다.
      // (아들 폰엔 브라우저가 없어 GitHub 릴리즈 노트를 볼 수 없다)
      await _showReleaseNotesIfUpdated(prefs);
    });
  }

  /// 설치된 버전이 마지막으로 소식을 본 버전과 다르면 한 번만 띄운다.
  /// 첫 설치(기록 없음)일 때는 띄우지 않는다 — 처음 쓰는 아이에게 변경 이력은
  /// 의미가 없고, 온보딩 흐름만 방해한다.
  Future<void> _showReleaseNotesIfUpdated(SharedPreferences prefs) async {
    const key = 'lastSeenReleaseNotesVersion';
    try {
      final info = await PackageInfo.fromPlatform();
      final current = info.version;
      final seen = prefs.getString(key);
      await prefs.setString(key, current);
      if (seen == null || seen == current) return;
      // 이번 버전의 소식이 실제로 있을 때만 띄운다.
      if (!kReleaseNotes.any((n) => n.version == current)) return;
      if (!mounted) return;
      showReleaseNotes(context, highlightVersion: current);
    } catch (_) {
      // 버전을 못 읽어도 앱 사용에는 지장 없다.
    }
  }

  @override
  void didUpdateWidget(covariant MainShell old) {
    super.didUpdateWidget(old);
    // _RootGate가 온보딩 직후의 임시 프로필 → 가족 동기화로 받아온 진짜 프로필로
    // child를 바꿔치기할 때, MainShell은 State가 재사용되어 initState가 다시
    // 실행되지 않는다(같은 위젯 트리 위치, key 없음). 그 결과 initState에서 한 번
    // 계산됐던 예정 일정이 "진짜" 프로필 기준으로는 한 번도 재계산되지 않는
    // 문제가 있었다. child가 바뀌면 여기서 다시 맞춰준다.
    if (old.child.id != widget.child.id) {
      final db = ref.read(databaseProvider);
      final owner = ref.read(settingsProvider).deviceOwner ?? '';
      db.ensureUpcomingSchedule(widget.child, owner);
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(mainTabIndexProvider);
    final classic = ref.watch(classicMoneyProvider);
    final child = widget.child;
    void settings() => ref.read(mainTabIndexProvider.notifier).state = 4;
    return PopScope(
      // 시스템 뒤로가기를 우리가 직접 처리한다(바로 종료 방지).
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: ResponsiveScaffold(
        appBar: LifeTopBar(child: child, onSettings: settings),
        selectedIndex: index,
        onSelect: (i) => ref.read(mainTabIndexProvider.notifier).state = i,
        pages: classic
            ? [
                old_home.OverviewScreen(child: child),
                old_ledger.LedgerScreen(child: child),
                old_stock.StockTransferScreen(child: child),
                old_economy.EconomyScreen(child: child),
                SettingsScreen(child: child),
              ]
            : [
                OverviewScreen(
                  child: child,
                  onEntry: () => _ledger.currentState?.openEntry(),
                ),
                LedgerScreen(key: _ledger, child: child),
                StockTransferScreen(child: child),
                EconomyScreen(child: child),
                SettingsScreen(child: child),
              ],
        // 탭이 5개라 라벨을 짧게 유지한다(폴드/플립에서 잘리지 않도록).
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: '홈',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '내역',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: '주식',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: '경제왕',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '설정',
          ),
        ],
      ),
    );
  }
}
