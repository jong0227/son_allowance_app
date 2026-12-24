import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'data/app_database.dart';
import 'data/dday.dart';
import 'data/heart_prompts.dart';
import 'data/wish_ideas.dart';
import 'providers/database_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/heart/heart_shell.dart';
import 'screens/main_shell.dart';
import 'services/heart_calc.dart';
import 'services/heart_service.dart';
import 'theme/app_theme.dart';

/// 시험용 앱인지. `flutter build apk --release --dart-define=DEMO=true`로 만든다.
///
/// 패키지 이름이 달라 진짜 앱과 나란히 설치되고, Firebase가 빠져 있어 가족 기록에
/// 닿을 길이 없다(android/app/build.gradle.kts). 맨 위 줄에서 아이·부모 화면을 오간다.
const kDemo = bool.fromEnvironment('DEMO');

const demoChildId = 'demo';

/// 시험용 앱의 뿌리. '처음으로'를 누르면 앱 전체를 새로 시작한다.
class DemoRoot extends StatefulWidget {
  const DemoRoot({super.key, required this.prefs});
  final SharedPreferences prefs;

  static Future<void> restart(BuildContext context) => context
      .findAncestorStateOfType<_DemoRootState>()!
      ._restart(ProviderScope.containerOf(context).read(databaseProvider));

  @override
  State<DemoRoot> createState() => _DemoRootState();
}

class _DemoRootState extends State<DemoRoot> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _prepare(wipe: false);
  }

  Future<void> _restart(AppDatabase inUse) async {
    setState(() => _ready = false);
    await WidgetsBinding.instance.endOfFrame;
    await inUse.close(); // 앱이 쓰던 DB가 닫힌 뒤에 지운다(같이 열려 있으면 잠겨서 실패한다)
    await _prepare(wipe: true);
  }

  Future<void> _prepare({required bool wipe}) async {
    await prepareDemo(widget.prefs, wipe: wipe);
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) => _ready
      ? ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(widget.prefs)],
          child: const AllowanceApp(),
        )
      : const ColoredBox(color: LifeColors.heartBgTop);
}

/// 시험용 DB를 연다. 비어 있으면 예시 기록을 넣고, [wipe]면 모두 지우고 다시 넣는다.
Future<void> prepareDemo(SharedPreferences prefs, {required bool wipe}) async {
  final db = AppDatabase();
  try {
    if (wipe) {
      await prefs.clear();
      await db.transaction(() async {
        for (final t in db.allTables) {
          await db.delete(t).go();
        }
      });
    }
    if ((await db.allChildrenRaw()).isEmpty) await seedDemo(db, prefs);
  } finally {
    await db.close();
  }
}

