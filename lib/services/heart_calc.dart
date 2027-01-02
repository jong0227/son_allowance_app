import 'dart:convert';

// 하트 계산(순수 함수). DB에 쓰는 일은 heart_service.dart가 한다.
//
// 기본 원칙: 할 일은 기록만 하고, 하트는 부모가 칭찬 카드와 함께만 준다.
// 그래서 여기에는 "몇 개를 줄지" 계산이 없다. 기록을 세는 일만 한다.

/// 써 보면서 맞출 숫자를 한곳에 모아 둔다.
class HeartRules {
  HeartRules._();

  /// 부모 화면에 보여 주는 '보통 일주일에 주는 하트' 기준. 막지 않고 안내만 한다
  /// (두 부모가 비슷한 속도로 주게). 소원 가격표의 50 = 일주일에 맞춘 값.
  static const weeklyGuide = 50;

  /// 소원 가격은 이 여섯 칸만 쓴다(PLAN 2장).
  static const wishPrices = [10, 25, 50, 100, 200, 500];

  /// 하트 게임: 하트를 내지 않는다. 일주일에 하는 횟수와, 가게에서 쓰는 할인권 칸.
  static const spinsPerWeek = 2;

  /// 탐색을 끝내면 받는 뽑기권: 하루 1장, 일주일에 이만큼까지. 안 쓴 것은 다음 주에도 남는다.
  static const ticketsPerWeek = 3;
  static const spinCoupons = [3, 5];

  /// 하트 가게에서 파는 뽑기권: 장수 → 하트
  static const ticketPrices = {1: 20, 2: 30, 3: 40, 5: 50};

  /// 부모가 넣은 선물이 이만큼은 있어야 룰렛이 열린다.
  static const spinMinGifts = 2;
  static const spinMaxGifts = 8;

  /// 아이는 그날 체크를 다음 날 이 시각까지 고칠 수 있다(자기 전에 깜빡한 것).
  /// 그 뒤로는 부모만 고친다.
  static const childEditUntilHour = 6;

  /// 이 날짜 이후로 8~10주 지나면 부모에게 "졸업할까요?"를 묻는다.
  static const graduationAskAfter = Duration(days: 56);
}

