import 'dart:convert';
import 'dart:ui' as ui;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/data/etf_themes.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/etf_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/screens/etf_detail_screen.dart';
import 'package:son_allowance_app/screens/etf_flow_screen.dart';
import 'package:son_allowance_app/screens/invest_screen.dart';
import 'package:son_allowance_app/services/etf_market.dart';
import 'package:son_allowance_app/services/invest_calc.dart';
import 'package:son_allowance_app/theme/app_theme.dart';

/// 하루에 [step]%씩 움직인 1년 치
PriceLine line(double price, double step) {
  final now = DateTime.now();
  final closes = [for (var i = 0; i < 245; i++) price * (1 - step / 100 * (244 - i) / 10)];
  return PriceLine(price, now, [
    for (var i = 0; i < 245; i++) now.subtract(Duration(days: ((244 - i) * 1.49).round())),
  ], closes);
}

class FakeMarket extends EtfMarket {
  const FakeMarket({this.fresh = true});
  final bool fresh;

  @override
  Future<EtfPrices> prices(SharedPreferences prefs) async => (
    lines: {
      for (final (i, t) in etfThemes.indexed) t.symbol: line(10000 + i * 7000, (i - 9) * 0.3),
    },
    fresh: fresh,
    at: DateTime.now(),
  );

  @override
  Future<Map<String, PriceLine>> companies(EtfTheme theme) async => {
    for (final c in theme.companies) c.symbol: line(50000, 1),
  };

