import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/app_database.dart';
import '../demo.dart';
import '../practice.dart';
import '../services/english_buddy.dart';
import '../services/heart_calc.dart';
import '../services/heart_service.dart';
import '../services/key_box.dart';
import '../services/week_reporter.dart';
import 'heart_provider.dart';
import 'settings_provider.dart';

/// AI 인증키. **이 폰의 파일 하나에만** 둔다. 아이 폰에는 [KeyShare]가 잠가서 건넨다.
/// 가족 동기화·내보내기에 넣지 않고, 안드로이드 자동 백업에서도 뺐다(res/xml/backup_rules.xml).
class BuddyKeyNotifier extends AsyncNotifier<String?> {
  static const fileName = 'ai_key.txt';

  Future<File> _file() async =>
      File(p.join((await getApplicationSupportDirectory()).path, fileName));

  @override
  Future<String?> build() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      final key = (await f.readAsString()).trim();
      return key.isEmpty ? null : key;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String key) async {
    await (await _file()).writeAsString(key.trim(), flush: true);
    state = AsyncData(key.trim());
  }

  Future<void> clear() async {
    final f = await _file();
    if (await f.exists()) await f.delete();
    state = const AsyncData(null);
  }
}

final buddyKeyProvider = AsyncNotifierProvider<BuddyKeyNotifier, String?>(BuddyKeyNotifier.new);

/// 부모 폰의 인증키를 아이 폰에 건넨다. 순서와 까닭은 [KeyBox]에 있다.
class KeyShare {
  KeyShare(this._ref);
  final Ref _ref;

  /// 아이 폰에만 두는 여는 열쇠. 인증키처럼 동기화와 백업에서 뺐다(res/xml).
  static const fileName = 'ai_box.txt';

  Future<File> _file() async =>
      File(p.join((await getApplicationSupportDirectory()).path, fileName));

  HeartService get _service => _ref.read(heartServiceProvider);

  /// 아이 폰: 켜 달라고 부탁한다. 다시 눌러도 같은 숫자다.
  Future<void> ask(String childId, {required String by}) async {
    final f = await _file();
    var secret = await f.exists() ? (await f.readAsString()).trim() : '';
    if (secret.isEmpty) {
      secret = (await KeyBox.create()).$1;
      await f.writeAsString(secret, flush: true);
    }
    await _service.askKey(childId, await KeyBox.lockOf(secret), by: by);
  }

  /// 부모 폰: 이 폰의 인증키와 한도를 잠가 보낸다.
  Future<void> send(String childId, String lock, {required String by}) async {
    final key = await _ref.read(buddyKeyProvider.future);
    if (key == null) throw HeartRefused('이 폰에 인증키가 없어요.');
    final use = _ref.read(buddyUseProvider);
    final text = jsonEncode({'key': key, 'daily': use.dailyMax, 'monthly': use.monthlyMax});
    await _service.mailKey(childId, await KeyBox.seal(text, lock), by: by);
    await _ref.read(sharedPreferencesProvider).setString('$_known$childId', lock);
  }

  static const _known = 'buddyLock_';

  /// 부모가 숫자를 보고 한 번 보낸 적이 있는 아이 폰인지. 그 뒤로는 묻지 않고 보낸다.
  bool knows(String childId, String lock) =>
      _ref.read(sharedPreferencesProvider).getString('$_known$childId') == lock;

  /// 아이 폰: 내가 부탁한 것이면 풀어 넣고, 오간 글은 비운다. 내 것이 아니면 그대로 둔다.
  /// 여는 열쇠는 남겨 둔다. 다음에 부탁할 때 같은 폰인 것을 부모 폰이 알아보고 바로 보내 준다.
  Future<bool> receive(String childId, String sealed) async {
    final f = await _file();
    if (!await f.exists()) return false;
    final secret = (await f.readAsString()).trim();
    if (secret.isEmpty) return false;
    if (_ref.read(keyAskProvider(childId)) != await KeyBox.lockOf(secret)) return false;
    final text = await KeyBox.open(sealed, secret);
    if (text == null) return false;
    final data = jsonDecode(text) as Map;
    final key = data['key'];
    if (key is! String || !key.startsWith('sk-ant-')) return false;
    await _ref.read(buddyKeyProvider.notifier).save(key);
    if ((data['daily'], data['monthly']) case (final int d, final int m)) {
      await _ref.read(buddyUseProvider.notifier).setPlan(daily: d, monthly: m);
    }
    await _service.clearKeyMail(childId);
    return true;
  }
}