DateTime _dayAfter(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// 영어 일기를 며칠째 이어 쓰고 있는지. 오늘 아직 안 썼으면 어제까지로 센다.
int diaryStreak(Iterable<DateTime> diaries, DateTime now) {
  final days = {for (final d in diaries) _dayAfter(d, 0)};
  final today = _dayAfter(now, 0);
  final last = days.contains(today) ? today : _dayAfter(today, -1);
  var n = 0;
  while (days.contains(_dayAfter(last, -n))) {
    n++;
  }
  return n;
}

/// 영어 일기를 하루도 빠짐없이 이레 이어 쓴 가장 최근 묶음의 첫날. 없으면 null.
/// 열나흘을 이어 쓰면 묶음이 둘이다. 어느 요일에 시작해도 된다.
DateTime? fullDiaryWeek(Iterable<DateTime> diaries) {
  final days = {for (final d in diaries) _dayAfter(d, 0)}.toList()..sort();
  DateTime? full, start;
  var n = 0;
  for (final (i, d) in days.indexed) {
    if (i == 0 || d != _dayAfter(days[i - 1], 1)) n = 0;
    if (n % 7 == 0) start = d;
    if (++n % 7 == 0) full = start;
  }
  return full;
}

/// 여섯 가지 힘. 마음 셋([byStory])은 할 일이 없으면 이야기·칭찬 개수를 보여 주고,
/// 부모가 넣은 할 일은 체크한 뒤 어땠는지 묻는다. 안 했다고 비율을 깎지 않는다
/// (마음이 숙제가 되지 않게. PLAN 1-1장).
enum HeartPower {
  self(1, '스스로', '스스로', '스스로 하기', 'power_1_self'),
  first(2, '먼저', '할 일 먼저', '할 일 먼저 하기', 'power_2_first'),
  others(3, '마음', '마음 헤아리기', '다른 사람 입장에서 생각하기', 'power_3_others', byStory: true),
  challenge(4, '도전', '도전하기', '포기하지 않고 도전하기', 'power_4_challenge', byStory: true),
  health(5, '튼튼', '튼튼하게', '건강하게 자라기', 'power_5_health'),
  siblings(6, '사이', '사이좋게', '오빠 동생 사이좋게', 'power_6_siblings', byStory: true);

  const HeartPower(this.no, this.short, this.label, this.title, this.icon, {this.byStory = false});
  final int no;

  /// 한 줄에 여섯을 놓을 때 쓰는 짧은 이름
  final String short;
  final String label;
  final String title;
  final String icon;
  final bool byStory;

  static HeartPower? of(int? no) {
    for (final p in values) {
      if (p.no == no) return p;
    }
    return null;
  }
}

/// 아이가 적은 글에 어울리는 힘을 짐작한다. 아이가 바꿀 수 있으니 틀려도 괜찮다.
HeartPower? guessPower(String text) {
  const words = {
    HeartPower.siblings: ['동생', '오빠', '언니', '누나', '형이', '형한테', '형이랑'],
    HeartPower.first: ['먼저', '전에', '미루지'],
    HeartPower.self: ['스스로', '혼자', '알아서'],
    HeartPower.challenge: ['끝까지', '도전', '어려', '처음', '다시 해'],
    HeartPower.health: ['운동', '줄넘기', '달리기', '자전거', '채소', '골고루', '스트레칭'],
    HeartPower.others: ['도와', '도왔', '양보', '고맙', '고마', '위로', '나눠'],
  };
  for (final MapEntry(:key, :value) in words.entries) {
    if (value.any(text.contains)) return key;
  }
  return null;
}

/// 금요일 저녁 6시부터 일요일까지는 가족회의를 준비하는 때다.
bool isMeetingTime(DateTime now) => now.weekday > 5 || (now.weekday == 5 && now.hour >= 18);

/// 'O번 중 O번'을 읽는다. 없으면 null.
({int total, int done})? timesOf(String proof) {
  final m = RegExp(r' (\d+)번 중 (\d+)번$').firstMatch(proof);
  return m == null ? null : (total: int.parse(m[1]!), done: int.parse(m[2]!));
}

/// AI가 한 주 기록을 보기 좋게 정리한 것과, 생각해 볼 질문. HeartNotes kind 'report'에 JSON으로 남긴다.
/// 무엇을 보여 주고 뭐라고 말할지는 아이의 몫이라, 자랑을 고르거나 발표할 말을 담는 칸은 두지 않는다.
class WeekReport {
  const WeekReport({
    required this.headline,
    this.steady = '',
    this.special = '',
    this.grown = '',
    this.extra = '',
    this.questions = const {},
    this.wonder = const [],
    this.asks = const [],
  });

  /// 한 줄로 말한 이번 주
  final String headline;
  final String steady, special, grown;

  /// 아이가 더 정리해 달라고 한 것
  final String extra;

  /// 한 일 → 그 일을 떠올리게 하는 질문. 답은 아이가 쓴다.
  final Map<String, String> questions;

  /// 한 주 전체를 돌아보는 질문
  final List<String> wonder;

  /// 아이가 부탁한 말들. 다시 정리할 때도 지킨다.
  final List<String> asks;

  /// 제목과 글. 빈 칸은 뺀다.
  List<(String, String)> get sections => [
        for (final (t, s) in [
          ('꾸준히 한 일', steady),
          ('특별했던 일', special),
          ('지난주보다 늘어난 일', grown),
          ('내가 더 넣은 것', extra),
        ])
          if (s.isNotEmpty) (t, s),
      ];

  /// 질문이 붙은 일의 글을 바꿔 적는다([names]는 지금 글 → 바꿀 글).
  WeekReport renamed(Map<String, String> names) => WeekReport.decode(jsonEncode({
        ...toJson(),
        'questions': {for (final e in questions.entries) names[e.key] ?? e.key: e.value},
      }))!;

  /// [pick]에 어울리는 질문. 날이 지나 숫자가 바뀌어도 찾는다.
  String? questionFor(String pick) {
    String bare(String t) => t.replaceFirst(WeekPitch._times, '');
    for (final MapEntry(:key, :value) in questions.entries) {
      if (bare(key) == bare(pick)) return value;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'headline': headline,
        'steady': steady,
        'special': special,
        'grown': grown,
        'extra': extra,
        'questions': questions,
        'wonder': wonder,
        'asks': asks,
      };

  String encode() => jsonEncode(toJson());

  static WeekReport? decode(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      String s(String k) => (j[k] as String? ?? '').trim();
      List<String> list(String k) =>
          (j[k] as List? ?? const []).whereType<String>().where((t) => t.trim().isNotEmpty).toList();
      if (s('headline').isEmpty) return null;
      return WeekReport(
        headline: s('headline'),
        steady: s('steady'),
        special: s('special'),
        grown: s('grown'),
        extra: s('extra'),
        questions: {
          for (final e in (j['questions'] as Map? ?? const {}).entries)
            if ('${e.value}'.trim().isNotEmpty) '${e.key}': '${e.value}'.trim(),
        },
        wonder: list('wonder'),
        asks: list('asks'),
      );
    } catch (_) {
      return null;
    }
  }
}

/// 가족회의 발표: 고른 자랑(글)과 하고 싶은 말. HeartNotes kind 'week'에 JSON으로 남긴다.
class WeekPitch {
  const WeekPitch(
      {this.say = '',
      this.picks = const [],
      this.powers = const {},
      this.why = const {},
      this.cards = const [],
      this.show = const []});
  final String say;

  /// 아이가 **스스로 한 일** 가운데 고른 자랑. 부모가 써 준 칭찬 글은 [cards]에 따로 둔다.
  final List<String> picks;

  /// 고른 자랑 → 힘 번호. 없으면 '기타 자랑하기'.
  final Map<String, int> powers;

  /// 고른 자랑 → 어떻게 했는지, 왜 뿌듯한지 한 줄
  final Map<String, String> why;

  /// 같이 보여 줄 받은 칭찬 카드 id
  final List<String> cards;

  /// 발표에 같이 보여 주려고 고른 한 주 정리의 제목([WeekReport.sections])
  final List<String> show;

  /// 여섯 힘과 기타에서 하나씩이면 딱 일곱. 고르는 일이 생각하는 연습이라 전부 늘어놓지 않는다.
  static const most = 7;
  static const mostCards = 3;

  WeekPitch copyWith(
          {String? say,
          List<String>? picks,
          Map<String, int>? powers,
          Map<String, String>? why,
          List<String>? cards,
          List<String>? show}) =>
      WeekPitch(
          say: say ?? this.say,
          picks: picks ?? this.picks,
          powers: powers ?? this.powers,
          why: why ?? this.why,
          cards: cards ?? this.cards,
          show: show ?? this.show);

  HeartPower? powerOf(String pick) => HeartPower.of(powers[pick]);

  /// 힘 순서대로(기타는 맨 뒤). 같은 힘 안에서는 고른 순서.
  List<String> get ordered => [
        for (final p in [...HeartPower.values, null])
          for (final t in picks)
            if (powerOf(t) == p) t,
      ];

  /// 고르거나 뺀다. 자리가 없으면 null.
  WeekPitch? toggle(String text, int? power) {
    if (picks.contains(text)) {
      return copyWith(
          picks: [...picks]..remove(text),
          powers: {...powers}..remove(text),
          why: {...why}..remove(text));
    }
    if (picks.length >= most) return null;
    return copyWith(picks: [...picks, text], powers: {...powers, if (power != null) text: power});
  }

  /// 칭찬 카드를 고르거나 뺀다. 자리가 없으면 null.
  WeekPitch? toggleCard(String id) {
    if (cards.contains(id)) return copyWith(cards: [...cards]..remove(id));
    return cards.length >= mostCards ? null : copyWith(cards: [...cards, id]);
  }

  WeekPitch toggleShow(String title) => copyWith(
      show: show.contains(title) ? ([...show]..remove(title)) : [...show, title]);

  /// 자랑을 고르고 제 말도 한 줄은 썼다.
  bool get ready => picks.isNotEmpty && (why.isNotEmpty || say.isNotEmpty);

  WeekPitch explain(String pick, String text) =>
      copyWith(why: {...why}..remove(pick)..addAll({if (text.isNotEmpty) pick: text}));

  /// '밥 잘 먹기 6번 중 5번'은 날이 지나면 숫자가 바뀐다. 고른 것과 쓴 말은 두고 숫자만 지금 것으로.
  /// [now]는 할 일 이름 → 지금 글.
  WeekPitch renew(Map<String, String> now) {
    String fresh(String p) => now[p.replaceFirst(_times, '')] ?? p;
    if (picks.every((p) => fresh(p) == p)) return this;
    return copyWith(
      picks: {for (final p in picks) fresh(p)}.toList(),
      powers: {for (final e in powers.entries) fresh(e.key): e.value},
      why: {for (final e in why.entries) fresh(e.key): e.value},
    );
  }

  static final _times = RegExp(r' \d+번( 중 \d+번)?$');

  /// 예전에는 칭찬 카드의 글이 자랑에 섞여 아빠 말이 아이 말처럼 나왔다. 카드로 옮긴다.
  /// [messages]는 카드 글 → 카드 id.
  WeekPitch splitCards(Map<String, String> messages) {
    final mixed = picks.where(messages.containsKey).toList();
    if (mixed.isEmpty) return this;
    return copyWith(
      picks: picks.where((p) => !messages.containsKey(p)).toList(),
      powers: {...powers}..removeWhere((k, _) => messages.containsKey(k)),
      cards: {...cards, for (final m in mixed) messages[m]!}.take(mostCards).toList(),
    );
  }

  bool get isEmpty => say.isEmpty && picks.isEmpty && cards.isEmpty;

  String encode() =>
      jsonEncode({'say': say, 'picks': picks, 'powers': powers, 'why': why, 'cards': cards, 'show': show});

  static WeekPitch decode(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      Map<String, T> map<T>(String key) => {
            if (j[key] case final Map m)
              for (final e in m.entries)
                if (e.value is T) '${e.key}': e.value as T,
          };
      List<String> list(String key, int most) =>
          (j[key] as List? ?? const []).whereType<String>().take(most).toList();
      return WeekPitch(
        say: j['say'] as String? ?? '',
        picks: list('picks', most),
        powers: map<int>('powers'),
        why: map<String>('why'),
        cards: list('cards', mostCards),
        show: list('show', 9),
      );
    } catch (_) {
      return const WeekPitch();
    }
  }

  @override
  bool operator ==(Object other) => other is WeekPitch && other.encode() == encode();
  @override
  int get hashCode => encode().hashCode;
}

