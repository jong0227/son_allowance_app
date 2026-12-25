import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/playgrounds.dart';

void main() {
  test('앱의 놀이 목록이 지도 파일에 든 놀이와 같다', () {
    for (final s in PlaySubject.values) {
      final html = File('assets/maps/${s.name}.html').readAsStringSync();
      final raw = RegExp(r'games=(\[\{"id".*?\}\])[,;]').firstMatch(html)!.group(1)!;
      expect(
        [for (final g in jsonDecode(raw) as List) (g['id'], g['title'], g['count'])],
        s.games,
        reason: s.name,
      );
      expect(html.contains('paced'), isTrue, reason: '하루에 하나씩 여는 약속');
    }
  });
}