  @override
  Future<List<EtfNews>> news(EtfTheme theme) async => [
    (title: '반도체 수출 늘어', source: '시험신문', at: DateTime.now(), link: 'https://example.com'),
  ];
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ko_KR');
    await initializeDateFormatting('ko');
  });
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<Child> kid({double limit = 10}) async {
    await db.upsertChild(
      ChildrenCompanion.insert(id: 'k', name: '첫째', investLimitPercent: Value(limit)),
    );
    await db.upsertTransaction(
      TransactionEntriesCompanion.insert(
        id: 'in',
        childId: 'k',
        date: DateTime.now(),
        flow: 'income',
        category: AppDatabase.kRegularAllowance,
        amount: 100000,
      ),
    );
    return (await db.allChildrenRaw()).single;
  }

  final chip = etfThemes.firstWhere((t) => t.id == 'chip');
  Future<String?> buy(Child c, int won, double price, {String? reason}) => db.buySharesInvest(
    child: c,
    indexKey: chip.key,
    label: chip.etf,
    symbol: chip.symbol,
    shares: piecesFor(won, price),
    indexValue: price,
    reason: reason,
    by: '아들',
  );

  group('목록', () {
    test('id와 종목 번호가 겹치지 않고, 나라와 산업이 모두 있다', () {
      expect(etfThemes.map((t) => t.id).toSet().length, etfThemes.length);
      expect(etfThemes.map((t) => t.code).toSet().length, etfThemes.length);
      expect(etfThemes.length, lessThanOrEqualTo(20), reason: '한 번에 물어볼 수 있는 수');
      for (final k in EtfKind.values) {
        expect(etfThemes.where((t) => t.kind == k).length, greaterThan(5));
      }
    });

    test('기록에 남는 id는 바꾸지 않는다', () {
      expect(etfThemes.map((t) => t.id), [
        'kr', 'kosdaq', 'us', 'ustech', 'jp', 'cn', 'in', 'vn', 'eu', //
        'chip', 'battery', 'car', 'robot', 'power', 'ship', 'bio', 'beauty', 'media', 'gold',
      ]);
    });
  });

  group('돈 계산', () {
    test('넣은 돈을 넘지 않는 만큼만 산다 (수수료 포함)', () {
      for (final price in [3415.0, 88700.0, 162260.0]) {
        for (final won in [500, 1000, 5000, 9999]) {
          final n = piecesFor(won, price);
          final amount = tradeAmount(chip.key, n, 0, price);
          expect(amount + etfFeeOf(amount), lessThanOrEqualTo(won));
          expect(won - amount, lessThan(price / kPieces + 3), reason: '$price $won');
        }
      }
      expect(piecesFor(50, 88700), 0);
    });

    test('조각은 주로 읽는다', () {
      expect(piecesLabel(45), '0.045주');
      expect(piecesLabel(1500), '1.5주');
      expect(piecesLabel(2000), '2주');
      expect(piecesLabel(10000), '10주');
    });

    test('진짜 가격이 10% 오르면 내 것도 10% 오른다', () async {
      final c = await kid();
      expect(await buy(c, 5000, 88700), isNull);
      final h = (await db.holdingsOf('k')).single;
      expect(h.costBasis, closeTo(5000, 90));
      expect(h.valueAt(88700 * 1.1) / h.valueAt(88700), closeTo(1.1, 0.001));
      expect((await db.computeSummary('k'))['balance'], 100000 - h.costBasis);
    });

    test('나눠 사고 나눠 팔아도 다 팔면 남는 돈이 없다', () async {
      final c = await kid();
      await buy(c, 3000, 88700);
      await buy(c, 3000, 80000);
      var h = (await db.holdingsOf('k')).single;
      final got1 = await db.sellSharesInvest(
        child: c,
        holding: h,
        shares: h.shares ~/ 2,
        indexValue: 95000,
        editedBy: '아들',
      ); //
      h = (await db.holdingsOf('k')).single;
      final got2 = await db.sellSharesInvest(
        child: c,
        holding: h,
        shares: h.shares,
        indexValue: 70000,
        editedBy: '아들',
      ); //
      h = (await db.holdingsOf('k')).single;
      expect((h.shares, h.costBasis), (0, 0));
      final s = await db.computeSummary('k');
      final spent = (await db.allInvestTradesRaw())
          .where((t) => t.kind == kTradeBuy)
          .fold<int>(0, (a, t) => a + tradeAmount(t.indexKey, t.shares, 0, t.indexValue) + t.fee);
      expect(s['balance'], 100000 - spent + got1! + got2!);
    });

    test('업데이트하지 않은 폰이 옛 방식으로 읽어도 금액이 크게 다르지 않다', () async {
      final c = await kid();
      await buy(c, 5000, 88700);
      final t = (await db.allInvestTradesRaw()).single;
      expect(t.shares * t.pricePerShare, closeTo(5000, 100));
    });

    test('한도를 넘으면 사지 못하고, 까닭도 남지 않는다', () async {
      final c = await kid();
      expect(await buy(c, 20000, 88700, reason: '요즘 올라서'), contains('한도'));
      expect(await db.select(db.heartNotes).get(), isEmpty);
    });

    test('산 까닭은 거래와 이어서 남는다', () async {
      final c = await kid();
      await buy(c, 5000, 88700, reason: '뉴스를 보고');
      final t = (await db.allInvestTradesRaw()).single;
      final n = (await db.select(db.heartNotes).get()).single;
      expect((n.id, n.kind, n.message), ('iv_${t.id}', 'invest', '뉴스를 보고'));
    });
  });

  group('받아 온 값 읽기', () {
    test('빈 날은 건너뛰고, 어제보다와 한 달 동안을 센다', () {
      int at(int d) => DateTime(2026, 12, d, 9).millisecondsSinceEpoch ~/ 1000;
      final got = parseSpark(
        jsonEncode({
          'spark': {
            'result': [
              {
                'symbol': '091160.KS',
                'response': [
                  {
                    'meta': {'regularMarketPrice': 110, 'regularMarketTime': at(23)},
                    'timestamp': [at(1), at(21), at(22), at(23)],
                    'indicators': {
                      'quote': [
                        {
                          'close': [50, null, 100, 109],
                        },
                      ],
                    },
                  },
                ],
              },
              {'symbol': 'BAD', 'response': <Object>[]},
            ],
          },
        }),
      );
      expect(got.keys, ['091160.KS']);
      final l = got.values.single;
      expect(l.closes, [50, 100, 110]);
      expect(l.changePercent, closeTo(10, 0.001));
      expect(l.percent(const Duration(days: 30)), closeTo(120, 0.001));
      expect(l.percent(const Duration(days: 1)), closeTo(10, 0.001));
    });

    test('뉴스: 신문 이름을 떼고, 같은 소식과 아이가 볼 수 없는 제목은 뺀다', () {
      String item(String t) =>
          '<item><title>$t - 시험신문</title><link>https://news.example/1</link>'
          '<pubDate>Wed, 23 Dec 2026 12:47:11 GMT</pubDate><source url="x">시험신문</source></item>';
      final got = parseNews(
        [
          item('오늘 날씨와 증시'),
          item('반도체 &amp; 자동차 수출이 크게 늘었다'),
          item('반도체 &amp; 자동차 수출이 크게 늘었다, 또'),
          item('지금 사야 할 추천주 다섯'),
          item('공장 화재로 두 명 사망'),
        ].join(),
      );
      expect(got.map((n) => n.title), ['반도체 & 자동차 수출이 크게 늘었다', '오늘 날씨와 증시']);
      expect(got.first.source, '시험신문');
      expect(got.first.at.toUtc(), DateTime.utc(2026, 12, 23, 12, 47));
      expect(wordIn(got.first.title)?.word, '수출');
      expect(
        parseNews(item('[특징주] 로봇 회사 주문 늘어') + item('빵집 이야기'), about: '로봇').map((n) => n.title),
        ['로봇 회사 주문 늘어'],
      );
    });

    test('한국 시장이 열린 시간', () {
      DateTime kst(int d, int h, int m) =>
          DateTime.utc(2026, 12, d, h, m).subtract(const Duration(hours: 9));
      expect(krxOpen(kst(23, 9, 0)), isTrue);
      expect(krxOpen(kst(23, 15, 29)), isTrue);
      expect(krxOpen(kst(23, 15, 30)), isFalse);
      expect(krxOpen(kst(23, 8, 59)), isFalse);
      expect(krxOpen(kst(26, 11, 0)), isFalse, reason: '토요일');
      expect(krxOpen(kst(25, 11, 0), lastTrade: kst(24, 15, 30)), isFalse, reason: '성탄절');
    });
  });

  Future<Child> open(
    WidgetTester tester, {
    bool fresh = true,
    Size size = const Size(360, 740),
  }) async {
    tester.view.physicalSize = ui.Size(size.width, size.height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = await kid(limit: 20);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          etfMarketProvider.overrideWithValue(FakeMarket(fresh: fresh)),
        ],
        child: MaterialApp(
          theme: buildLightTheme(),
          home: MoneySurface(
            child: Scaffold(
              body: ListView(children: [InvestSection(child: c)]),
            ),
          ),
        ),
      ),
    );
    return c;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('까닭을 골라 사고, 가진 것에 나오고, 살 때 생각을 보며 판다', (tester) async {
    await open(tester);
    await settle(tester);
    await tester.tap(find.text('산업'));
    await settle(tester);
    await tester.ensureVisible(find.text('KODEX 반도체'));
    await tester.tap(find.text('KODEX 반도체'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, '사기'));
    await settle(tester);
    await tester.tap(find.text('3,000원'));
    await settle(tester);
    expect(find.text('왜 사고 싶은지 골라 주세요'), findsOneWidget);
    await tester.tap(find.text('뉴스를 보고'));
    await settle(tester);
    await tester.ensureVisible(find.widgetWithText(FilledButton, '사기').last);
    await tester.tap(find.widgetWithText(FilledButton, '사기').last);
    await settle(tester);
    expect((await db.holdingsOf('k')).single.costBasis, closeTo(3000, 90));
    expect(find.text('팔기'), findsOneWidget);
    await tester.tap(find.text('팔기'));
    await settle(tester);
    expect(find.textContaining('뉴스를 보고'), findsWidgets);
    await tester.tap(find.text('전부'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, '팔기').last);
    await settle(tester);
    expect((await db.holdingsOf('k')).single.shares, 0);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('전에 받아 둔 값일 때는 사고팔 수 없다', (tester) async {
    await open(tester, fresh: false);
    await settle(tester);
    expect(find.textContaining('전에 받아 둔 값'), findsOneWidget);
    await tester.ensureVisible(find.text('KODEX 200'));
    await tester.tap(find.text('KODEX 200'));
    await settle(tester);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, '사기')).onPressed, isNull);
    await close(tester);
  });

  for (final w in [344.0, 411.0, 673.0]) {
    testWidgets('화면 폭 $w, 글씨 1.3배에서도 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await open(tester, size: Size(w, 800));
      await settle(tester);
      expect(tester.takeException(), isNull);
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      for (final page in <Widget>[
        EtfFlowScreen(child: c),
        for (final t in [etfThemes.first, chip]) EtfDetailScreen(child: c, theme: t),
      ]) {
        nav.push(MaterialPageRoute<void>(builder: (_) => page));
        await settle(tester);
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$page');
        nav.pop();
        await settle(tester);
      }
      await close(tester);
    });
  }
}