/// 이야기에 달린 댓글 하나. HeartNotes kind 'comment'에 JSON으로 남긴다.
class StoryComment {
  const StoryComment(
      {required this.id,
      required this.storyId,
      required this.author,
      required this.text,
      required this.date,
      this.replyTo});
  final String id, storyId, author, text;
  final DateTime date;

  /// 답글이면 그 댓글의 id
  final String? replyTo;

  static String encode({required String storyId, String? replyTo, required String text}) =>
      jsonEncode({'to': storyId, 're': ?replyTo, 'text': text});

  static StoryComment? decode(String id, String author, DateTime date, String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return StoryComment(
          id: id,
          author: author,
          date: date,
          storyId: j['to'] as String,
          replyTo: j['re'] as String?,
          text: j['text'] as String);
    } catch (_) {
      return null;
    }
  }
}

enum AskKind {
  wish('ask'),
  idea('idea');

  const AskKind(this.kind);

  /// HeartNotes의 kind. 저장값이라 바꾸지 말 것.
  final String kind;
}

/// 기다리는 중 | 들어줬거나 다 됐음 | 지금은 말로 답함(앱에 바라는 점에서는 '해결 중').
/// 이름이 저장값이라 바꾸지 말 것.
enum AskStatus { wait, yes, later }

/// 물어본 것 하나: 원하는 소원, 앱에 바라는 점
class Ask {
  const Ask(
      {required this.id,
      required this.author,
      required this.date,
      required this.text,
      this.why = '',
      this.area = '',
      this.status = AskStatus.wait,
      this.reply = '',
      this.answeredBy = ''});
  final String id, author, text, why, area, reply, answeredBy;
  final DateTime date;
  final AskStatus status;

