import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/news_provider.dart';
import '../providers/settings_provider.dart';
import '../services/family_news.dart';
import '../services/news_watch.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';

/// 하루의 분 → '밤 9시 30분'
String clockText(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  final part = switch (h) {
    < 6 => '새벽',
    < 12 => '아침',
    < 18 => '낮',
    < 21 => '저녁',
    _ => '밤',
  };
  final hour = h % 12 == 0 ? 12 : h % 12;
  return '$part $hour시${m == 0 ? '' : ' $m분'}';
}

/// 설정 > 알림과 화면의 '가족 소식 알림'
class NewsSettingsSection extends ConsumerStatefulWidget {
  const NewsSettingsSection({super.key});

  @override
  ConsumerState<NewsSettingsSection> createState() => _NewsSettingsSectionState();
}

class _NewsSettingsSectionState extends ConsumerState<NewsSettingsSection>
    with WidgetsBindingObserver {
  static const _time = TextStyle(fontSize: AppText.title, fontWeight: FontWeight.w700);
  bool? _batteryFree;
  DateTime? _checked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _look();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _look(); // 배터리 창에서 돌아왔다
  }

  Future<void> _look() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final free = await NewsWatch.batteryFree();
    await prefs.reload(); // 확인한 시각은 뒤에서 적는다
    final at = prefs.getInt(NewsWatch.checkedAt);
    if (!mounted) return;
    setState(() {
      _batteryFree = free;
      _checked = at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
    });
  }

  Future<void> _pick({required bool from}) async {
    final s = ref.read(newsSettingsProvider);
    final now = from ? s.quietFrom : s.quietTo;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      helpText: from ? '알림을 끌 시각' : '알림을 다시 켤 시각',
      cancelText: '취소',
      confirmText: '확인',
    );
    if (t == null || !mounted) return;
    final m = t.hour * 60 + t.minute;
    final latest = ref.read(newsSettingsProvider);
    await ref
        .read(newsSettingsProvider.notifier)
        .set(from ? latest.copyWith(quietFrom: m) : latest.copyWith(quietTo: m));
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(newsSettingsProvider);
    final set = ref.read(newsSettingsProvider.notifier).set;
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final linked = ref.watch(settingsProvider.select((s) => s.familyCode != null));
    final checked = _checked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('가족 소식 알림'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('앱을 닫아 두어도 알리기'),
                subtitle: Text(
                  !linked
                      ? '가족 연결을 먼저 해야 알림이 와요.'
                      : [
                          '15~17분마다 확인해요. 폰이 쉬는 중이면 더 늦을 수 있어요.',
                          if (s.on && checked != null)
                            '마지막 확인: ${checked.month}월 ${checked.day}일 ${clockText(checked.hour * 60 + checked.minute)}',
                        ].join('\n'),
                ),
                value: s.on,
                onChanged: (v) => set(s.copyWith(on: v)),
              ),
              if (s.on) ...[
                for (final k in NewsKind.values)
                  if (k.title(isChild) case final title?)
                    CheckboxListTile(
                      dense: true,
                      title: Text(title),
                      value: !s.off.contains(k),
                      onChanged: (v) => set(
                        s.copyWith(off: v! ? ({...s.off}..remove(k)) : {...s.off, k}),
                      ),
                    ),
                if (_batteryFree == false) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.battery_alert_outlined),
                    title: const Text('배터리 아끼기에서 빼기'),
                    subtitle: const Text('빼 두지 않으면 알림이 몇 시간씩 늦을 수 있어요. 눌러서 ‘허용’을 골라 주세요.'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      try {
                        await NewsWatch.askBattery();
                      } catch (_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('폰 설정의 애플리케이션 › Lifecraft › 배터리에서 ‘제한 없음’을 골라 주세요.')),
                        );
                      }
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
        const SectionHeader('조용한 시간'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('밤에는 알리지 않기'),
                subtitle: Text(
                  !s.quiet
                      ? '언제든 알려요.'
                      : s.quietFrom == s.quietTo
                      ? '두 시각이 같아서 언제든 알려요.'
                      : '그동안 온 소식은 끝난 뒤에 모아서 알려요.',
                ),
                value: s.quiet,
                onChanged: (v) => set(s.copyWith(quiet: v)),
              ),
              if (s.quiet) ...[
                ListTile(
                  title: const Text('끄는 시각'),
                  trailing: Text(clockText(s.quietFrom), style: _time),
                  onTap: () => _pick(from: true),
                ),
                ListTile(
                  title: Text(s.quietFrom > s.quietTo ? '다음 날 다시 켜는 시각' : '다시 켜는 시각'),
                  trailing: Text(clockText(s.quietTo), style: _time),
                  onTap: () => _pick(from: false),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
