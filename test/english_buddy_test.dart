import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:son_allowance_app/services/english_buddy.dart';

http.Response _json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

Map<String, dynamic> _answer(String say, {String stop = 'end_turn'}) => {
  'stop_reason': stop,
  'content': [
    {'type': 'thinking', 'thinking': '', 'signature': 'abc'},
    {
      'type': 'text',
      'text': jsonEncode({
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
    final first = await b.send('밥 먹었어');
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