  /// 이 폰에서 이 답을 봤는지 기억하는 이름
  String get mark => '${id}_${status.name}';

  String encode() => jsonEncode({
        'text': text,
        if (why.isNotEmpty) 'why': why,
        if (area.isNotEmpty) 'area': area,
        if (status != AskStatus.wait) 'st': status.name,
        if (reply.isNotEmpty) 're': reply,
        if (answeredBy.isNotEmpty) 'by': answeredBy,
      });

  Ask answered(AskStatus status, {String reply = '', required String by}) => Ask(
      id: id,
      author: author,
      date: date,
      text: text,
      why: why,
      area: area,
      status: status,
      reply: reply,
      answeredBy: by);

  static Ask? decode(String id, String author, DateTime date, String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      String s(String k) => j[k] as String? ?? '';
      return Ask(
          id: id,
          author: author,
          date: date,
          text: j['text'] as String,
          why: s('why'),
          area: s('area'),
          status: AskStatus.values.asNameMap()[j['st']] ?? AskStatus.wait,
          reply: s('re'),
          answeredBy: s('by'));
    } catch (_) {
      return null;
    }
  }
}

/// 댓글을 인스타처럼 늘어놓는다: 댓글, 그 아래 답글들. 답글의 답글도 같은 묶음에 들어간다.
/// 원래 댓글이 지워졌으면 답글이 댓글 자리로 올라온다.
List<({StoryComment top, List<StoryComment> replies})> threads(Iterable<StoryComment> all) {
  final byId = {for (final c in all) c.id: c};
  StoryComment root(StoryComment c) {
    final passed = <String>{};
    while (c.replyTo != null && byId[c.replyTo] != null && passed.add(c.id)) {
      c = byId[c.replyTo]!;
    }
    return c;
  }

  final sorted = all.toList()..sort((a, b) => a.date.compareTo(b.date));
  final out = <String, ({StoryComment top, List<StoryComment> replies})>{};
  for (final c in sorted) {
    final r = root(c);
    final t = out.putIfAbsent(r.id, () => (top: r, replies: []));
    if (r.id != c.id) t.replies.add(c);
  }
  return out.values.toList();
}

