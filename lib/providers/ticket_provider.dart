import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../data/playgrounds.dart';
import '../services/heart_calc.dart';
import '../services/heart_service.dart';
import 'heart_provider.dart';
import 'quiz_provider.dart';

/// 뽑기권을 받는 네 가지 길
enum TicketWay {
  play('놀이터', '장면마다 다 만져 보기', 'game_marble'),
  topic('심화 문제', '수학·과학 지도에서 풀기', 'mode_math'),
  quiz('경제 퀴즈', '이번 주 3문제 다 풀기', 'coin'),
  brilliant('Brilliant', '하고 나서 오늘 할 일에 체크', 'mode_science');

  const TicketWay(this.title, this.how, this.icon);
  final String title, how, icon;
}

/// 지금 뽑기권을 받을 수 있는지 한눈에 보는 상태
class TicketGuide {
  const TicketGuide({
    required this.left,
    required this.week,
    required this.today,
    required this.quizDone,
    required this.fresh,
    required this.brilliant,
  });

  /// 쓸 수 있는 장수, 이번 주에 스스로 받은 장수
  final int left, week;

  /// 놀이터·심화 문제·Brilliant를 지금 하면 어떻게 되는지. 하루 한도를 셋이 같이 쓴다.
  final TicketGain today;

  /// 이번 주 퀴즈를 이미 다 풀었는지(남은 문제가 없을 때도)
  final bool quizDone;

  /// 과목마다 아직 뽑기권을 안 받은 놀이 수
  final Map<PlaySubject, int> fresh;

  /// Brilliant 할 일이 있는 아이인지
  final bool brilliant;

  bool get weekFull => today == TicketGain.weekFull;

  bool can(TicketWay way) => switch (way) {
    TicketWay.quiz => !weekFull && !quizDone,
    TicketWay.play => today == TicketGain.got && fresh.values.any((n) => n > 0),
    TicketWay.topic || TicketWay.brilliant => today == TicketGain.got,
  };

  /// 길 옆에 붙는 짧은 말
  String note(TicketWay way) => can(way)
      ? '지금 1장!'
      : way == TicketWay.quiz && quizDone
      ? '다 풀었어'
      : weekFull
      ? '월요일에'
      : today == TicketGain.dayFull
      ? '내일 또'
      : '다 했어';

  String get headline => weekFull
      ? '이번 주 ${HeartRules.ticketsPerWeek}장을 다 받았어! 월요일부터 또 받을 수 있어.'
      : today == TicketGain.got
      ? '아래에서 하나를 끝까지 하면 뽑기권 1장!'
      : can(TicketWay.quiz)
      ? '오늘은 1장 받았어. 퀴즈를 다 풀면 더 받아!'
      : '오늘은 1장 받았어! 내일 또 받을 수 있어.';
}

/// 게임이 꺼져 있으면 null(뽑기권이 없다).
final ticketGuideProvider = Provider.family<TicketGuide?, String>((ref, childId) {
  if ((ref.watch(spinGiftsProvider).valueOrNull ?? const []).length < HeartRules.spinMinGifts) {
    return null;
  }
  final notes = ref.watch(heartNotesProvider(childId)).valueOrNull;
  if (notes == null) return null;
  final day = ref.watch(todayProvider);
  final mine = notes.where((n) => n.kind == 'ticket').toList();
  final got = {for (final t in mine) t.message};
  final quiz = ref.watch(quizStateProvider(childId)).valueOrNull;
  final count = ref.watch(ticketsProvider(childId));
  return TicketGuide(
    left: count.left,
    week: count.week,
    today: HeartService.ticketChance(mine, day),
    quizDone:
        got.contains(HeartService.quizTicket(day)) ||
        (quiz != null && (quiz.weekDone || quiz.bankEmpty)),
    fresh: {
      for (final s in PlaySubject.values)
        s: s.games.where((g) => !got.contains('${s.name}.play.${g.$1}')).length,
    },
    brilliant: (ref.watch(heartTasksProvider(childId)).valueOrNull ?? const <HeartTask>[]).any(
      (t) => t.graduatedAt == null && HeartService.isBrilliant(t.title),
    ),
  );
});
