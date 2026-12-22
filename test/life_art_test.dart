import 'dart:io';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/friends.dart';
import 'package:son_allowance_app/widgets/life_art.dart';

/// 픽셀 아이콘·여우 SVG를 앱의 SVG 엔진이 모두 읽을 수 있는지(지원 안 되는 요소가 섞이면 실패).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = [
    ...Directory('assets/heart/pixel').listSync().map((f) => f.path).where((p) => p.endsWith('.svg')),
    for (final f in FoxFace.values) Fox.path(f),
    for (final friend in HeartFriend.values)
      for (final f in FoxFace.values) Fox.friendPath(friend, f),
  ];

  test('아이콘 + 여우 5개 + 친구 30개', () => expect(files.length, greaterThan(60)));

  for (final path in files) {
    test('읽힘: $path', () async {
      final info = await vg.loadPicture(SvgStringLoader(await File(path).readAsString()), null);
      expect(info.size.width, greaterThan(0));
      info.picture.dispose();
    });
  }
}