/// 영어 낱말 수
int englishWords(String text) => RegExp(r"[A-Za-z]+(?:['’][A-Za-z]+)*").allMatches(text).length;

/// 할 일 이름에 어울리는 픽셀 아이콘. 못 고르면 힘 아이콘, 그것도 없으면 기록장.
String taskIcon(String title, {int? power}) {
  bool has(List<String> words) => words.any(title.contains);
  if (has(['영어'])) return 'act_english';
  if (has(['밥', '먹기', '식사', '반찬', '그릇', '식기', '설거지'])) return 'task_meal';
  if (has(['가방', '준비물'])) return 'task_bag';
  if (has(['양치', '샤워', '씻'])) return 'task_brush';
  if (has(['옷', '갈아입'])) return 'task_clothes';
  if (has(['책', '독서', '읽', '도서관'])) return 'act_reading';
  if (has(['방 ', '정리', '청소', '분리수거'])) return 'task_room';
  return HeartPower.of(power)?.icon ?? 'day_record';
}

/// 하루 기록에 복사해 두는 할 일 한 줄.
class DayTask {
  final String id;
  final String title;
  final String group;

  /// 여섯 가지 힘 중 어디인지(1~6). 기본 할 일은 null.
  final int? power;

  /// 고른 요일 중 하루만 하면 되는 일
  final bool once;

