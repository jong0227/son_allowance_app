import 'package:flutter/material.dart';
import '../services/heart_calc.dart';

// 하트 모드에서 날마다 바뀌는 질문·단어·도전과, 글을 시작하게 돕는 첫마디.
// 늘리고 싶으면 목록에 한 줄만 더하면 된다. 인터넷도 AI도 쓰지 않는다.

/// 날짜로 하나를 고른다. 같은 날에는 어느 폰에서 봐도 같다.
T pickOfDay<T>(List<T> list, DateTime date) =>
    list[DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        list.length];

/// 오늘의 질문 120개. 넉 달 동안 겹치지 않는다. 정답이 없고 한 줄로 답할 수 있는 것만.
const dailyQuestions = [
  '오늘 가장 많이 웃었던 순간은?',
  '오늘 나를 웃게 한 말은?',
  '구름을 탈 수 있다면 어디로 갈까?',
  '오늘 가장 열심히 한 일은?',
  '우리 집에서 제일 좋아하는 자리는?',
  '오늘 고마웠던 사람은 누구야?',
  '로봇 친구가 생기면 뭘 시킬까?',
  '오늘 처음 해 본 일이 있어?',
  '친구가 속상할 때 뭐라고 해 줄까?',
  '오늘 들은 소리 중에 기억나는 건?',
  '오늘 새로 알게 된 것은?',
  '하루 동안 어른이 된다면 뭘 할까?',
  '요즘 나를 두근거리게 하는 것은?',
  '오늘 양보한 일이나 양보받은 일은?',
  '내가 책을 쓴다면 제목은?',
  '오늘 누군가를 도와준 일이 있어?',
  '오늘 틀렸지만 괜찮았던 일은?',
  '가장 좋아하는 냄새는 뭐야?',
  '비밀 기지를 만든다면 어디에?',
  '오늘 급식이나 밥에서 놀란 맛은?',
  '오늘 조금 어려웠던 일은 뭐야?',
  '내가 선생님이라면 뭘 가르칠까?',
  '오늘 마음이 따뜻했던 순간은?',
  '십 년 뒤의 나에게 물어보고 싶은 건?',
  '요즘 연습하고 있는 것은?',
  '내일 기대되는 일은?',
  '새로운 색을 만든다면 이름은?',
  '오늘 누가 나를 도와줬어?',
  '자기 전에 하면 기분 좋은 일은?',
  '우주에 하나만 가져간다면?',
  '요즘 가장 잘하고 싶은 것은?',
  '오늘 가장 조용했던 때는 언제야?',
  '내가 잘 기다린 일이 있었어?',
  '동생이나 친구에게 배운 것은?',
  '오늘 하늘은 어떤 모습이었어?',
  '오늘 먹은 것 중에 최고는?',
  '가게를 연다면 뭘 팔까?',
  '오늘 다시 해 보고 싶은 놀이는?',
  '내 몸에서 제일 고마운 곳은?',
  '무서웠는데 해 보니 괜찮았던 건?',
  '친구에게 해 주고 싶은 말은?',
  '오늘 가장 궁금했던 것은?',
  '시간을 멈출 수 있다면 언제 멈출까?',
  '우리 가족의 좋은 점 하나는?',
  '오늘 속상했던 일이 있었어?',
  '내가 만든 음식이 있다면 이름은?',
  '오늘 친구의 멋진 점을 봤어?',
  '요즘 자주 부르는 노래는?',
  '투명 인간이 된다면 뭘 해 볼까?',
  '비 오는 날 하고 싶은 일은?',
  '오늘 스스로 정한 일은 뭐야?',
  '공룡이 우리 반에 온다면?',
  '오늘 나에게 칭찬 한마디를 한다면?',
  '사과하고 싶은 사람이 있어?',
  '오늘 손으로 만든 것이 있어?',
  '내가 제일 나다울 때는 언제야?',
  '엄마 아빠에게 궁금한 것은?',
  '한 달 동안 방학이라면 뭘 할까?',
  '오늘 나에게 별점을 준다면 왜?',
  '요즘 조금씩 늘고 있는 실력은?',
  '요즘 자꾸 생각나는 것은?',
  '오늘 누구의 마음이 궁금했어?',
  '세상에 없는 동물을 상상해 볼까?',
  '오늘 가장 맛있게 웃은 사람은 누구?',
  '오늘 용기를 냈던 순간은?',
  '내가 아끼는 물건과 그 까닭은?',
  '어려울 때 나에게 해 줄 응원은?',
  '오늘 길에서 본 것 하나는?',
  '하루를 다시 산다면 뭘 바꿀까?',
  '마법 연필이 있다면 뭘 그릴까?',
  '요즘 친해지고 싶은 친구는?',
  '오늘 참 잘했다 싶은 선택은?',
  '우리 가족이 함께 해 보고 싶은 일은?',
  '가장 기억에 남는 꿈은 뭐야?',
  '엄마 아빠와 닮은 점은?',
  '오늘 시간이 빨리 간 때는 언제야?',
  '오늘 본 것 중에 가장 신기했던 것은?',
  '작은 개미가 된다면 뭘 볼까?',
  '오늘 포기하지 않은 일은?',
  '우리 동네에서 좋아하는 곳은?',
  '화가 났을 때 나를 도와주는 것은?',
  '나만 아는 재미있는 놀이는?',
  '오늘 고맙다고 못 한 사람이 있어?',
  '내일의 나에게 부탁할 일은?',
  '내가 만든 규칙이 하나 생긴다면?',
  '비밀 문을 열면 뭐가 있을까?',
  '요즘 새로 좋아진 음식은?',
  '오늘 마음이 쿵 했던 일은?',
  '오늘 참기 어려웠던 일은?',
  '내가 대통령이라면 뭘 바꿀까?',
  '오늘 몸을 움직여서 신났던 일은?',
  '가족을 웃게 하는 나만의 방법은?',
  '지금 내 마음을 날씨로 말하면?',
  '처음 만난 친구에게 뭐라고 할까?',
  '오늘 배운 것을 한 줄로 말하면?',
  '요즘 걱정되는 일이 있어?',
  '동물과 말할 수 있다면 뭐라고 할까?',
  '눈이 펑펑 오면 제일 먼저 할 일은?',
  '오늘 내가 먼저 한 일은?',
  '좋아하는 책 속에 들어간다면?',
  '오늘 누구와 있을 때 편했어?',
  '작년의 나보다 잘하게 된 것은?',
  '오늘 아쉬웠던 일은 뭐야?',
  '한 가지 소리만 낼 수 있다면?',
  '어른이 되면 꼭 해 보고 싶은 것은?',
  '할머니 할아버지께 하고 싶은 말은?',
  '오늘 나를 쉬게 해 준 것은?',
  '내 하루를 영화로 만들면 제목은?',
  '오늘 끝까지 해낸 일은?',
  '요즘 고치고 싶은 버릇은?',
  '누군가에게 선물한다면 뭘 줄까?',
  '오늘 제일 용감한 말은 뭐였어?',
  '지금 가장 갖고 싶은 능력은?',
  '바닷속에 집이 있다면 어떨까?',
  '오늘 함께해서 더 좋았던 일은?',
  '내가 친구라면 나의 어디가 좋을까?',
  '이번 주에 가장 기억에 남는 일은?',
  '다음 주말에 하고 싶은 일은?',
  '오늘 눈물이 날 뻔한 일이 있어?',
  '내가 발명하고 싶은 물건은?',
];

