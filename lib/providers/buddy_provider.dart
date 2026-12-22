import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../data/app_database.dart';
import '../demo.dart';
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
  (ref) => kDemo || ref.watch(buddyKeyProvider).valueOrNull != null,
);

typedef BuddyMaker = Buddy Function({
  required int level,
  required String opening,
  required List<String> learned,
});

final buddyMakerProvider = Provider<BuddyMaker>((ref) {
  final key = ref.watch(buddyKeyProvider).valueOrNull;
  return ({required level, required opening, required learned}) => key == null
      ? SampleBuddy()
      : ClaudeBuddy(key, level: level, opening: opening, learned: learned);
});

/// 하루에 AI와 주고받을 수 있는 횟수(요금과 화면 시간 때문에). 이 폰에만 센다.
const buddyTurnsPerDay = 20;

class BuddyTurnsNotifier extends Notifier<int> {
  static const _key = 'buddyTurns';

  @override
  int build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key)?.split(':');
    final today = ymd(ref.watch(todayProvider));
    return saved != null && saved.length == 2 && saved.first == today
        ? int.tryParse(saved.last) ?? 0
        : 0;
  }

  void add() {
    state++;
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, '${ymd(ref.read(todayProvider))}:$state');
  }
}

final buddyTurnsProvider = NotifierProvider<BuddyTurnsNotifier, int>(BuddyTurnsNotifier.new);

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
