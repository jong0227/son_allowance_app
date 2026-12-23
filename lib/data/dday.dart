import 'dart:convert';

/// 기다리는 날 하나(생일·크리스마스·여행). HeartNotes kind 'dday'의 글로 저장한다.
/// 생일은 몇 년에 태어났는지 남기지 않는다. 가족이 함께 쓰는 문서에 올라가기 때문이다.
class DDay {
  const DDay({
    required this.key,
    required this.title,
    required this.month,
    required this.day,
    this.year,
    this.hidden = false,
  });

  /// 줄을 가리키는 이름. 저장 id에 들어가므로 바꾸지 말 것.
  final String key;
  final String title;
  final int month;
  final int day;

  /// 한 번뿐인 날의 해. null이면 해마다 돌아온다.
  final int? year;

  /// 지운 날. 처음부터 들어 있는 날도 지울 수 있게 표시만 남긴다.
  final bool hidden;

  /// 처음부터 들어 있는 날
  static const builtIn = [
    DDay(key: 'xmas', title: '크리스마스', month: 12, day: 25),
    DDay(key: 'kids', title: '어린이날', month: 5, day: 5),
    DDay(key: 'newyear', title: '새해 첫날', month: 1, day: 1),
    DDay(key: 'parents', title: '어버이날', month: 5, day: 8),
    DDay(key: 'halloween', title: '핼러윈', month: 10, day: 31),
  ];

  static const maxTitle = 12;

  /// 그 달의 마지막 날. 해마다 돌아오는 날은 2월 29일도 고를 수 있다.
  static int lastDay(int month) => DateTime(2028, month + 1, 0).day;

  static DateTime _on(int year, int month, int day) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day > last ? last : day); // 평년의 2월 29일은 28일
  }

  /// 오늘이거나 앞으로 올 가장 가까운 날. 한 번뿐인 날이 지났으면 지난 그날.
  DateTime next(DateTime today) {
    if (year case final y?) return _on(y, month, day);
    final now = DateTime(today.year, today.month, today.day);
    final d = _on(now.year, month, day);
    return d.isBefore(now) ? _on(now.year + 1, month, day) : d;
  }

  /// 남은 날 수. 오늘이면 0, 지났으면 음수.
  int left(DateTime today) {
    final d = next(today);
    return DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }

  String get icon => title.contains('생일') || key == 'xmas' ? 'wish_gift' : 'power_2_first';

  DDay hide() => DDay(key: key, title: title, month: month, day: day, year: year, hidden: true);

  String encode() => jsonEncode({
    'title': title,
    'm': month,
    'd': day,
    if (year != null) 'y': year,
    if (hidden) 'off': true,
  });

  /// 읽을 수 없으면 null
  static DDay? decode(String key, String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final (m, d) = (j['m'] as int, j['d'] as int);
      if (m < 1 || m > 12 || d < 1 || d > lastDay(m)) return null;
      return DDay(
        key: key,
        title: j['title'] as String,
        month: m,
        day: d,
        year: j['y'] as int?,
        hidden: j['off'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  /// 저장된 날에 처음부터 있는 날을 더해, 가까운 날부터. 지난 날과 지운 날은 뺀다.
  static List<DDay> upcoming(Iterable<DDay> saved, DateTime today) {
    final all = {for (final d in builtIn) d.key: d, for (final d in saved) d.key: d};
    return [
      for (final d in all.values)
        if (!d.hidden && d.left(today) >= 0) d,
    ]..sort((a, b) {
      final n = a.left(today).compareTo(b.left(today));
      return n != 0 ? n : a.title.compareTo(b.title);
    });
  }
}

String ddayLabel(int left) => left == 0 ? '오늘!' : 'D-$left';