/// 오늘의 영어 단어 세 개. 한 묶음이 한 문장에 어울리게.
const dailyWords = [
  [('happy', '행복한'), ('friend', '친구'), ('play', '놀다')],
  [('hungry', '배고픈'), ('lunch', '점심'), ('delicious', '맛있는')],
  [('rainy', '비 오는'), ('umbrella', '우산'), ('walk', '걷다')],
  [('excited', '신난'), ('game', '게임'), ('win', '이기다')],
  [('tired', '피곤한'), ('sleep', '자다'), ('early', '일찍')],
  [('school', '학교'), ('teacher', '선생님'), ('learn', '배우다')],
  [('proud', '자랑스러운'), ('try', '해 보다'), ('again', '다시')],
  [('family', '가족'), ('dinner', '저녁 식사'), ('together', '함께')],
  [('funny', '웃긴'), ('story', '이야기'), ('laugh', '웃다')],
  [('cold', '추운'), ('jacket', '겉옷'), ('wear', '입다')],
  [('kind', '친절한'), ('help', '돕다'), ('thank', '고마워하다')],
  [('book', '책'), ('read', '읽다'), ('favorite', '가장 좋아하는')],
  [('fast', '빠른'), ('run', '달리다'), ('park', '공원')],
  [('difficult', '어려운'), ('finish', '끝내다'), ('homework', '숙제')],
  [('animal', '동물'), ('cute', '귀여운'), ('watch', '보다')],
  [('brave', '용감한'), ('scared', '무서워하는'), ('jump', '뛰다')],
  [('music', '음악'), ('listen', '듣다'), ('loud', '시끄러운')],
  [('clean', '깨끗한'), ('room', '방'), ('morning', '아침')],
  [('sad', '슬픈'), ('sorry', '미안한'), ('hug', '안아 주다')],
  [('build', '짓다'), ('block', '블록'), ('tall', '높은')],
];

