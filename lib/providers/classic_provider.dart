import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_provider.dart';

/// 용돈 화면을 Lifecraft 전(v1.33.1) 디자인으로 볼지. 이 폰에만 기억하고 동기화하지 않는다.
/// 기록과 계산은 두 디자인이 똑같이 쓴다.
class ClassicMoney extends Notifier<bool> {
  static const _key = 'classicMoney';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(sharedPreferencesProvider).setBool(_key, on);
  }
}

final classicMoneyProvider = NotifierProvider<ClassicMoney, bool>(ClassicMoney.new);
