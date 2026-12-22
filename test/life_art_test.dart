import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/friends.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/widgets/life_art.dart';
import 'package:son_allowance_app/widgets/money_mascot.dart';

/// 앱에 묶인 캐릭터 PNG와 아이콘·동물 SVG를 Flutter로 읽어 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final money = MascotPose.values.map(MoneyMascot.path);
  final companions = [
    for (final friend in HeartCompanion.values)
      for (final face in FoxFace.values) Fox.companionPath(friend, face),
  ];
  test('하트 친구 8명 × 표정 5개', () => expect(companions.toSet(), hasLength(40)));

  for (final path in [...money, ...companions]) {
    test('PNG 읽힘: $path', () async {
      final bytes = await rootBundle.load(path);
      final image = await decodeImageFromList(Uint8List.sublistView(bytes));
      expect(image.width, greaterThan(0));
      image.dispose();
    });
  }

  testWidgets('동물 친구를 모두 끄면 표정이 바뀌어도 같은 기본 친구가 나온다', (tester) async {
    final container = ProviderContainer(overrides: [friendsProvider.overrideWithValue(const [])]);
    addTearDown(container.dispose);
    HeartCompanion? first;
    for (final face in FoxFace.values) {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: Fox(face, size: 40),
      ));
      final image = tester.widget<Image>(find.byType(Image));
      final path = (image.image as AssetImage).assetName;
      first ??= HeartCompanion.values.singleWhere((f) => Fox.companionPath(f, face) == path);
      expect(path, Fox.companionPath(first, face));
    }
  });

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
