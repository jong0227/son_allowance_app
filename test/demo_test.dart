import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/data/app_database.dart';
import 'package:son_allowance_app/demo.dart';
import 'package:son_allowance_app/services/heart_service.dart';

/// 시험용 앱의 예시 기록을 진짜 파일 DB에 넣고, 처음으로 되돌려 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('시험용 앱: 다시 켜도 남아 있고, 되돌리면 예시 기록만 남는다', () async {
    final dir = Directory.systemTemp.createTempSync('demo_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    Future<int> hearts({int add = 0}) async {
      final db = AppDatabase();
      final s = HeartService(db);
      if (add > 0) await s.praise(demoChildId, message: '시험', hearts: add, by: '아빠');
      final n = await s.balance(demoChildId);
      await db.close();
      return n;
    }

    await prepareDemo(prefs, wipe: false);
    expect(await hearts(), 22);
    expect(await hearts(add: 3), 25);
    await prefs.setString('deviceOwner', '아빠');

    await prepareDemo(prefs, wipe: false); // 앱을 다시 켬
    expect(await hearts(), 25);
    expect(prefs.getString('deviceOwner'), '아빠');

    await prepareDemo(prefs, wipe: true); // 처음으로
    expect(await hearts(), 22);
    expect(prefs.getString('deviceOwner'), '아들');
  });
}
