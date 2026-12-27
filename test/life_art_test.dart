import 'dart:io';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/friends.dart';
import 'package:son_allowance_app/widgets/life_art.dart';
import 'package:son_allowance_app/widgets/money_mascot.dart';

/// 앱에 묶인 아이콘과 캐릭터 SVG를 Flutter로 읽어 본다.
void main() {
  final files = [
    ...Directory(
      'assets/heart/pixel',
    ).listSync().map((f) => f.path).where((p) => p.endsWith('.svg')),
    for (final f in FoxFace.values) Fox.path(f),
    for (final friend in HeartFriend.values)
      for (final f in FoxFace.values) Fox.friendPath(friend, f),
    ...Directory('assets/heart/duel').listSync().map((f) => f.path),
    for (final pose in MascotPose.values) MoneyMascot.path(pose),
  ];

  test('아이콘 + 여우 5개 + 친구 30개 + 탐험가 10개', () => expect(files.length, greaterThan(70)));

  test('저장소에는 우리가 그린 SVG만 둔다. 다른 그림은 스킨으로 넣는다', () {
    final others = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.path)
        .where((p) => !p.endsWith('.svg') && !p.endsWith('.md'));
    // 수학·과학 지도는 글과 선 그림뿐이어야 한다. 사진이나 글꼴을 몰래 품고 있으면 안 된다.
    final maps = others.where((p) => p.endsWith('.html')).toList();
    for (final p in maps) {
      final html = File(p).readAsStringSync();
      expect(html, isNot(contains('data:image')), reason: p);
      expect(html, isNot(contains('data:font')), reason: p);
      expect(html, contains('<!--LIFE-->'), reason: p);
    }
    // 로고 글자만 뽑은 글꼴(OFL)과 그 사용 허락 글
    final logo = others.where((p) => RegExp(r'fonts.(LifeLogo-Black\.ttf|OFL-NunitoSans\.txt)$').hasMatch(p));
    // 스킨 그림을 맡길 때 복사하는 글
    final guide = others.where((p) => p.endsWith('skin_guide.txt'));
    expect(
      others.where((p) => !maps.contains(p) && !logo.contains(p) && !guide.contains(p)),
      isEmpty,
    );
  });

  for (final path in files) {
    test('읽힘: $path', () async {
      final info = await vg.loadPicture(SvgStringLoader(await File(path).readAsString()), null);
      expect(info.size.width, greaterThan(0));
      info.picture.dispose();
    });
  }
}
