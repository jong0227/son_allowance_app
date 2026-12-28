import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show DartPluginRegistrant;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../data/app_database.dart';
import '../providers/settings_provider.dart' show AppSettings;
import 'family_news.dart';
import 'heart_sync.dart';
import 'notification_service.dart';

// 앱을 닫아 두어도 15~17분마다(매번 무작위) 가족 소식을 확인해 알린다. 서버는 없다.
// - 안드로이드 WorkManager가 뒤에서 이 파일의 [newsDispatcher]를 부른다. 절전 중이면 더 늦어진다.
// - 뒤에서는 폰의 DB를 열지 않는다(앱과 같이 쓰면 잠긴다). Firestore 문서를 읽기만 한다.
// - 앱에서 이미 본 것은 앱을 내려놓을 때 [NewsWatch.closing]이 적어 두어 다시 알리지 않는다.

/// 뒤에서 부르는 시작점. 이름을 바꾸거나 지우지 말 것.
@pragma('vm:entry-point')
void newsDispatcher() {
  Workmanager().executeTask((task, _) async {
    DartPluginRegistrant.ensureInitialized();
    try {
      await NewsWatch.check(task);
    } catch (e) {
      debugPrint('소식 확인 실패: $e');
    }
    return true; // 실패해도 다음 회차에 다시 본다
  });
}

class NewsWatch {
  NewsWatch._();

  static const _a = 'lifecraft_news_a', _b = 'lifecraft_news_b', _guard = 'lifecraft_news_guard';
  static const _seen = 'newsSeen', _kids = 'newsKids', _openAt = 'newsOpenAt';
  static const checkedAt = 'newsCheckedAt';

  /// 다음 확인을 하나만 예약한다. 하고 있는 일을 스스로 취소하지 않게 두 이름을 번갈아 쓴다.
  static Future<void> _next(NewsSettings s, {String? from}) async {
    final wm = Workmanager();
    if (from != _a) await wm.cancelByUniqueName(_a);
    if (from != _b) await wm.cancelByUniqueName(_b);
    final name = from == _a ? _b : _a;
    await wm.registerOneOffTask(
      name,
      name,
      initialDelay: s.nextCheck(DateTime.now(), Random()),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }

  /// 앱을 켰을 때와 설정이 바뀌었을 때 부른다. [kids]는 이 폰에 알릴 아이들(id → 이름).
  static Future<void> start(SharedPreferences prefs, NewsSettings s, Map<String, String> kids) async {
    await prefs.setString(_kids, jsonEncode(kids));
    final wm = Workmanager();
    await wm.initialize(newsDispatcher);
    if (!s.on || kids.isEmpty || prefs.getString('familyCode') == null) {
      for (final n in [_a, _b, _guard]) {
        await wm.cancelByUniqueName(n);
      }
      return;
    }
    await _next(s);
    // 예약이 어쩌다 끊겨도 반나절 안에 다시 이어지게 한다.
    await wm.registerPeriodicTask(
      _guard,
      _guard,
      frequency: const Duration(hours: 12),
      initialDelay: const Duration(hours: 12),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  /// 앱을 보는 동안에는 알리지 않는다.
  static Future<void> opened(SharedPreferences prefs) =>
      prefs.setInt(_openAt, DateTime.now().millisecondsSinceEpoch);

  /// 앱을 내려놓을 때: 지금 이 폰에 있는 소식은 본 것으로 적는다.
  static Future<void> closing(SharedPreferences prefs, AppDatabase db) async {
    try {
      final docs = await HeartSync.buildBuckets(db);
      await prefs.reload(); // 뒤에서 확인하며 적은 것을 잃지 않게
      final (isChild, me) = _role(prefs);
      final items = newsIn(
        [for (final d in docs.values) d['data'] as Map<String, dynamic>],
        isChild: isChild,
        me: me,
        now: DateTime.now(),
      );
      await _remember(prefs, items);
    } finally {
      await prefs.remove(_openAt);
    }
  }

  static (bool, String) _role(SharedPreferences prefs) {
    final me = prefs.getString('deviceOwner') ?? '';
    return (me == AppSettings.childRole, me);
  }

  static Future<void> _remember(SharedPreferences prefs, Iterable<NewsItem> items) async {
    final keys = {...?prefs.getStringList(_seen), for (final n in items) n.key}.toList();
    // 사흘 치 소식이 이만큼 쌓일 일은 없다.
    await prefs.setStringList(_seen, keys.length > 2000 ? keys.sublist(keys.length - 2000) : keys);
  }

  /// 한 번 확인한다. 뒤에서 [newsDispatcher]가 부른다.
  static Future<void> check(String task) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final s = NewsSettings.load(prefs);
    final code = prefs.getString('familyCode');
    if (!s.on || code == null) return;
    await _next(s, from: task);
    final now = DateTime.now();
    if (s.isQuiet(now)) return; // 아침에 모아서 알린다
    final open = prefs.getInt(_openAt);
    if (open != null && now.millisecondsSinceEpoch - open < 2 * 60 * 60 * 1000) return;

    final kids = (jsonDecode(prefs.getString(_kids) ?? '{}') as Map).cast<String, String>();
    if (kids.isEmpty) return;
    final data = await _read(code, kids.keys, now);
    final (isChild, me) = _role(prefs);
    final items = newsIn(data, isChild: isChild, me: me, now: now);
    final first = prefs.getStringList(_seen) == null;
    final seen = {...?prefs.getStringList(_seen)};
    if (!first) {
      final fresh = items.where((n) => !seen.contains(n.key) && !s.off.contains(n.kind));
      final names = kids.keys.toList();
      final lines = newsLines(fresh, isChild: isChild);
      for (final MapEntry(key: child, value: text) in lines.entries) {
        await NotificationService.instance.showNews(
          // 앞서 온 알림을 지우지 않게 분마다 다른 번호를 쓴다.
          id: 100000 + (now.millisecondsSinceEpoch ~/ 60000 % 1000000) * 10 + names.indexOf(child),
          title: isChild ? '새 소식이 왔어!' : '${kids[child]} 소식',
          body: text.join('\n'),
        );
      }
    }
    await _remember(prefs, items);
    await prefs.setInt(checkedAt, now.millisecondsSinceEpoch);
  }

  /// 아이마다 이번 달과 지난달 문서만 읽는다(형제 폰에는 형제 문서가 내려오지 않는다).
  static Future<List<Map<String, dynamic>>> _read(
      String code, Iterable<String> kids, DateTime now) async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    if (FirebaseAuth.instance.currentUser == null) await FirebaseAuth.instance.signInAnonymously();
    final heart =
        FirebaseFirestore.instance.collection('families').doc(code).collection('heart');
    final months = [for (final m in [now.month, now.month - 1]) DateTime(now.year, m)];
    final snaps = await Future.wait([
      for (final kid in kids)
        for (final m in months)
          heart
              .doc(HeartSync.docId(kid, '${m.year}${m.month.toString().padLeft(2, '0')}'))
              .get(const GetOptions(source: Source.server))
              .timeout(const Duration(seconds: 40)),
    ]);
    return [
      for (final snap in snaps)
        if (snap.data()?['data'] case final Map d) Map<String, dynamic>.from(d),
    ];
  }

  // ----- 배터리 -----
  static const _battery = MethodChannel('lifecraft/battery');

  /// 배터리 아끼기에서 빠져 있는지. 알 수 없으면 null.
  static Future<bool?> batteryFree() async {
    try {
      return await _battery.invokeMethod<bool>('free');
    } catch (_) {
      return null;
    }
  }

  static Future<void> askBattery() => _battery.invokeMethod<void>('ask');
}