final keyShareProvider = Provider<KeyShare>(KeyShare.new);

String? _noteOf(Ref ref, String childId, String kind) =>
    (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
        .where((n) => n.kind == kind && n.message.isNotEmpty)
        .firstOrNull
        ?.message;

/// 아이가 올린 자물쇠
final keyAskProvider = Provider.family<String?, String>((ref, childId) {
  final lock = _noteOf(ref, childId, 'keyask');
  try {
    return lock != null && base64Decode(lock).length == 32 ? lock : null;
  } on FormatException {
    return null;
  }
});

/// 부모가 아직 답하지 않은 부탁. 체험과 시험용 앱에서는 인증키를 다루지 않는다.
final waitingKeyAskProvider = Provider.family<String?, String>((ref, childId) {
  if (kDemo || ref.watch(practiceProvider) != null) return null;
  final lock = ref.watch(keyAskProvider(childId));
  final mail = _noteOf(ref, childId, 'keymail');
  return lock == null || (mail != null && KeyBox.sealedFor(mail) == lock) ? null : lock;
});

/// 부모 폰에서 지켜보다가, 전에 허락한 아이 폰이 다시 부탁하면 묻지 않고 보낸다(LifeShell).
final keyResendProvider = FutureProvider.family<bool, String>((ref, childId) async {
  if (ref.watch(settingsProvider.select((s) => s.isChild))) return false;
  final lock = ref.watch(waitingKeyAskProvider(childId));
  if (lock == null || await ref.watch(buddyKeyProvider.future) == null) return false;
  final share = ref.read(keyShareProvider);
  if (!share.knows(childId, lock)) return false;
  await share.send(childId, lock, by: ref.read(settingsProvider).deviceOwner ?? '');
  return true;
});

/// 아이 폰에서 지켜보다가 인증키가 오면 넣는다(LifeShell).
final keyArrivalProvider = FutureProvider.family<bool, String>((ref, childId) async {
  if (kDemo || ref.watch(practiceProvider) != null) return false;
  if (!ref.watch(settingsProvider.select((s) => s.isChild))) return false;
  final mail = _noteOf(ref, childId, 'keymail');
  if (mail == null) return false;
  return ref.read(keyShareProvider).receive(childId, mail);
});

/// AI 영어 친구를 쓸 수 있는지. 시험용 앱은 인증키 없이 정해진 대답으로 보여 준다.
final buddyOnProvider = Provider<bool>(
  (ref) => kDemo || ref.watch(practiceProvider) != null || ref.watch(buddyKeyProvider).valueOrNull != null,
);

typedef BuddyMaker =
    Buddy Function({
      required int level,
      required String opening,
      required List<String> learned,
      required BuddyHelp help,
    });

final buddyMakerProvider = Provider<BuddyMaker>((ref) {
  // 부모 체험에서는 인증키를 쓰지 않는다(요금이 들지 않게).
  final key = ref.watch(practiceProvider) != null
      ? null
      : ref.watch(buddyKeyProvider).valueOrNull;
  // 이야기하는 동안 인증키가 바뀌면 이 ref는 못 쓰게 되므로 미리 꺼내 둔다.
  final use = ref.read(buddyUseProvider.notifier).add;
  return ({required level, required opening, required learned, required help}) => key == null
      ? SampleBuddy(onUse: use)
      : ClaudeBuddy(
          key,
          level: level,
          opening: opening,
          learned: learned,
          help: help,
          onUse: use,
        );
});

/// 가족회의 한 주 보고서를 쓰는 AI. 영어 친구와 같은 인증키·횟수·토큰을 쓴다.
final reporterProvider = Provider<Reporter>((ref) {
  final key = ref.watch(practiceProvider) != null
      ? null
      : ref.watch(buddyKeyProvider).valueOrNull;
  final use = ref.read(buddyUseProvider.notifier).add;
  return key == null ? SampleReporter(onUse: use) : ClaudeReporter(key, onUse: use);
});

/// 오늘 화면에 가족회의 준비를 알릴지. 보고서까지 보고 자랑을 고르면 사라진다.
final needsPitchProvider = Provider.family<bool, String>((ref, childId) {
  if (!ref.watch(meetingTimeProvider)) return false;
  final k = (childId: childId, monday: mondayOf(ref.watch(todayProvider)));
  final picked = ref.watch(pitchProvider(k))?.picks.isNotEmpty ?? false;
  return !picked || (ref.watch(buddyOnProvider) && ref.watch(weekReportProvider(k)) == null);
});

/// AI에게 보내기 전에 아이 이름을 가린다. 성을 뗀 이름도 함께.
String hideNames(String text, Iterable<String> names) {
  for (final n in names) {
    final name = n.trim();
    if (name.length < 2) continue;
    text = text.replaceAll(name, '○○');
    if (RegExp(r'^[가-힣]{3}$').hasMatch(name)) text = text.replaceAll(name.substring(1), '○○');
  }
  return text;
}

/// 부모가 고르는 하루 횟수와 한 달 토큰. 100만 토큰이 약 2달러다(들어가는 토큰 기준, [buddyTokens]).
/// 하루 횟수는 처음부터 '마음껏'이다. 요금은 한 달 토큰이 막아 준다.
const buddyFree = 999;
const buddyDailyChoices = [5, 10, 20, buddyFree];
const buddyMonthlyChoices = [500000, 1000000, 1500000, 2500000];

/// AI를 얼마나 썼고 얼마나 남았는지. 요금 계정의 잔액은 인증키로 볼 수 없어서 이 폰에서 직접 센다.
class BuddyUse {
  const BuddyUse({
    this.dailyMax = buddyFree,
    this.monthlyMax = 1000000,
    this.goal,
    this.today = 0,
    this.tokens = 0,
    this.turns = 0,
  });

  /// 부모가 정한 하루 횟수와 한 달 토큰
  final int dailyMax;
  final int monthlyMax;

  /// 아이가 오늘 하기로 정한 횟수. 부모가 정한 것보다 많을 수 없다.
  final int? goal;

  /// 오늘 쓴 횟수, 이번 달에 쓴 토큰과 횟수
  final int today;
  final int tokens;
  final int turns;

  int get limit => min(goal ?? dailyMax, dailyMax);

  /// 오늘 횟수를 정하지 않고 마음껏 하는지
  bool get free => limit >= buddyFree;
  int get leftTokens => max(0, monthlyMax - tokens);
  double get leftShare => leftTokens / monthlyMax;

  /// 남은 토큰으로 이번 달에 몇 번쯤 더 할 수 있는지
  int get leftMonthTurns => leftTokens == 0
      ? 0
      : max(1, leftTokens ~/ (turns == 0 ? buddyTokensPerTurn : max(1, tokens ~/ turns)));

  int get leftToday => leftTokens == 0 ? 0 : max(0, limit - today);

  /// 오늘 정한 만큼은 다 했지만 부모가 정한 횟수는 남았는지
  bool get canAddMore => leftTokens > 0 && leftToday == 0 && today < dailyMax;
}

class BuddyUseNotifier extends Notifier<BuddyUse> {
  static const _plan = 'buddyPlan', _goal = 'buddyGoal', _day = 'buddyTurns', _month = 'buddyMonth';

  String get _today => ymd(ref.read(todayProvider));
  String get _thisMonth => _today.substring(0, _today.length - 2);

  @override
  BuddyUse build() {
    ref.watch(todayProvider); // 날이 바뀌면 다시 읽는다
    final prefs = ref.watch(sharedPreferencesProvider);
    List<int> read(String key, [String? stamp]) {
      final parts = prefs.getString(key)?.split(':') ?? const <String>[];
      if (stamp != null && (parts.isEmpty || parts.first != stamp)) return const [];
      return [for (final s in stamp == null ? parts : parts.skip(1)) int.tryParse(s) ?? 0];
    }

    final plan = read(_plan), month = read(_month, _thisMonth);
    return BuddyUse(
      // 예전 버전이 적은 두 칸짜리는 하루 10번이 기본이던 때라 횟수를 이어받지 않는다.
      dailyMax: plan.length == 3 && plan[0] > 0 ? plan[0] : buddyFree,
      monthlyMax: plan.length >= 2 && plan[1] > 0 ? plan[1] : 1000000,
      goal: read(_goal, _today).firstOrNull,
      today: read(_day, _today).firstOrNull ?? 0,
      tokens: month.firstOrNull ?? 0,
      turns: month.length == 2 ? month[1] : 0,
    );
  }

  Future<void> _save(String key, String value) async {
    await ref.read(sharedPreferencesProvider).setString(key, value);
    ref.invalidateSelf();
  }

  /// 부모가 한도를 정한다.
  Future<void> setPlan({int? daily, int? monthly}) =>
      _save(_plan, '${daily ?? state.dailyMax}:${monthly ?? state.monthlyMax}:2');

  /// 아이가 오늘 몇 번 할지 정한다. 이미 한 것보다 적게, 부모가 정한 것보다 많게는 못 한다.
  Future<void> setGoal(int n) =>
      _save(_goal, '$_today:${n.clamp(max(1, min(state.today, state.dailyMax)), state.dailyMax)}');

  void add(int tokens, {bool turn = true}) {
    final prefs = ref.read(sharedPreferencesProvider);
    final t = turn ? 1 : 0;
    prefs.setString(_day, '$_today:${state.today + t}');
    prefs.setString(_month, '$_thisMonth:${state.tokens + tokens}:${state.turns + t}');
    ref.invalidateSelf();
  }
}

final buddyUseProvider = NotifierProvider<BuddyUseNotifier, BuddyUse>(BuddyUseNotifier.new);

/// 대화 한 줄. 아이 말에는 고친 문장과 도움말이 붙을 수 있다.
class ChatLine {
  const ChatLine(this.text, {this.mine = false, this.ko = '', this.better = '', this.tip = '', this.more = ''});
  final String text;
  final bool mine;
  final String ko;
  final String better;
  final String tip;
  final String more;

  static String encode(List<ChatLine> lines) => jsonEncode([
    for (final l in lines)
      {
        't': l.text,
        if (l.mine) 'me': true,
        if (l.ko.isNotEmpty) 'ko': l.ko,
        if (l.better.isNotEmpty) 'b': l.better,
        if (l.tip.isNotEmpty) 'tip': l.tip,
        if (l.more.isNotEmpty) 'm': l.more,
      },
  ]);

  static List<ChatLine> decode(String raw) {
    try {
      return [
        for (final j in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          ChatLine(
            j['t'] as String,
            mine: j['me'] == true,
            ko: j['ko'] as String? ?? '',
            better: j['b'] as String? ?? '',
            tip: j['tip'] as String? ?? '',
            more: j['m'] as String? ?? '',
          ),
      ];
    } catch (_) {
      return const [];
    }
  }
}

/// AI와 나눈 대화 전부. 새것부터. 부모도 볼 수 있다.
final buddyChatsProvider = Provider.family<List<HeartNote>, String>(
  (ref, childId) => (ref.watch(heartNotesProvider(childId)).valueOrNull ?? const <HeartNote>[])
      .where((n) => n.kind == 'chat')
      .toList(),
);
