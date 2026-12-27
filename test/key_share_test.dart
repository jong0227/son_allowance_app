import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/providers/buddy_provider.dart';
import 'package:son_allowance_app/providers/database_provider.dart';
import 'package:son_allowance_app/providers/heart_provider.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';
import 'package:son_allowance_app/services/export_import_service.dart';
import 'package:son_allowance_app/services/key_box.dart';

const _key = 'sk-ant-test-0000';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('잠금 상자: 자물쇠 주인만 풀고, 고친 글은 풀리지 않는다', () async {
    final (secret, lock) = await KeyBox.create();
    final (other, otherLock) = await KeyBox.create();
    expect(await KeyBox.lockOf(secret), lock);
    final sealed = await KeyBox.seal(_key, lock);
    expect(sealed, isNot(contains(_key)));
    expect(KeyBox.sealedFor(sealed), lock);
    expect(await KeyBox.open(sealed, secret), _key);
    expect(await KeyBox.open(sealed, other), isNull);
    final data = jsonDecode(sealed) as Map;
    final box = base64Decode(data['box'] as String);
    box[20] ^= 1;
    expect(await KeyBox.open(jsonEncode({...data, 'box': base64Encode(box)}), secret), isNull);
    expect(await KeyBox.open('깨진 글', secret), isNull);
    expect(KeyBox.code(lock), matches(r'^\d{4} \d{4}$'));
    expect(KeyBox.code(lock), isNot(KeyBox.code(otherLock)));
  });

  test('부모 폰의 인증키가 아이 폰으로 가고, 오가는 기록에는 남지 않는다', () async {
    late Directory dir; // 지금 쓰는 폰의 폴더
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    final kidDir = Directory.systemTemp.createTempSync('kid');
    final dadDir = Directory.systemTemp.createTempSync('dad');
    addTearDown(() {
      kidDir.deleteSync(recursive: true);
      dadDir.deleteSync(recursive: true);
    });
    Future<(ProviderContainer, AppDatabase)> phone(String owner) async {
      SharedPreferences.setMockInitialValues({'deviceOwner': owner});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.upsertChild(ChildrenCompanion.insert(id: 'k', name: '첫째'));
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
          databaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(db.close);
      addTearDown(c.dispose);
      c.listen(heartNotesProvider('k'), (_, _) {});
      return (c, db);
    }

    const io = ExportImportService();
    final sent = <String>[];
    Future<void> sync(AppDatabase from, AppDatabase to) async {
      final all = await io.heartToJson(from);
      sent.add(jsonEncode(all));
      await io.applyHeartData(all, to);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }

    final (kid, kidDb) = await phone(AppSettings.childRole);
    final (dad, dadDb) = await phone('아빠');
    dir = dadDir;
    await dad.read(buddyKeyProvider.notifier).save(_key);
    await dad.read(buddyUseProvider.notifier).setPlan(daily: 15, monthly: 500000);
    dir = kidDir;
    await kid.read(buddyKeyProvider.future);
    expect(kid.read(buddyOnProvider), isFalse);
    await kid.read(keyShareProvider).ask('k', by: '아들');
    final lock = (await kidDb.select(kidDb.heartNotes).get()).single.message;
    await kid.read(keyShareProvider).ask('k', by: '아들');
    expect((await kidDb.select(kidDb.heartNotes).get()).single.message, lock, reason: '숫자가 그대로다');

    await sync(kidDb, dadDb);
    expect(dad.read(waitingKeyAskProvider('k')), lock);
    dir = dadDir;
    await dad.read(keyShareProvider).send('k', lock, by: '아빠');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(dad.read(waitingKeyAskProvider('k')), isNull);

    dir = kidDir;
    await sync(dadDb, kidDb);
    kid.listen(keyArrivalProvider('k'), (_, _) {}); // LifeShell이 하는 일
    for (var i = 0; i < 100 && (!kid.read(buddyOnProvider) || kid.read(keyAskProvider('k')) != null); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(kid.read(buddyOnProvider), isTrue);
    expect(await kid.read(buddyKeyProvider.future), _key);
    expect(kid.read(buddyUseProvider).dailyMax, 15);

    await sync(kidDb, dadDb);
    for (final n in await dadDb.select(dadDb.heartNotes).get()) {
      expect((n.message, n.deletedAt != null), ('', true));
    }

    // 부탁하지 않았는데 온 것은 넣지 않는다.
    final again = await KeyBox.seal(jsonEncode({'key': 'sk-ant-other'}), lock);
    expect(await kid.read(keyShareProvider).receive('k', again), isFalse);

    // 인증키가 바뀌어 다시 부탁하면, 한 번 허락한 폰이라 묻지 않고 간다.
    const newKey = 'sk-ant-test-1111';
    dir = dadDir;
    await dad.read(buddyKeyProvider.notifier).save(newKey);
    dir = kidDir;
    final later = DateTime.now().add(const Duration(seconds: 5));
    await kid.read(heartServiceProvider).askKey('k', lock, by: '아들', now: later);
    await sync(kidDb, dadDb);
    dir = dadDir;
    expect(dad.read(keyShareProvider).knows('k', lock), isTrue);
    expect(await dad.read(keyResendProvider('k').future), isTrue);
    await (dadDb.update(dadDb.heartNotes)..where((n) => n.kind.equals('keymail')))
        .write(HeartNotesCompanion(updatedAt: Value(later)));
    dir = kidDir;
    await sync(dadDb, kidDb);
    for (var i = 0; i < 100 && kid.read(buddyKeyProvider).valueOrNull != newKey; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await kid.read(buddyKeyProvider.future), newKey);
    expect(sent.join(), allOf(isNot(contains(_key)), isNot(contains(newKey))));
    // 부모 폰에서는 열지 않는다.
    expect(await dad.read(keyArrivalProvider('k').future), isFalse);
  });

  test('여는 열쇠와 인증키는 안드로이드 백업에서 뺀다', () {
    for (final f in ['backup_rules', 'data_extraction_rules']) {
      final xml = File('android/app/src/main/res/xml/$f.xml').readAsStringSync();
      for (final name in [KeyShare.fileName, BuddyKeyNotifier.fileName]) {
        expect('path="$name"'.allMatches(xml).length, f == 'backup_rules' ? 1 : 2);
      }
    }
  });
}
