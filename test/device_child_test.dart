import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:son_allowance_app/providers/settings_provider.dart';

/// "이 폰은 어느 아이 것"(deviceChildId) 설정.
void main() {
  test('자녀 기기에 아이를 정하면 다시 켜도 남는다', () async {
    SharedPreferences.setMockInitialValues({'deviceOwner': AppSettings.childRole});
    final prefs = await SharedPreferences.getInstance();
    final n = SettingsNotifier(prefs);
    expect(n.state.isChild, true);
    expect(n.state.deviceChildId, null);

    await n.setDeviceChildId('kid-1');
    expect(SettingsNotifier(prefs).state.deviceChildId, 'kid-1');
  });

  test('부모 역할로 바꾸면 아이 지정이 풀린다', () async {
    SharedPreferences.setMockInitialValues(
        {'deviceOwner': AppSettings.childRole, 'deviceChildId': 'kid-1', 'familyCode': 'ABC123'});
    final prefs = await SharedPreferences.getInstance();
    final n = SettingsNotifier(prefs);

    await n.setDeviceOwner('엄마');
    expect(n.state.isChild, false);
    expect(n.state.deviceChildId, null);
    expect(n.state.familyCode, 'ABC123', reason: '다른 설정은 그대로');
    expect(SettingsNotifier(prefs).state.deviceChildId, null);
  });

  test('가족 연결을 끊어도 아이 지정은 남는다', () async {
    SharedPreferences.setMockInitialValues(
        {'deviceOwner': AppSettings.childRole, 'deviceChildId': 'kid-1'});
    final prefs = await SharedPreferences.getInstance();
    final s = SettingsNotifier(prefs).state.withoutFamilyCode();
    expect(s.deviceChildId, 'kid-1');
  });
}
