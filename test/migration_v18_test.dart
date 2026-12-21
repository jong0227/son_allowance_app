import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 지금 쓰는 앱(v17)의 DB 파일을 이 버전으로 열어도 돈 기록이 그대로이고 하트를 쓸 수 있는지.
void main() {
  test('v17 → v18: 기존 데이터 유지 + 하트 표 생성', () async {
    final dir = await Directory.systemTemp.createTemp('v18_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    // v18로 만든 뒤 하트 부분을 걷어 내 v17 모양으로 되돌린다.
    var db = AppDatabase.forTesting(NativeDatabase(file));
    await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
    await db.upsertTransaction(TransactionEntriesCompanion.insert(
      id: 'tx',
      childId: 'k',
      date: DateTime(2026, 12, 1),
      flow: 'income',
      category: '정기용돈',
      amount: 5000,
    ));
    for (final t in [
      'heart_tasks', 'heart_days', 'heart_checks', 'heart_ledger', 'wishes',
      'wish_orders', 'heart_notes', 'heart_activities', 'heart_seasons', //
    ]) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('ALTER TABLE children DROP COLUMN heart_enabled');
    await db.customStatement('PRAGMA user_version = 17');
    await db.close();

    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final child = (await db.allChildrenRaw()).single;
    expect(child.name, '첫째');
    expect(child.heartEnabled, isFalse);
    expect((await db.allTransactionsRaw()).single.amount, 5000);

    final hs = HeartService(db);
    await hs.praise('k', message: '잘했어', hearts: 2, by: '엄마');
    expect(await hs.balance('k'), 2);
  });
}