/// 지난 열흘을 써 본 것 같은 예시 기록. 이름은 설정에서 바꿀 수 있다.
Future<void> seedDemo(AppDatabase db, SharedPreferences prefs, {DateTime? now}) async {
  final at = now ?? DateTime.now();
  DateTime ago(int days) => at.subtract(Duration(days: days));
  await db.upsertChild(
    ChildrenCompanion.insert(
      id: demoChildId,
      name: '첫째',
      heartEnabled: const Value(true),
      createdAt: Value(at),
      updatedAt: Value(at),
    ),
  );
  await db.upsertTransaction(
    TransactionEntriesCompanion.insert(
      id: 'demo_income',
      childId: demoChildId,
      date: ago(5),
      flow: 'income',
      category: '생일',
      amount: 30000,
      giver: const Value('아빠'),
      editedBy: const Value('아빠'),
    ),
  );
  await db.upsertTransaction(
    TransactionEntriesCompanion.insert(
      id: 'demo_snack',
      childId: demoChildId,
      date: ago(3),
      flow: 'expense',
      category: '간식',
      amount: 2500,
      memo: const Value('떡볶이'),
      editedBy: const Value(AppSettings.childRole),
    ),
  );

  // 등급 스티커가 '밀'까지 네 장 열리는 만큼
  await db.upsertTransaction(
    TransactionEntriesCompanion.insert(
      id: 'demo_start',
      childId: demoChildId,
      date: ago(10),
      flow: 'income',
      category: AppDatabase.kInitialBalance,
      amount: 41000,
      editedBy: const Value('아빠'),
    ),
  );

  final s = HeartService(db);
  const child = AppSettings.childRole;
  await s.addStarters(demoChildId, by: '엄마', now: ago(10));
  await s.addWishStarters(by: '엄마', now: ago(10));
  final birthday = at.add(const Duration(days: 12));
  await s.saveDDay(
    demoChildId,
    DDay(key: 'demo', title: '내 생일', month: birthday.month, day: birthday.day),
    by: child,
    now: ago(3),
  );
  for (var d = 9; d > 0; d--) {
    final tasks = await s.tasksFor(demoChildId, ago(d));
    for (final (i, t) in tasks.indexed) {
      if ((i + d) % 4 == 0) continue; // 가끔 빠진 날도 있게
      await s.check(demoChildId, ago(d), t.id, by: child, isParent: true, now: ago(d));
    }
  }
  await s.addSpinStarters(by: '엄마', now: ago(10));
  // 스티커 열 장: 두 개만 더 남기면 첫 판이 완성되는 것까지 볼 수 있다.
  for (final (i, text) in const [
    '줄넘기 스무 번 했어',
    '동생이랑 블록 만들었어',
    '친구한테 먼저 인사했어',
    '싫어하는 반찬 먹어 봤어',
    '혼자 책 한 권 다 읽었어',
    '넘어졌는데 안 울었어',
    '엄마 짐 들어 줬어',
  ].indexed) {
    final at = ago(9 - i);
    final id = await s.saveNote(demoChildId, kind: 'brag', message: text, by: child, now: at);
    await s.markSeen(demoChildId, id, by: '엄마', now: at);
  }
  // 정해 둔 할 일 말고 한 일. 한 번 눌러 다시 적는 목록과 힘 그래프를 볼 수 있게.
  for (final (days, text, power) in const [
    (9, '동생 숙제를 도와줬어', HeartPower.siblings),
    (6, '게임하기 전에 방 정리 먼저 했어', HeartPower.first),
    (4, '내 컵을 스스로 씻었어', HeartPower.self),
    (2, '게임하기 전에 방 정리 먼저 했어', HeartPower.first),
    (1, '할머니께 먼저 전화했어', HeartPower.others),
  ]) {
    await s.addDid(
      demoChildId,
      ago(days),
      message: text,
      power: power.no,
      by: child,
      isParent: true,
      now: ago(days),
    );
  }
  for (final idea in wishIdeas.expand((g) => g.$2)) {
    if (const {'board', 'cookie', 'dinner'}.contains(idea.key)) {
      await s.addIdea(idea, by: '엄마', now: ago(10));
    }
  }
  await s.saveTask(
    demoChildId,
    title: '동생 이야기 끝까지 듣기',
    power: HeartPower.siblings.no,
    by: '엄마',
    now: ago(10),
  );
  final opened = [
    for (final (days, text, power) in const [
      (45, '모르는 문제를 끝까지 붙들고 있었구나!', HeartPower.challenge),
      (33, '식탁을 먼저 닦아 줘서 편했어.', HeartPower.first),
      (16, '동생에게 순서를 양보했구나.', HeartPower.siblings),
    ])
      await s.praise(demoChildId, message: text, power: power.no, by: '엄마', now: ago(days)),
    await s.praise(
      demoChildId,
      message: '어제보다 더 오래 연습했구나!',
      hearts: 10,
      power: HeartPower.challenge.no,
      by: '아빠',
      now: ago(8),
    ),
    await s.praise(
      demoChildId,
      message: '동생 마음을 먼저 물어봐 줘서 고마워.',
      hearts: 5,
      power: HeartPower.others.no,
      by: '엄마',
      now: ago(4),
    ),
  ];
  await prefs.setStringList('heartOpenedCards', opened);
  await s.praise(
    demoChildId,
    message: '말 안 했는데 먼저 방을 정리했구나!',
    hearts: 7,
    power: HeartPower.self.no,
    by: '엄마',
    now: at,
  );
  await s.saveActivity(
    demoChildId,
    type: 'english',
    body: 'Today I played soccer with my friends.',
    now: ago(2),
  );
  await s.saveActivity(
    demoChildId,
    type: 'reading',
    title: bookTitle('어린 왕자', 4),
    body: '여우가 나오는 장면이 좋았어',
    now: ago(1),
  );
  await s.saveNote(
    demoChildId,
    kind: 'suggest',
    message: '자기 전에 스트레칭 하기 넣고 싶어',
    by: child,
    now: ago(1),
  );

  await prefs.setBool('notificationsEnabled', false); // 진짜 앱 알림과 헷갈리지 않게
  await prefs.setString('deviceOwner', child);
  await prefs.setString('deviceChildId', demoChildId);
}

