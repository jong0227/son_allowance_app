import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/schedule_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../timetable/app/providers.dart' as tt;
import '../timetable/core/design/components/navigation.dart';
import '../timetable/core/design/palette.dart' as tt;
import '../timetable/features/timetable_screen.dart' as tt;
import '../timetable/features/today_screen.dart' as tt;
import 'heart/heart_widgets.dart';
import 'life_shell.dart';
import 'settings_screen.dart';

/// Time 모드: 가족 시간표 앱의 '오늘'과 '시간표' 화면 그대로. 보기만 하고, 고치는 일은 그 앱에서 한다.
class TimeScreen extends ConsumerStatefulWidget {
  const TimeScreen({super.key, required this.child, required this.active});
  final Child child;

  /// 지금 보이는 모드인지. 안 보이면 뒤로가기를 처리하지 않는다.
  final bool active;

  @override
  ConsumerState<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends ConsumerState<TimeScreen> {
  int _tab = 0;

  /// 옆으로 밀어서도 탭을 넘긴다(가족 시간표 앱과 같다).
  final _pages = PageController();

  void _go(int i) {
    setState(() => _tab = i);
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  static const _items = [
    DockItem(Icons.wb_sunny_outlined, '오늘'),
    DockItem(Icons.calendar_view_week_rounded, '시간표'),
  ];

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(scheduleOnProvider);
    // 하나라도 못 받았으면 '일정 없음'으로 보이지 않게 기다리거나 까닭을 알린다.
    final parts = on
        ? [ref.watch(tt.childrenProvider), ref.watch(tt.versionsProvider)]
        : const <AsyncValue<Object>>[];
    final ready = parts.every((p) => p.hasValue);
    final bar = LifeTopBar(
      child: widget.child,
      onSettings: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => SettingsPage(child: widget.child))),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !widget.active) return;
        if (_tab != 0) return _go(0);
        ref.read(appModeProvider.notifier).state = AppMode.heart;
      },
      child: ScaffoldMessenger(
        child: tt.TimeLook(
          child: Builder(
            builder: (look) => Scaffold(
              backgroundColor: tt.AppPaletteX(look).palette.canvas,
              // 맨 위 줄은 다른 모드와 똑같아야 해서 Lifecraft의 모양으로 그린다.
              appBar: PreferredSize(
                preferredSize: bar.preferredSize,
                child: Theme(data: Theme.of(context), child: bar),
              ),
              extendBody: true,
              body: !on
                  ? Theme(data: heartTheme, child: const _Connect())
                  : !ready
                  ? _Waiting(failed: parts.any((p) => p.hasError))
                  : PageView(
                      controller: _pages,
                      onPageChanged: (i) => setState(() => _tab = i),
                      children: const [
                        _Keep(child: tt.TodayScreen()),
                        _Keep(child: tt.TimetableScreen()),
                      ],
                    ),
              bottomNavigationBar: on && ready
                  ? FloatingDock(items: _items, index: _tab, onChanged: _go)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// 옆으로 넘긴 탭도 고른 요일과 아이를 잃지 않게 살려 둔다.
class _Keep extends StatefulWidget {
  const _Keep({required this.child});
  final Widget child;

  @override
  State<_Keep> createState() => _KeepState();
}

class _KeepState extends State<_Keep> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _Waiting extends ConsumerWidget {
  const _Waiting({required this.failed});
  final bool failed;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: !failed
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '시간표를 불러오지 못했어요.\n인터넷을 확인해 주세요.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: AppText.title, height: 1.5),
              ),
              const SizedBox(height: AppGap.md),
              FilledButton(
                onPressed: () => ref.invalidate(scheduleDocsProvider),
                child: const Text('다시 불러오기'),
              ),
            ],
          ),
  );
}

/// 설정의 '가족 시간표': 잇거나 끊는다.
class TimeLinkPage extends ConsumerWidget {
  const TimeLinkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeartSubPage(
    title: '가족 시간표',
    child: !ref.watch(scheduleOnProvider)
        ? const _Connect()
        : HeartBody(
            children: [
              LifeCard(
                color: LifeColors.warm,
                child: Text(
                  '이어져 있어요. 맨 위 단추에서 Time을 고르면 시간표가 나와요. 고치는 일은 가족 시간표 앱에서 해요.',
                  style: lifeText(AppText.title, height: 1.5),
                ),
              ),
              if (!ref.watch(scheduleSampleProvider) && !ref.watch(settingsProvider).isChild)
                PillButton(
                  '이 폰에서 연결 끊기',
                  dark: false,
                  onPressed: () async {
                    if (await heartConfirm(
                      context,
                      '연결을 끊을까요?',
                      '이 폰에서만 안 보여요. 시간표는 지워지지 않아요.',
                      '끊기',
                    )) {
                      await ref.read(scheduleCodeProvider.notifier).disconnect();
                    }
                  },
                ),
            ],
          ),
  );
}

/// 처음 한 번, 가족 시간표 앱의 가족 코드를 넣는다.
class _Connect extends ConsumerStatefulWidget {
  const _Connect();

  @override
  ConsumerState<_Connect> createState() => _ConnectState();
}

class _ConnectState extends ConsumerState<_Connect> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      final ok = await ref.read(scheduleCodeProvider.notifier).connect(_code.text);
      if (!ok) error = '그런 가족 코드가 없어요. 글자를 다시 확인해 주세요.';
    } catch (_) {
      error = '연결하지 못했어요. 인터넷을 확인하고 다시 눌러 주세요.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => HeartBody(
    gap: AppGap.md,
    children: [
      LifeCard(
        color: LifeColors.warm,
        child: Text(
          '가족 시간표 앱의 ‘가족’ 탭에 있는 여섯 글자 코드를 넣어 주세요. 한 번만 넣으면 돼요.',
          style: lifeText(AppText.title, height: 1.5),
        ),
      ),
      TextField(
        controller: _code,
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
          LengthLimitingTextInputFormatter(6),
        ],
        decoration: InputDecoration(
          labelText: '가족 시간표의 가족 코드',
          errorText: _error,
          errorMaxLines: 2,
        ),
        onChanged: (_) => setState(() {}),
      ),
      PillButton(_busy ? '찾는 중…' : '연결하기', onPressed: _busy || _code.text.length != 6 ? null : _go),
      Text(
        'Lifecraft의 가족 코드와는 다른 코드예요. 여기서는 일정을 보기만 하고 고치지 않아요.',
        style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
      ),
    ],
  );
}
