import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/etf_themes.dart';

/// 하루에 한 점씩, 1년 치 값.
class PriceLine {
  const PriceLine(this.price, this.time, this.days, this.closes);

  final double price;

  /// 마지막으로 거래된 때
  final DateTime time;
  final List<DateTime> days;
  final List<double> closes;

  double get before => closes.length < 2 ? price : closes[closes.length - 2];
  double get change => price - before;
  double get changePercent => before <= 0 ? 0 : change / before * 100;

  /// 오늘부터 [span]만큼 거슬러 올라간 뒤의 값들
  List<double> last(Duration span) => [for (final p in points(span)) p.$2];

  List<(DateTime, double)> points(Duration span) {
    final from = time.subtract(span);
    var i = days.indexWhere((d) => !d.isBefore(from));
    // 그날 시장이 쉬었으면 바로 앞 값에서 시작한다.
    if (i > 0 && days[i].isAfter(from)) i--;
    if (i < 0) i = max(0, days.length - 2);
    return [for (; i < days.length; i++) (days[i], closes[i])];
  }

  double percent(Duration span) {
    final l = last(span);
    return l.length < 2 || l.first <= 0 ? 0 : (l.last / l.first - 1) * 100;
  }
}

/// 받아 온 값 모두. [fresh]가 아니면 전에 받아 둔 값이라 사고팔 수 없다.
typedef EtfPrices = ({Map<String, PriceLine> lines, bool fresh, DateTime at});

typedef EtfNews = ({String title, String source, DateTime at, String link});

/// 한국 거래소가 열려 있는가. 공휴일은 [lastTrade]가 오늘이 아닌 것으로 알아챈다.
bool krxOpen(DateTime now, {DateTime? lastTrade}) {
  final k = now.toUtc().add(const Duration(hours: 9));
  final m = k.hour * 60 + k.minute;
  if (k.weekday > 5 || m < 9 * 60 || m >= 15 * 60 + 30) return false;
  if (lastTrade == null || m < 9 * 60 + 30) return true;
  final t = lastTrade.toUtc().add(const Duration(hours: 9));
  return t.year == k.year && t.month == k.month && t.day == k.day;
}

/// 진짜 ETF 시세(야후)와 뉴스 제목(구글 뉴스). 둘 다 인증키가 없다.
class EtfMarket {
  const EtfMarket();

  static const _cacheKey = 'etf_prices';
  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36',
  };

  Future<String> _get(Uri uri) async {
    final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw http.ClientException('${res.statusCode}', uri);
    return utf8.decode(res.bodyBytes);
  }

  Uri _spark(Iterable<String> symbols, String range) => Uri.https(
    'query1.finance.yahoo.com',
    '/v7/finance/spark',
    {'symbols': symbols.join(','), 'range': range, 'interval': '1d'},
  );

  /// 모든 ETF를 한 번에 받는다. 못 받으면 전에 받아 둔 값을 보여 준다.
  Future<EtfPrices> prices(SharedPreferences prefs) async {
    try {
      final body = await _get(_spark(etfThemes.map((t) => t.symbol), '1y'));
      final lines = parseSpark(body);
      if (lines.isEmpty) throw const FormatException('empty');
      await prefs.setString(_cacheKey, body);
      return (lines: lines, fresh: true, at: DateTime.now());
    } catch (_) {
      final saved = prefs.getString(_cacheKey);
      if (saved == null) rethrow;
      return (lines: parseSpark(saved), fresh: false, at: DateTime.now());
    }
  }

  Future<Map<String, PriceLine>> companies(EtfTheme theme) async => theme.companies.isEmpty
      ? const {}
      : parseSpark(await _get(_spark(theme.companies.map((c) => c.symbol), '1mo')));

  Future<List<EtfNews>> news(EtfTheme theme) async => parseNews(
    await _get(
      Uri.https('news.google.com', '/rss/search', {
        'q': '${theme.news} when:7d',
        'hl': 'ko',
        'gl': 'KR',
        'ceid': 'KR:ko',
      }),
    ),
    about: theme.about,
  );
}

