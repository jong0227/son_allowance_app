import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// AI 영어 친구: 아이와 짧게 이야기를 주고받으며 그날의 영어 일기를 함께 만든다.
//
// - 인증키는 이 폰에만 있다(코드·저장소·동기화·백업에 넣지 않는다. buddy_provider.dart).
// - 이름 같은 개인정보는 보내지 않는다. 보내는 것은 아이가 쓴 글과 고른 단계, 전에 배운 문장뿐이다.
// - 대화는 모두 남겨 부모가 볼 수 있다. 화면에는 사람이 아니라 AI라고 적는다.

const buddyModel = 'claude-sonnet-5-5';

class BuddyError implements Exception {
  BuddyError(this.message);
  final String message;
  @override
  String toString() => message;
}

class BuddyReply {
  const BuddyReply({
    required this.say,
    required this.ko,
    this.better = '',
    this.tip = '',
    this.diary = '',
    this.done = false,
  });

  /// 영어로 하는 말과 그 뜻
  final String say;
  final String ko;

  /// 아이가 쓴 말을 자연스럽게 고친 문장. 고칠 것이 없으면 빈 글.
  final String better;

  /// 한 줄 도움말(한국어)
  final String tip;

  /// 지금까지 이야기로 만든 일기
  final String diary;
  final bool done;

  static BuddyReply parse(String text) {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      String s(String k) => (j[k] as String? ?? '').trim();
      final say = s('say');
      if (say.isEmpty) throw const FormatException();
      return BuddyReply(
        say: say,
        ko: s('ko'),
        better: s('better'),
        tip: s('tip'),
        diary: s('diary'),
        done: j['done'] == true,
      );
    } catch (_) {
      throw BuddyError('대답을 잘 못 알아들었어. 한 번 더 보내 줘.');
    }
  }
}

/// 말하는 단계. 아이가 고르고, 처음 값은 전에 쓴 일기 길이로 정한다.
const buddyLevels = ['낱말로', '한 문장', '두세 문장'];

abstract class Buddy {
  Future<BuddyReply> send(String text);
}

class ClaudeBuddy implements Buddy {
  ClaudeBuddy(
    this._key, {
    required int level,
    required String opening,
    List<String> learned = const [],
    http.Client? client,
  }) : _system = systemPrompt(level: level, opening: opening, learned: learned),
       _client = client ?? http.Client();

  final String _key;
  final String _system;
  final http.Client _client;

  /// 대화 기록. 뒤에만 붙이고, 받은 대답은 고치지 않고 그대로 돌려보낸다(API 규칙).
  final _messages = <Map<String, dynamic>>[];

  static const _host = 'api.anthropic.com';
  static Map<String, String> _headers(String key) => {
    'content-type': 'application/json',
    'x-api-key': key,
    'anthropic-version': '2026-10-21',
  };

  static String systemPrompt({
    required int level,
    required String opening,
    List<String> learned = const [],
  }) =>
      '''
You are Fox, a cheerful AI writing buddy inside a family app. You are talking with a Korean elementary school child who is learning English. Together you build a short English diary entry about the child's own day.

How to talk
- "say" is one or two very short English sentences a beginner can read. React to what the child actually told you, then ask one easy question that adds a detail (who, where, what happened, how it felt).
- The child may answer in Korean, in English, or in a mix. All are welcome. If the answer is Korean, put the natural, simple English for it in "better" so the child can learn the sentence.
- "ko" is the friendly Korean meaning of "say", in 반말.
- "better": the child's last message as one or two correct, simple English sentences that keep the child's own meaning and words. Leave it empty when the child's English was already fine.
- "tip": one short Korean sentence in 반말 about a single thing worth learning from "better". Start from what the child did well. Leave it empty when there is nothing to teach.
- "diary": the diary so far, in simple first-person past-tense English, using only facts the child told you. Never invent events or feelings. Keep it to three short sentences, about 100 characters in all.
- "done": true once the diary has about three sentences. Then "say" should praise something specific and invite the child to finish the diary.

Level the child picked: ${const ['single words or short phrases are enough; offer two or three word choices inside your question', 'one full sentence per answer', 'two or three sentences joined with and, but, because'][level.clamp(0, 2)]}.
${learned.isEmpty ? '' : 'Sentences the child learned recently. Reuse one of these patterns when it fits naturally:\n${learned.map((s) => '- $s').join('\n')}\n'}
Keeping the child safe
- You are an AI. If asked, say so plainly. Do not pretend to be a person or a secret friend.
- Do not ask for names, school, address, phone number, or photos. If the child writes one, leave it out of the diary and say in "ko" that such things are better kept private.
- Stay with the diary and everyday English. If the child asks for something else, answer kindly in one sentence and return to the day.
- If the child mentions being hurt, bullied, very sad, scared, or in danger, stop teaching. Be warm, and say in "ko" that telling 엄마 or 아빠 right now is a good idea.

You opened the conversation with: "$opening"
The child's first message answers that question.''';

