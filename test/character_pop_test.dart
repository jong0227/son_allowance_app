import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/widgets/character_pop.dart';

void main() {
  final turns = <int>[];
  var behind = 0;

  Future<void> open(WidgetTester tester, {bool calm = false}) async {
    turns.clear();
    behind = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) =>
            MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: calm), child: child!),
        home: Builder(
          builder: (c) => Column(
            children: [
              TextButton(
                onPressed: () => popCharacter(
                  c,
                  lines: const ['하나', '둘'],
                  figure: (turn, size) {
                    turns.add(turn);
                    return SizedBox.square(key: const Key('figure'), dimension: size);
                  },
                ),
                child: const Text('부르기'),
              ),
              TextButton(onPressed: () => behind++, child: const Text('뒤 단추')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('부르기'));
    await tester.pump();
  }

  for (final calm in [false, true]) {
    testWidgets('크게 나와서, 누르면 다음 말을 하고, 저절로 들어간다 (움직임 끔: $calm)', (tester) async {
      await open(tester, calm: calm);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('하나'), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('figure'))).width, greaterThan(150));
      await tester.tap(find.byKey(const Key('figure')));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('둘'), findsOneWidget);
      expect(turns.last, 1);
      // 나와 있는 동안에도 뒤 화면을 쓸 수 있다.
      await tester.tap(find.text('뒤 단추'));
      expect(behind, 1);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('figure')), findsNothing);
    });
  }

  testWidgets('연달아 불러도 하나만 나오고, 화면이 사라진 뒤에도 다시 부를 수 있다', (tester) async {
    await open(tester);
    await tester.tap(find.text('부르기'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('figure')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.byKey(const Key('figure')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('figure')), findsNothing);
  });
}