  /// [once]인 일의 그 주 마지막 요일(0=월 … 6=일)
  final int lastDay;

  const DayTask(
      {required this.id,
      required this.title,
      required this.group,
      this.power,
      this.once = false,
      this.lastDay = 6});

  Map<String, dynamic> toJson() =>
      {
        'id': id,
        'title': title,
        'group': group,
        if (power != null) 'power': power,
        if (once) 'once': lastDay,
      };

  static DayTask? fromJson(dynamic j) {
    if (j is! Map) return null;
    final id = j['id'];
    if (id is! String || id.isEmpty) return null;
    return DayTask(
      id: id,
      title: j['title'] is String ? j['title'] as String : '',
      group: j['group'] is String ? j['group'] as String : 'basic',
      power: j['power'] is int ? j['power'] as int : null,
      once: j['once'] is int,
      lastDay: j['once'] is int ? j['once'] as int : 6,
    );
  }

  static String encodeList(List<DayTask> tasks) =>
      jsonEncode(tasks.map((t) => t.toJson()).toList());

  /// 손상된 항목은 건너뛴다(다른 버전 폰이 쓴 값이 섞여도 기록 화면이 멈추지 않게).
  static List<DayTask> decodeList(String raw) {
    try {
      final v = jsonDecode(raw);
      if (v is! List) return const [];
      return v.map(DayTask.fromJson).whereType<DayTask>().toList();
    } catch (_) {
      return const [];
    }
  }
}

/// 요일 값에 더하는 표시: 고른 요일 중 하루만 하면 된다. 예전 버전 앱은 모르고 고른 날마다 보여 준다.
const onceAWeek = 128;

/// '하루만' 하는 일을 그날 목록에서 뺀다. [done]은 그날, [elsewhere]는 같은 주 다른 날에 해낸 것.
/// 다른 날에 했으면 빠진다. 둘 다 안 했으면 마지막 요일에만 남겨, 앞의 날을 빠뜨린 날로 만들지 않는다.
/// 어제까지는 아직 체크할 수 있어 그대로 둔다.
List<DayTask> settleOnce(List<DayTask> tasks,
    {required DateTime date,
    required DateTime today,
    required Set<String> done,
    required Set<String> elsewhere}) {
  final old = dayOf(date).isBefore(DateTime(today.year, today.month, today.day - 1));
  return [
    for (final t in tasks)
      if (!t.once ||
          done.contains(t.id) ||
          (!elsewhere.contains(t.id) && !(old && date.weekday - 1 < t.lastDay)))
        t,
  ];
}

/// '숙제가 없었어요' 표시. 할 일 id 뒤에 붙인 체크로 남긴다(새 표 없음). 그날 목록과 비율에서 빠진다.
String noneOf(String taskId) => '$taskId~none';

/// 없는 날이 있는 할 일인지
bool canBeNone(String title) => title.contains('숙제');

bool isNone(DayTask t, Set<String> done) => done.contains(noneOf(t.id)) && !done.contains(t.id);

/// 요일 비트(0=월 … 6=일)에 그 날짜가 들어 있는지.
bool runsOn(int weekdays, DateTime date) => (weekdays >> (date.weekday - 1)) & 1 == 1;

String ymd(DateTime d) =>
    '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// 그 주의 월요일
DateTime mondayOf(DateTime d) => dayOf(d).subtract(Duration(days: d.weekday - 1));

/// 칭찬 카드를 모아 보는 기간
enum PraisePeriod {
  week('주별'),
  month('월별'),
  all('전체');