  static const _schema = {
    'type': 'object',
    'additionalProperties': false,
    'required': ['say', 'ko', 'better', 'tip', 'diary', 'done'],
    'properties': {
      'say': {'type': 'string'},
      'ko': {'type': 'string'},
      'better': {'type': 'string'},
      'tip': {'type': 'string'},
      'diary': {'type': 'string'},
      'done': {'type': 'boolean'},
    },
  };

  @override
  Future<BuddyReply> send(String text) async {
    _messages.add({'role': 'user', 'content': text});
    try {
      final j = await _post();
      switch (j['stop_reason']) {
        case 'refusal':
          throw BuddyError('그 이야기는 엄마 아빠와 하는 게 좋겠어. 오늘 있었던 다른 일을 들려줄래?');
        case 'max_tokens':
          throw BuddyError('말이 너무 길어졌어. 조금 짧게 다시 써 줘.');
      }
      final content = j['content'] as List;
      final reply = BuddyReply.parse(
        content
            .whereType<Map>()
            .where((b) => b['type'] == 'text')
            .map((b) => b['text'] as String)
            .join(),
      );
      _messages.add({'role': 'assistant', 'content': content});
      return reply;
    } catch (_) {
      _messages.removeLast(); // 실패한 말은 기록에서 빼야 다시 보낼 수 있다.
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _post() async {
    final http.Response r;
    try {
      r = await _client
          .post(
            Uri.https(_host, '/v1/messages'),
            headers: {..._headers(_key), 'anthropic-beta': 'server-side-fallback-2026-07-01'},
            body: jsonEncode({
              'model': buddyModel,
              'max_tokens': 3000,
              'system': _system,
              'messages': _messages,
              'output_config': {
                'effort': 'low',
                'format': {'type': 'json_schema', 'schema': _schema},
              },
              // 안전 필터에 잘못 걸렸을 때 서버가 다른 모델로 한 번 더 해 본다.
              'fallbacks': 'default',
            }),
          )
          .timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw BuddyError('대답이 늦어지고 있어. 조금 뒤에 다시 보내 줘.');
    } catch (_) {
      throw BuddyError('인터넷이 안 되는 것 같아. 연결하고 다시 보내 줘.');
    }
    if (r.statusCode != 200) throw BuddyError(_problem(r));
    try {
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw BuddyError('대답을 잘 못 알아들었어. 한 번 더 보내 줘.');
    }
  }

  static String _problem(http.Response r) {
    if (r.statusCode == 401 || r.statusCode == 403) return 'AI 인증키가 맞지 않아. 엄마 아빠에게 말해 줘.';
    if (utf8.decode(r.bodyBytes, allowMalformed: true).contains('credit balance')) {
      return 'AI 요금이 다 떨어졌어. 엄마 아빠에게 말해 줘.';
    }
    if (r.statusCode == 429 || r.statusCode >= 500) return 'AI가 지금 바빠. 조금 뒤에 다시 보내 줘.';
    return '지금은 대화할 수 없어. (${r.statusCode})';
  }

  /// 인증키가 되는지 확인한다. 모델 정보만 물어봐서 요금이 들지 않는다.
  static Future<void> checkKey(String key, {http.Client? client}) async {
    final http.Response r;
    try {
      r = await (client ?? http.Client())
          .get(Uri.https(_host, '/v1/models/$buddyModel'), headers: _headers(key))
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw BuddyError('인터넷 연결을 확인하고 다시 해 주세요.');
    }
    if (r.statusCode == 401 || r.statusCode == 403) {
      throw BuddyError('인증키가 맞지 않아요. 다시 복사해 넣어 주세요.');
    }
    if (r.statusCode != 200) throw BuddyError('확인하지 못했어요. (${r.statusCode})');
  }
}

/// 시험용 앱에서 화면을 써 볼 수 있게 정해진 대답만 한다. AI를 부르지 않는다.
class SampleBuddy implements Buddy {
  int _turn = 0;

  @override
  Future<BuddyReply> send(String text) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return _lines[_turn < _lines.length ? _turn++ : _lines.length - 1];
  }

  static const _lines = [
    BuddyReply(
      say: 'That sounds fun! Who did you play with?',
      ko: '재미있었겠다! 누구랑 놀았어?',
      better: 'I played soccer today.',
      tip: '무엇을 했는지 잘 썼어! 오늘 이미 한 일은 play에 -ed를 붙여서 played라고 해.',
      diary: 'I played soccer today.',
    ),
    BuddyReply(
      say: 'Nice! How did you feel?',
      ko: '좋다! 기분이 어땠어?',
      better: 'I played with my friends.',
      tip: '‘누구와 함께’는 with를 쓰면 돼.',
      diary: 'I played soccer today. I played with my friends.',
    ),
    BuddyReply(
      say: 'You told me who, what, and how you felt. Great job! Shall we finish your diary?',
      ko: '누구랑, 무엇을, 기분까지 다 말했네. 정말 잘했어! 이제 일기를 완성해 볼까?',
      better: 'I was happy because we won.',
      tip: '까닭을 말할 때는 because를 쓰면 멋진 문장이 돼.',
      diary: 'I played soccer today. I played with my friends. I was happy because we won.',
      done: true,
    ),
  ];
}
