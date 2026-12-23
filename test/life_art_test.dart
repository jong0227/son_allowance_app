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
    for (final pose in MascotPose.values) MoneyMascot.path(pose),
  ];

  test('아이콘 + 여우 5개 + 친구 30개 + 탐험가 10개', () => expect(files.length, greaterThan(70)));

  test('저장소에는 우리가 그린 SVG만 둔다. 다른 그림은 스킨으로 넣는다', () {
    final others = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.path)
        .where((p) => !p.endsWith('.svg') && !p.endsWith('.md'));
    expect(others, isEmpty);
  });

  for (final path in files) {
    test('읽힘: $path', () async {
      final info = await vg.loadPicture(SvgStringLoader(await File(path).readAsString()), null);
      expect(info.size.width, greaterThan(0));
      info.picture.dispose();
    });
  }
}
