import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/widgets/life_art.dart';

/// 픽셀 아이콘·여우 SVG를 앱의 SVG 엔진이 모두 읽을 수 있는지(지원 안 되는 요소가 섞이면 실패).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = [
    ...Directory('assets/heart/pixel').listSync().map((f) => f.path).where((p) => p.endsWith('.svg')),
    for (final f in FoxFace.values) Fox.path(f),
  ];

  test('아이콘 24개 + 여우 5개가 있다', () {
    expect(files.length, 29);
    expect(File(PixelIcon.path('heart_full')).existsSync(), isTrue);
  });

  for (final path in files) {
    test('읽힘: $path', () async {
      final text = await File(path).readAsString();
      final info = await vg.loadPicture(SvgStringLoader(text), null);
      expect(info.size.width, greaterThan(0));
      info.picture.dispose();
    });
  }

  test('pubspec에 두 폴더가 등록돼 있다', () async {
    final manifest = await rootBundle.loadString('AssetManifest.json').catchError((_) => '');
    // 테스트 번들에 매니페스트가 없을 수 있어 pubspec을 직접 본다.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('assets/heart/pixel/'));
    expect(pubspec, contains('assets/heart/fox/'));
    expect(manifest, isA<String>());
  });
}