Map<String, PriceLine> parseSpark(String body) {
  final out = <String, PriceLine>{};
  final results = ((jsonDecode(body) as Map)['spark'] as Map?)?['result'] as List? ?? const [];
  for (final r in results) {
    try {
      final q = (r['response'] as List).first as Map;
      final meta = q['meta'] as Map;
      final stamps = q['timestamp'] as List;
      final closes = ((q['indicators'] as Map)['quote'] as List).first['close'] as List;
      final days = <DateTime>[], values = <double>[];
      for (var i = 0; i < min(stamps.length, closes.length); i++) {
        final c = closes[i];
        if (c is! num || c <= 0) continue;
        days.add(DateTime.fromMillisecondsSinceEpoch((stamps[i] as num).toInt() * 1000));
        values.add(c.toDouble());
      }
      if (values.isEmpty) continue;
      final price = (meta['regularMarketPrice'] as num?)?.toDouble() ?? values.last;
      final at = (meta['regularMarketTime'] as num?)?.toInt();
      values.last = price;
      out[r['symbol'] as String] = PriceLine(
        price,
        at == null ? days.last : DateTime.fromMillisecondsSinceEpoch(at * 1000),
        days,
        values,
      );
    } catch (_) {
      // 하나가 이상해도 나머지는 보여 준다.
    }
  }
  return out;
}

/// 아이가 볼 제목이라 끔찍한 사건과 "이거 사세요" 하는 글은 뺀다.
final _notForKids = RegExp(
  '사망|숨[진져]|자살|극단적|살해|살인|시신|성폭|성추행|성범죄|음란|마약|도박|폭행|참사|흉기|'
  '추천주|종목 ?추천|리딩방|몰빵|레버리지|인버스|곱버스|대박|빚투|영끌|목표주?가|지금 ?사[야라]|매수 ?기회',
);

List<EtfNews> parseNews(String xml, {String about = '', int count = 4}) {
  final fits = RegExp(about);
  String? tag(String item, String name) =>
      RegExp('<$name[^>]*>(.*?)</$name>', dotAll: true).firstMatch(item)?.group(1)?.trim();
  String plain(String s) => s
      .replaceAll(RegExp(r'^<!\[CDATA\[|\]\]>$'), '')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
  final out = <EtfNews>[];
  final seen = <String>{};
  for (final m in RegExp('<item>(.*?)</item>', dotAll: true).allMatches(xml)) {
    final item = m.group(1)!;
    final source = plain(tag(item, 'source') ?? '');
    var title = plain(tag(item, 'title') ?? '');
    if (source.isNotEmpty && title.endsWith(' - $source')) {
      title = title.substring(0, title.length - source.length - 3).trim();
    }
    // '[특징주]' 같은 머리말은 아이에게 뜻이 없다.
    title = title.replaceFirst(RegExp(r'^(\[[^\]]*\]\s*)+'), '').trim();
    final link = plain(tag(item, 'link') ?? '');
    if (title.isEmpty || !link.startsWith('https://') || _notForKids.hasMatch(title)) continue;
    if (!fits.hasMatch(title)) continue;
    // 여러 신문이 같은 소식을 싣는다. 앞 열두 글자가 같으면 한 번만.
    final head = title.replaceAll(RegExp(r'[^0-9A-Za-z가-힣]'), '');
    if (!seen.add(head.substring(0, min(12, head.length)))) continue;
    out.add((
      title: title,
      source: source,
      at: _rssDate(tag(item, 'pubDate')) ?? DateTime.now(),
      link: link,
    ));
  }
  // 새 소식부터 보되, 서로 다른 까닭이 담긴 제목을 앞에 세운다.
  out.sort((a, b) => b.at.compareTo(a.at));
  final words = <String>{};
  final first = <EtfNews>[], rest = <EtfNews>[];
  for (final n in out) {
    final w = wordIn(n.title);
    (w != null && !w.move && words.add(w.word) ? first : rest).add(n);
  }
  return [...first, ...rest].take(count).toList();
}

/// 제목에서 풀어 줄 낱말. [move]는 오르내렸다는 말뿐이라 까닭이 아닌 것.
({String word, String easy, bool move})? wordIn(String title) {
  for (final (match, word, easy) in newsWords) {
    if (RegExp(match).hasMatch(title)) {
      return (word: word, easy: easy, move: const {'신고가', '하락', '상승'}.contains(word));
    }
  }
  return null;
}

/// 'Wed, 23 Dec 2026 12:47:11 GMT'
DateTime? _rssDate(String? s) {
  final m = RegExp(r'(\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2})').firstMatch(s ?? '');
  if (m == null) return null;
  const months = 'JanFebMarAprMayJunJulAugSepOctNovDec';
  final month = months.indexOf(m.group(2)!) ~/ 3 + 1;
  if (month < 1) return null;
  return DateTime.utc(
    int.parse(m.group(3)!),
    month,
    int.parse(m.group(1)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
  ).toLocal();
}