/// 모든 화면 위에 붙는 시험용 줄: 아이 화면 / 부모 화면 / 처음으로
class DemoFrame extends ConsumerWidget {
  const DemoFrame({
    super.key,
    required this.navigator,
    required this.child,
    this.childId = demoChildId,
    this.label,
    this.onEnd,
  });
  final GlobalKey<NavigatorState> navigator;
  final Widget child;
  final String childId;

  /// 부모 체험(`practice.dart`)에서 맨 앞에 붙는 말과 '끝내기'. 없으면 시험용 앱의 '처음으로'.
  final String? label;
  final VoidCallback? onEnd;

  static const height = 40.0;

  Future<void> _become(WidgetRef ref, String owner) async {
    FocusManager.instance.primaryFocus?.unfocus();
    navigator.currentState?.popUntil((r) => r.isFirst); // 열려 있던 화면은 닫는다
    ref.read(heartTabIndexProvider.notifier).state = 0;
    ref.read(mainTabIndexProvider.notifier).state = 0;
    final settings = ref.read(settingsProvider.notifier);
    await settings.setDeviceOwner(owner);
    if (owner == AppSettings.childRole) await settings.setDeviceChildId(childId);
  }

  Future<void> _askRestart() async {
    final nav = navigator.currentState;
    if (nav == null) return;
    final yes = await showDialog<bool>(
      context: nav.context,
      builder: (c) => AlertDialog(
        title: const Text('처음으로 되돌릴까요?'),
        content: const Text('시험하면서 남긴 것을 지우고 예시 기록으로 다시 시작해요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('되돌리기')),
        ],
      ),
    );
    if (yes == true && nav.mounted) await DemoRoot.restart(nav.context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final media = MediaQuery.of(context);
    Widget item(String text, {bool on = false, required VoidCallback onTap}) => Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          color: on ? LifeColors.fire : Colors.transparent,
          child: Text(
            text,
            style: TextStyle(
              fontSize: AppText.body,
              fontWeight: FontWeight.w800,
              color: on ? LifeColors.ink : Colors.white,
            ),
          ),
        ),
      ),
    );

    return Column(
      children: [
        AnnotatedRegion(
          value: SystemUiOverlayStyle.light, // 검은 줄 위라 상태바 글자는 흰색
          child: Material(
            color: LifeColors.ink,
            child: Padding(
              padding: EdgeInsets.only(top: media.padding.top),
              child: MediaQuery.withNoTextScaling(
                child: Row(
                  children: [
                    if (label != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 14, right: 4),
                        child: Text(
                          label!,
                          style: const TextStyle(
                            fontSize: AppText.label,
                            fontWeight: FontWeight.w700,
                            color: LifeColors.fire,
                          ),
                        ),
                      ),
                    item('아이 화면', on: isChild, onTap: () => _become(ref, AppSettings.childRole)),
                    item('부모 화면', on: !isChild, onTap: () => _become(ref, '아빠')),
                    const Spacer(),
                    onEnd == null
                        ? item('처음으로', onTap: _askRestart)
                        : item('끝내기', onTap: onEnd!),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: true, child: child),
        ),
      ],
    );
  }
}
