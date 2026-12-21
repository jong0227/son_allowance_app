import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';

/// 하트 모드는 부모가 켠 아이에게만. 기본은 꺼짐이라 지금 쓰는 폰은 화면이 그대로다.
void main() {
  test('하트 모드는 기본 꺼짐, 켜고 끌 수 있다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertChild(ChildrenCompanion.insert(id: 'k1', name: '첫째'));
    Future<bool> on() async => (await db.allChildrenRaw()).single.heartEnabled;
    expect(await on(), isFalse);
    await db.updateChildPartial('k1', const ChildrenCompanion(heartEnabled: Value(true)));
    expect(await on(), isTrue);
    await db.updateChildPartial('k1', const ChildrenCompanion(heartEnabled: Value(false)));
    expect(await on(), isFalse);
  });
}
