import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/family_schedule.dart';
import '../../providers/heart_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import 'heart_widgets.dart';

/// 가족 일정: 가족 시간표 앱에서 짠 시간표를 보기만 한다.
class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key, this.childName});

  /// 처음 보여 줄 아이. 시간표 앱에 같은 이름이 없으면 첫 아이.
  final String? childName;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HeartSubPage(
    title: '가족 일정',
    child: ref.watch(scheduleOnProvider) ? _Schedule(childName) : const _Connect(),
  );
}

class _Schedule extends ConsumerStatefulWidget {
  const _Schedule(this.childName);
  final String? childName;

  @override
  ConsumerState<_Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends ConsumerState<_Schedule> {
  String? _childId;

  /// 고른 날. null이면 오늘
  DateTime? _picked;

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final data = ref.watch(scheduleProvider);
    final kids = data.valueOrNull;
    if (kids == null) {
      return Center(
        child: data.hasError
            ? Padding(
                padding: const EdgeInsets.all(AppGap.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isChild ? '일정을 불러오지 못했어.\n인터넷을 확인해 봐.' : '일정을 불러오지 못했어요.\n인터넷을 확인해 주세요.',
                      textAlign: TextAlign.center,
                      style: lifeText(AppText.title, height: 1.5),
                    ),
                    const SizedBox(height: AppGap.md),
                    PillButton('다시 불러오기', onPressed: () => ref.invalidate(scheduleProvider)),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      );
    }
    final kid =
        kids.where((k) => k.id == _childId).firstOrNull ??
        kids.where((k) => k.name == widget.childName).firstOrNull ??
        kids.firstOrNull;
    final today = ref.watch(todayProvider);
    final day = _picked ?? today;
    final monday = mondayOf(today);
    final blocks = kid?.on(day) ?? const <PlanBlock>[];
    final now = day == today ? ref.watch(minuteProvider).valueOrNull : null;
    final next = now == null ? null : blocks.where((b) => b.end > now).firstOrNull;
    return HeartBody(
      gap: AppGap.md,
      children: [
        if (kids.length > 1)
          Wrap(
            spacing: AppGap.sm,
            children: [
              for (final k in kids)
                ChoiceChip(
                  label: Text(k.name),
                  selected: k.id == kid?.id,
                  onSelected: (_) => setState(() => _childId = k.id),
                ),
            ],
          ),
        LifeCard(
          padding: const EdgeInsets.all(AppGap.xs),
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _dayCell(
                    DateTime(monday.year, monday.month, monday.day + i),
                    day,
                    today,
                    kid,
                  ),
                ),
            ],
          ),
        ),
        Text(
          '${day == today ? '오늘 · ' : ''}${dayLabel(day)}',
          style: lifeText(AppText.titleLg, weight: FontWeight.w800),
        ),
        if (blocks.isEmpty)
          LifeCard(
            padding: const EdgeInsets.all(AppGap.xl),
            child: Text(
              isChild ? '이날은 정해진 일정이 없어.' : '이날은 정해진 일정이 없어요.',
              textAlign: TextAlign.center,
              style: lifeText(AppText.title, color: LifeColors.sub),
            ),
          ),
        for (final b in blocks)
          _BlockCard(
            b,
            past: now != null && b.end <= now,
            tag: b != next
                ? null
                : b.start <= now!
                ? '지금'
                : '다음',
          ),
        Text(
          isChild ? '일정은 엄마 아빠가 가족 시간표 앱에서 고쳐.' : '보기만 하는 화면이에요. 고치는 일은 가족 시간표 앱에서 해요.',
          style: lifeText(AppText.label, color: LifeColors.sub),
        ),
        if (!isChild && !ref.watch(scheduleSampleProvider))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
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
              child: const Text('이 폰에서 연결 끊기'),
            ),
          ),
      ],
    );
  }

  Widget _dayCell(DateTime d, DateTime selected, DateTime today, ScheduleChild? kid) {
    final on = d == selected;
    final has = kid?.on(d).isNotEmpty ?? false;
    final color = on ? Colors.white : LifeColors.ink;
    return Semantics(
      selected: on,
      button: true,
      label: dayLabel(d),
      excludeSemantics: true,
      child: Material(
        color: on ? LifeColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => setState(() => _picked = d == today ? null : d),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Text(
                  d == today ? '오늘' : weekdayOf(d),
                  style: lifeText(AppText.caption, color: on ? Colors.white : LifeColors.sub),
                ),
                Text(
                  '${d.day}',
                  style: lifeText(AppText.title, weight: FontWeight.w800, color: color),
                ),
                // 일정이 있는 날에는 점을 찍는다.
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: has ? (on ? Colors.white : LifeColors.lav) : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard(this.block, {required this.past, this.tag});
  final PlanBlock block;
  final bool past;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final ink = past ? LifeColors.sub : LifeColors.ink;
    return LifeCard(
      color: tag == null ? Colors.white : LifeColors.warm,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clock(block.start),
                  style: lifeText(AppText.titleLg, weight: FontWeight.w900, color: ink),
                ),
                Text('~${clock(block.end)}', style: lifeText(AppText.label, color: LifeColors.sub)),
              ],
            ),
          ),
          Text(block.emoji, style: const TextStyle(fontSize: AppText.numMd)),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  block.title,
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800, color: ink),
                ),
                if (block.note.isNotEmpty)
                  Text(
                    block.note,
                    style: lifeText(AppText.body, color: LifeColors.sub, height: 1.4),
                  ),
              ],
            ),
          ),
          if (tag != null)
            Text(
              tag!,
              style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.over),
            ),
        ],
      ),
    );
  }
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
      PillButton(
        _busy ? '찾는 중…' : '연결하기',
        onPressed: _busy || _code.text.length != 6 ? null : _go,
      ),
      Text(
        'Lifecraft의 가족 코드와는 다른 코드예요. 여기서는 일정을 보기만 하고 고치지 않아요.',
        style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
      ),
    ],
  );
}
