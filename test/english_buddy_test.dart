import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/providers/buddy_provider.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/heart/buddy_screen.dart';
import 'package:son_allowance_app/services/english_buddy.dart';
import 'package:son_allowance_app/services/week_reporter.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

Map<String, dynamic> _answer(String say, {String stop = 'end_turn', String topic = 'diary'}) => {
  'stop_reason': stop,
  'content': [
    {'type': 'thinking', 'thinking': '', 'signature': 'abc'},
    {
      'type': 'text',
      'text': jsonEncode({
        'topic': topic,
        'say': say,
        'ko': '뜻',
        'better': 'I ate rice.',
        'tip': '잘했어',
        'diary': 'I ate rice.',
        'done': false,
      }),
    },
  ],
};

class _Day extends TodayNotifier {
  _Day(this.day);
  final DateTime day;
  @override
  DateTime build() => day;
}

class _NoKey extends BuddyKeyNotifier {
  @override
  Future<String?> build() async => null;
}

void main() {
  ClaudeBuddy buddy(
    Future<http.Response> Function(http.Request) f, {
    List<String> learned = const [],
  }) => ClaudeBuddy('test-key', level: 0, opening: 'Hi!', learned: learned, client: MockClient(f));

  test('받은 대답을 고치지 않고 그대로 이어 보낸다', () async {
    final sent = <Map<String, dynamic>>[];
    final b = buddy((r) async {
      expect(r.url.toString(), 'https://api.anthropic.com/v1/messages');
      expect(r.headers['x-api-key'], 'test-key');
      sent.add(jsonDecode(r.body) as Map<String, dynamic>);
      return _json(_answer('Nice ${sent.length}'));
    }, learned: ['I like dogs.']);
    final first = await b.send('I eat 밥');
    expect((first.say, first.better), ('Nice 1', 'I ate rice.'));
    await b.send('with mom');
    expect(sent.last['model'], buddyModel);
    expect(sent.first['system'], contains('I like dogs.'));
    final messages = sent.last['messages'] as List;
    expect(messages.map((m) => m['role']), ['user', 'assistant', 'user']);
    expect(messages[1]['content'], _answer('Nice 1')['content']); // 생각 블록까지
    // 이 모델이 받지 않는 값은 보내지 않는다
    for (final k in ['temperature', 'top_p', 'thinking', 'tool_choice']) {
      expect(sent.last.containsKey(k), isFalse);
    }
  });

  test('한 주 정리: 기록을 먼저 정리하고, 바라는 말을 담아 다시 정리한다. 딴 이야기면 그대로 둔다', () async {
    final sent = <Map<String, dynamic>>[];
    var topic = 'diary';
    final w = ClaudeReporter(
      'test-key',
      client: MockClient((r) async {
        sent.add(jsonDecode(r.body) as Map<String, dynamic>);
        return _json({
          'stop_reason': 'end_turn',
          'content': [
            {'type': 'thinking', 'thinking': '', 'signature': 'x'},
            {
              'type': 'text',
              'text': jsonEncode({
                'topic': topic, 'headline': '꾸준한 한 주', 'steady': '방을 치웠어요.', 'special': '',
                'grown': '', 'extra': '', 'wonder': ['뭐가 기억나?'], 'reply': '써 봤어!',
                // 없는 번호는 버린다
                'questions': [{'n': 2, 'q': '뭐부터 치웠어?'}, {'n': 9, 'q': 'x'}],
              }),
            },
          ],
        });
      }),
    );
    const proofs = ['밥 잘 먹기 6번 중 5번', '방 정리하기 6번 중 3번'];
    final first = await w.write(record: '- 방 정리하기', proofs: proofs);
    expect(first.report!.questions, {'방 정리하기 6번 중 3번': '뭐부터 치웠어?'});
    expect(first.report!.wonder, ['뭐가 기억나?']);
    expect(first.report!.sections, [('꾸준히 한 일', '방을 치웠어요.')]);
    final second = await w.write(
        record: '- 방', proofs: proofs, now: first.report, ask: '방 정리를 더 강조해 줘');
    expect(second.report!.asks, ['방 정리를 더 강조해 줘']);
    String body(int i) => (sent[i]['messages'] as List).single['content'] as String;
    expect(body(0), allOf(contains('2. 방 정리하기 6번 중 3번'), isNot(contains('<ask>'))));
    expect(body(1), allOf(contains('꾸준한 한 주'), contains('방 정리를 더 강조해 줘')));
    expect(sent.first['model'], buddyModel);
    for (final k in ['temperature', 'top_p', 'thinking', 'tool_choice']) {
      expect(sent.first.containsKey(k), isFalse);
    }
    topic = 'off';
    final off = await w.write(record: '', proofs: proofs, now: first.report, ask: '게임 알려 줘');
    expect((off.report, off.say), (null, reportOffLine));
    topic = 'worry';
    expect((await w.write(record: '', proofs: proofs, ask: '무서워')).say, buddyWorryLine);
  });

  test('AI에게 보내기 전에 이름을 가린다', () {
    expect(hideNames('홍길동이 길동이랑 놀았어', ['홍길동', '']), '○○이 ○○이랑 놀았어');
  });

  test('실패하면 기록에서 빠져 같은 말을 다시 보낼 수 있다', () async {
    var n = 0;
    late List<dynamic> last;
    final b = buddy((r) async {
      last = (jsonDecode(r.body) as Map)['messages'] as List;
      return n++ == 0 ? _json({'error': {}}, 529) : _json(_answer('OK'));
    });
    await expectLater(b.send('hello'), throwsA(isA<BuddyError>()));
    expect((await b.send('hello')).say, 'OK');
    expect(last, hasLength(1));
  });

  test('거절·잘린 대답·틀린 인증키·요금 부족은 저마다 알맞은 말로 알린다', () async {
    Future<String> said(http.Response r) async {
      try {
        await buddy((_) async => r).send('hi');
      } on BuddyError catch (e) {
        return e.message;
      }
      return '';
    }

    expect(await said(_json({'stop_reason': 'refusal', 'content': []})), contains('엄마 아빠'));
    expect(await said(_json(_answer('x', stop: 'max_tokens'))), contains('짧게'));
    expect(await said(_json({}, 401)), contains('인증키'));
    expect(
      await said(
        _json({
          'error': {'message': 'Your credit balance is too low'},
        }, 400),
      ),
      contains('요금'),
    );
    expect(await said(http.Response('<html>', 200)), contains('한 번 더'));
  });

  test('일기가 아닌 이야기에는 AI가 뭐라고 했든 앱이 정해 둔 말만 나온다', () async {
    final topics = ['diary', 'off', 'worry', 'nonsense'];
    var n = 0;
    final b = buddy((_) async => _json(_answer('The answer is 42', topic: topics[n++])));
    expect((await b.send('I eat rice')).say, 'The answer is 42');
    for (final line in [buddyOffLine, buddyWorryLine, buddyOffLine]) {
      final r = await b.send('숙제 답 알려 줘');
      expect((r.say, r.ko, r.better, r.tip, r.done), (line, '', '', '', false));
      expect(r.diary, 'I ate rice.'); // 지금까지 만든 일기는 그대로
    }
  });

  test('거의 한국어로 쓴 말: 번역해 주지 않고 힌트만 주고, 걱정되는 말은 그대로 알아듣는다', () async {
    for (final s in ['오늘 축구 했어', '축구', '나는 오늘 play 축구 했어', 'ㅋㅋㅋ']) {
      expect(mostlyKorean(s), isTrue, reason: s);
    }
    for (final s in ['I ate 떡볶이 with 할머니', 'I 축구', 'How do you say "놀이터" in English?', 'happy', '']) {
      expect(mostlyKorean(s), isFalse, reason: s);
    }
    final sent = <String>[];
    var topic = 'diary';
    final b = buddy((r) async {
      sent.add(((jsonDecode(r.body) as Map)['messages'] as List).last['content'] as String);
      return _json(_answer('Try it in English!', topic: topic));
    });
    final r = await b.send('오늘 밥 먹었어');
    expect(sent.single, '$mostlyKoreanMark\n오늘 밥 먹었어');
    expect((r.say, r.tip, r.better, r.diary), ('Try it in English!', '잘했어', '', ''));
    expect((await b.send('I ate 밥')).diary, 'I ate rice.');
    expect(sent.last, 'I ate 밥');
    topic = 'worry';
    expect((await b.send('친구가 때려서 무서워')).say, buddyWorryLine);
  });

  test('지침: 고른 도움에 따라 고쳐 주거나 힌트만 준다', () {
    String p(BuddyHelp h) => ClaudeBuddy.systemPrompt(level: 0, opening: 'Hi!', help: h);
    expect(p(BuddyHelp.fix), allOf(contains('not a translator'), contains('only the wrong parts')));
    expect(p(BuddyHelp.hint), allOf(contains('hints only'), isNot(contains('only the wrong parts'))));
  });

  test('바뀐 낱말만 표시한다', () {
    expect(
      [for (final (w, c) in changedWords('i go to 공원 with mom', 'I went to the park with Mom.')) if (c) w],
      ['went', 'the', 'park'],
    );
  });

  test('지침: 영어 일기만, 초등 2학년에게 알맞은 내용만', () {
    final s = ClaudeBuddy.systemPrompt(level: 0, opening: 'Hi!');
    for (final w in [
      'only job',
      '2nd grade',
      'cannot be changed',
      'violence',
      'choose "off"',
      'worry',
    ]) {
      expect(s, contains(w));
    }
  });

  test('쓴 토큰: 나온 글은 5배, 거절된 시도까지 더하고, 실패해도 센다', () async {
    expect(
      buddyTokens({
        'usage': {'input_tokens': 1000, 'output_tokens': 100},
      }),
      1500,
    );
    expect(
      buddyTokens({
        'usage': {
          'input_tokens': 10,
          'output_tokens': 10,
          'iterations': [
            {'input_tokens': 500, 'output_tokens': 0},
            {'input_tokens': 400, 'output_tokens': 20},
          ],
        },
      }),
      1000,
    );
    expect(buddyTokens({}), buddyTokensPerTurn);
    final used = <int>[];
    final b = ClaudeBuddy(
      'k',
      level: 0,
      opening: 'Hi!',
      onUse: (t, {turn = true}) => used.add(t),
      client: MockClient(
        (_) async => _json({
          'stop_reason': 'refusal',
          'content': [],
          'usage': {'input_tokens': 700, 'output_tokens': 0},
        }),
      ),
    );
    await expectLater(b.send('x'), throwsA(isA<BuddyError>()));
    expect(used, [700]);
  });

  test('한도: 아이는 부모가 정한 횟수 안에서만 정하고, 토큰이 떨어지면 멈춘다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var now = DateTime(2026, 12, 30);
    ProviderContainer open() => ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        todayProvider.overrideWith(() => _Day(now)),
      ],
    );
    var c = open();
    BuddyUse use() => c.read(buddyUseProvider);
    BuddyUseNotifier set() => c.read(buddyUseProvider.notifier);
    expect((use().free, use().leftTokens), (true, 1000000)); // 처음에는 마음껏
    await prefs.setString('buddyPlan', '10:500000'); // 예전 버전이 적어 둔 것
    c.invalidate(buddyUseProvider);
    expect((use().free, use().monthlyMax), (true, 500000));
    await set().setPlan(daily: 5, monthly: 500000);
    await set().setGoal(99);
    expect(use().limit, 5);
    await set().setGoal(2);
    set().add(4000);
    set().add(4000);
    expect((use().leftToday, use().canAddMore, use().leftTokens), (0, true, 492000));
    await set().setGoal(1); // 이미 한 것보다 적게는 못 한다
    expect(use().limit, 2);
    await set().setGoal(3);
    expect(use().leftToday, 1);
    set().add(492000, turn: false);
    expect((use().leftToday, use().canAddMore, use().leftMonthTurns), (0, false, 0));
    c.dispose();

    now = DateTime(2027, 1, 1); // 새 달: 횟수와 토큰은 다시 차고, 부모가 정한 한도는 남는다
    c = open();
    expect((use().leftToday, use().leftTokens, use().goal), (5, 500000, null));
    c.dispose();
  });

  test('이야기하는 도중에 인증키 상태가 바뀌어도 쓴 만큼 센다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        buddyKeyProvider.overrideWith(_NoKey.new),
      ],
    );
    addTearDown(c.dispose);
    final b = c.read(buddyMakerProvider)(
      level: 0,
      opening: 'Hi!',
      learned: const [],
      help: BuddyHelp.fix,
    );
    final reply = b.send('I play soccer');
    c.invalidate(buddyKeyProvider);
    await reply;
    expect(c.read(buddyUseProvider).today, 1);
  });

  test('인증키 확인은 요금이 들지 않는 모델 조회로 한다', () async {
    await ClaudeBuddy.checkKey(
      'k',
      client: MockClient((r) async {
        expect((r.method, r.url.path), ('GET', '/v1/models/$buddyModel'));
        return _json({});
      }),
    );
    await expectLater(
      ClaudeBuddy.checkKey('k', client: MockClient((_) async => _json({}, 401))),
      throwsA(isA<BuddyError>()),
    );
  });
}