  const PraisePeriod(this.label);
  final String label;
}

/// 기간 하나: [from]부터 [to] 전날까지. 전체는 둘 다 null.
class PraiseSpan {
  const PraiseSpan(this.label, [this.from, this.to]);
  final String label;
  final DateTime? from;
  final DateTime? to;

  bool has(DateTime d) => (from == null || !d.isBefore(from!)) && (to == null || d.isBefore(to!));
}

/// [today]가 든 주(달)에서 [back]번 앞의 기간.
PraiseSpan praiseSpan(PraisePeriod period, DateTime today, int back) {
  String year(DateTime d) => d.year == today.year ? '' : '${d.year}년 ';
  switch (period) {
    case PraisePeriod.all:
      return const PraiseSpan('전체');
    case PraisePeriod.week:
      final m = mondayOf(today);
      final from = DateTime(m.year, m.month, m.day - 7 * back);
      final last = DateTime(from.year, from.month, from.day + 6);
      final month = last.month == from.month ? '' : '${last.month}월 ';
      final label = switch (back) {
        0 => '이번 주',
        1 => '지난주',
        _ => '${year(from)}${from.month}월 ${from.day}일~$month${last.day}일',
      };
      return PraiseSpan(label, from, DateTime(from.year, from.month, from.day + 7));
    case PraisePeriod.month:
      final from = DateTime(today.year, today.month - back);
      final label = back == 0 ? '이번 달' : '${year(from)}${from.month}월';
      return PraiseSpan(label, from, DateTime(from.year, from.month + 1));
  }
}

/// 아이가 그날 체크를 아직 고칠 수 있는지(다음 날 [HeartRules.childEditUntilHour]시 전까지).
bool childCanEdit(DateTime date, DateTime now) => now.isBefore(
    dayOf(date).add(const Duration(days: 1, hours: HeartRules.childEditUntilHour)));

/// 기록 격자 한 칸의 상태
enum DayMark {
  /// 기본을 다 함
  full,

  /// 몇 개 함(한 만큼 인정 — 빨간색이 아니라 그냥 일부 채움)
  partial,

  /// 하나도 안 함: 회색 '–'
  none,

  /// 쉼(아픈 날·여행)
  rest,

  /// 그날 기본 할 일이 없었음
  empty,
}

/// 하루를 기록 격자 한 칸으로 요약한다. 기본(basic) 할 일만 센다.
DayMark markDay({required List<DayTask> tasks, required Set<String> doneTaskIds, bool rest = false}) {
  if (rest) return DayMark.rest;
  final basics = tasks.where((t) => t.group == 'basic').toList();
  if (basics.isEmpty) return DayMark.empty;
  final done = basics.where((t) => doneTaskIds.contains(t.id)).length;
  if (done == basics.length) return DayMark.full;
  return done == 0 ? DayMark.none : DayMark.partial;
}

/// 원장 합계 = 잔액. 지워진 줄은 빼고 넘겨야 한다.
int heartBalance(Iterable<int> amounts) => amounts.fold(0, (a, b) => a + b);

/// 가장 많이 빠진 할 일. 하루하루의 (할 일, 해낸 id)를 받아 가장 많이 빠진 횟수와 그 이름들.
/// 가족회의에서만 쓴다. 아이 화면에는 보여 주지 않는다(PLAN 1-1장).
({int count, List<String> titles}) mostMissed(Iterable<(List<DayTask>, Set<String>)> days) {
  final count = <String, int>{};
  final title = <String, String>{};
  for (final (tasks, done) in days) {
    for (final t in tasks) {
      if (done.contains(t.id)) continue;
      count[t.id] = (count[t.id] ?? 0) + 1;
      title[t.id] = t.title;
    }
  }
  final top = count.values.fold(0, (a, b) => a > b ? a : b);
  return (count: top, titles: [for (final id in count.keys) if (count[id] == top) title[id]!]);
}
