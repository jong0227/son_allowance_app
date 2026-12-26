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
import 'heart_provider.dart';
import 'settings_provider.dart';

/// AI 인증키. **이 폰의 파일 하나에만** 둔다.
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

/// AI 영어 친구를 쓸 수 있는지. 시험용 앱은 인증키 없이 정해진 대답으로 보여 준다.
final buddyOnProvider = Provider<bool>(
  (ref) => kDemo || ref.watch(practiceProvider) != null || ref.watch(buddyKeyProvider).valueOrNull != null,
);

typedef BuddyMaker =
    Buddy Function({required int level, required String opening, required List<String> learned});

final buddyMakerProvider = Provider<BuddyMaker>((ref) {
  // 부모 체험에서는 인증키를 쓰지 않는다(요금이 들지 않게).
  final key = ref.watch(practiceProvider) != null
      ? null
      : ref.watch(buddyKeyProvider).valueOrNull;
  void use(int tokens, {bool turn = true}) =>
      ref.read(buddyUseProvider.notifier).add(tokens, turn: turn);
  return ({required level, required opening, required learned}) => key == null
      ? SampleBuddy(onUse: use)
      : ClaudeBuddy(key, level: level, opening: opening, learned: learned, onUse: use);
});

typedef PitchMaker =
    Buddy Function({required String about, required String opening, required String draft});

/// 가족회의 발표를 도와주는 AI. 영어 친구와 같은 인증키·횟수·토큰을 쓴다.
final pitchMakerProvider = Provider<PitchMaker>((ref) {
  final key = ref.watch(practiceProvider) != null
      ? null
      : ref.watch(buddyKeyProvider).valueOrNull;
  void use(int tokens, {bool turn = true}) =>
      ref.read(buddyUseProvider.notifier).add(tokens, turn: turn);
  return ({required about, required opening, required draft}) => key == null
      ? SampleBuddy.pitch(onUse: use)
      : ClaudeBuddy.pitch(key, about: about, opening: opening, draft: draft, onUse: use);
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
const buddyDailyChoices = [5, 10, 15, 20];
const buddyMonthlyChoices = [500000, 1000000, 1500000, 2500000];

/// AI를 얼마나 썼고 얼마나 남았는지. 요금 계정의 잔액은 인증키로 볼 수 없어서 이 폰에서 직접 센다.
class BuddyUse {
  const BuddyUse({
    this.dailyMax = 10,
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
      dailyMax: plan.length == 2 && plan[0] > 0 ? plan[0] : 10,
      monthlyMax: plan.length == 2 && plan[1] > 0 ? plan[1] : 1000000,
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
      _save(_plan, '${daily ?? state.dailyMax}:${monthly ?? state.monthlyMax}');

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
  const ChatLine(this.text, {this.mine = false, this.ko = '', this.better = '', this.tip = ''});
  final String text;
  final bool mine;
  final String ko;
  final String better;
  final String tip;

  static String encode(List<ChatLine> lines) => jsonEncode([
    for (final l in lines)
      {
        't': l.text,
        if (l.mine) 'me': true,
        if (l.ko.isNotEmpty) 'ko': l.ko,
        if (l.better.isNotEmpty) 'b': l.better,
        if (l.tip.isNotEmpty) 'tip': l.tip,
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