/// AI 여우가 먼저 거는 말(영어, 뜻)
const buddyOpenings = [
  ('Hi! What did you do today?', '안녕! 오늘 뭐 했어?'),
  ('Hello! What was fun today?', '안녕! 오늘 뭐가 재미있었어?'),
  ('Hi! What did you eat today?', '안녕! 오늘 뭐 먹었어?'),
  ('Hey! Who did you play with today?', '안녕! 오늘 누구랑 놀았어?'),
  ('Hi! What made you smile today?', '안녕! 오늘 뭐 때문에 웃었어?'),
  ('Hello! Did you learn something new today?', '안녕! 오늘 새로 배운 게 있어?'),
  ('Hi! Where did you go today?', '안녕! 오늘 어디에 갔어?'),
  ('Hey! What was hard today?', '안녕! 오늘 뭐가 어려웠어?'),
];

/// 오늘의 도전. 체크하지 않는다. 해 봤으면 이야기로 남기고, 안 해도 아무 일 없다
/// (마음이 숙제가 되지 않게. PLAN 1-1장). 힘이 날마다 바뀌도록 여섯 가지를 돌아가며 둔다.
const dailyChallenges = [
  (HeartPower.others, '가족에게 "오늘 어땠어?" 하고 물어보기'),
  (HeartPower.challenge, '어제 어려웠던 것 한 번 더 해 보기'),
  (HeartPower.siblings, '좋아하는 것 하나 나눠 주기'),
  (HeartPower.self, '내일 입을 옷 미리 골라 두기'),
  (HeartPower.first, '놀기 전에 할 일 하나 먼저 끝내기'),
  (HeartPower.health, '안 먹던 반찬 한 입 먹어 보기'),
  (HeartPower.others, '고마운 사람에게 고맙다고 말하기'),
  (HeartPower.challenge, '틀려도 끝까지 풀어 보기'),
  (HeartPower.siblings, '같이 할 놀이를 먼저 물어보기'),
  (HeartPower.self, '부르기 전에 먼저 일어나 보기'),
  (HeartPower.first, '가장 하기 싫은 것부터 해 보기'),
  (HeartPower.health, '밖에서 10분 뛰어놀기'),
  (HeartPower.others, '친구 말을 끝까지 들어 주기'),
  (HeartPower.challenge, '한 번도 안 해 본 것 하나 해 보기'),
  (HeartPower.siblings, '칭찬 한마디 해 주기'),
  (HeartPower.self, '내가 쓴 자리 스스로 치우기'),
  (HeartPower.first, '숙제 시작 시간을 내가 정하기'),
  (HeartPower.health, '물 한 컵 더 마시기'),
  (HeartPower.others, '누가 도움이 필요한지 찾아보기'),
  (HeartPower.challenge, '모르는 것 하나 질문해 보기'),
  (HeartPower.siblings, '다투면 먼저 말 걸어 보기'),
  (HeartPower.self, '알람 없이 할 일 하나 떠올리기'),
  (HeartPower.first, '미뤄 둔 일 하나 끝내기'),
  (HeartPower.health, '자기 전에 기지개 쭉 켜기'),
];

/// 도전 이야기 끝에 붙는 표시. 부모가 무엇에 대한 이야기인지 알 수 있게 글에 함께 남긴다.
const challengeMark = '\n— 오늘의 도전: ';

/// 글과 도전을 나눈다. 도전 이야기가 아니면 challenge는 null.
({String text, String? challenge}) splitChallenge(String message) {
  final i = message.lastIndexOf(challengeMark);
  return i < 0
      ? (text: message, challenge: null)
      : (text: message.substring(0, i), challenge: message.substring(i + challengeMark.length));
}

/// 기분. 좋고 나쁜 기분을 나누지 않는다.
typedef Mood = ({String label, IconData icon, Color color});
const List<Mood> moods = [
  (label: '신나', icon: Icons.sentiment_very_satisfied, color: Color(0xFFE07A1F)),
  (label: '편안해', icon: Icons.sentiment_satisfied, color: Color(0xFF2E8B6A)),
  (label: '고마워', icon: Icons.volunteer_activism, color: Color(0xFF9A6A00)),
  (label: '속상해', icon: Icons.sentiment_dissatisfied, color: Color(0xFF3F68B5)),
  (label: '화나', icon: Icons.sentiment_very_dissatisfied, color: Color(0xFFB4462F)),
  (label: '피곤해', icon: Icons.bedtime, color: Color(0xFF7461BD)),
];

Mood? moodOf(String? label) => moods.where((m) => m.label == label).firstOrNull;

// 기분·질문·별점은 제목 칸에 글자로 남긴다. 표를 바꾸지 않아 옛 버전 폰에서도 그대로 보인다.

const _sep = ' · ';

String mindTitle(String? mood, String? question) => [?mood, ?question].join(_sep);

({String? mood, String? question}) splitMindTitle(String? title) {
  if (title == null || title.isEmpty) return (mood: null, question: null);
  final i = title.indexOf(_sep);
  final first = i < 0 ? title : title.substring(0, i);
  if (moodOf(first) == null) return (mood: null, question: title);
  return (mood: first, question: i < 0 ? null : title.substring(i + _sep.length));
}

String bookTitle(String book, int stars) =>
    stars == 0 ? book.trim() : '${book.trim()} ${'★' * stars}${'☆' * (5 - stars)}'.trim();

({String book, int stars}) splitBookTitle(String? title) {
  final m = RegExp(r'^(.*?) ?(★+)☆*$').firstMatch(title ?? '');
  return m == null ? (book: title ?? '', stars: 0) : (book: m[1]!, stars: m[2]!.length);
}

/// 글의 첫마디. 정답이 아니라 시작을 돕는 말. AI 도우미는 나중 단계(PLAN 1-1장).
const englishStarters = [
  'Today I …',
  'I felt happy because …',
  'My favorite thing was …',
  'I want to …',
];
const readingStarters = ['가장 재미있던 장면은 …', '주인공에게 하고 싶은 말은 …', '나라면 …'];
const mindStarters = ['오늘 고마웠던 건 …', '사실 내 마음은 …', '다음에는 …'];

/// 칭찬의 첫마디. '착하다' 대신 무엇을 봤는지 쓰게 돕는다.
List<String> praiseStarters(HeartPower? power) => switch (power) {
  null => const ['말 안 했는데 먼저 …', '어제보다 더 …', '끝까지 …'],
  HeartPower.self => const ['말 안 했는데 스스로 …', '혼자 힘으로 …', '잊지 않고 …'],
  HeartPower.first => const ['놀기 전에 먼저 …', '하기 싫었을 텐데도 …', '미루지 않고 …'],
  HeartPower.others => const ['상대 마음을 생각해서 …', '이야기를 끝까지 듣고 …', '먼저 알아채고 …'],
  HeartPower.challenge => const ['어려웠는데도 끝까지 …', '틀려도 다시 …', '처음인데도 용기 내서 …'],
  HeartPower.health => const ['몸을 챙기려고 …', '골고루 …', '제시간에 …'],
  HeartPower.siblings => const ['서로 양보하면서 …', '다툰 뒤에 먼저 …', '같이 놀면서 …'],
};

String starterText(String s) => s.replaceAll('…', '');

/// 첫마디만 있고 아직 이어 쓰지 않은 글인지(그대로 보내면 말이 끊긴 카드가 된다).
bool isBareStarter(String text) => [
  null,
  ...HeartPower.values,
].any((p) => praiseStarters(p).any((s) => starterText(s).trim() == text.trim()));
