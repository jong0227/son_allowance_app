import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'dday_screen.dart';
import 'heart_widgets.dart';
import 'praise_screen.dart';
import 'shop_screen.dart';

/// 부모 '할 일·소원': 할 일 | 소원
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final all = ref.watch(heartTasksProvider(child.id)).valueOrNull;
    if (all == null) return const SizedBox.shrink();
    final live = all.where((t) => t.graduatedAt == null).toList();
    final graduated = all.where((t) => t.graduatedAt != null).toList();
    final ready =
        ref.watch(graduationCandidatesProvider(child.id)).valueOrNull ?? const <HeartTask>[];

    return HeartBody(
      gap: AppGap.md,
      children: [
        HeartParentHeader(title: '할 일·소원', child: child),
        HeartTabs(
          labels: const ['할 일', '소원', '디데이'],
          value: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        ...switch (_tab) {
          1 => [WishManage(child: child)],
          2 => [DDayList(childId: child.id)],
          _ => _tasks(child, all, live, graduated, ready),
        },
      ],
    );
  }

  List<Widget> _tasks(
    Child child,
    List<HeartTask> all,
    List<HeartTask> live,
    List<HeartTask> graduated,
    List<HeartTask> ready,
  ) {
    void edit([HeartTask? t]) => openHeartPage(context, TaskPage(childId: child.id, editing: t));
    return [
      // 목록이 길어 맨 아래에 두면 찾기 어렵다.
      PillButton('할 일 추가', dark: all.isNotEmpty, onPressed: edit),
      if (all.isEmpty)
        FoxNote(
          FoxFace.encourage,
          '기본 할 일을 넣고 시작할까요?',
          body: '밥, 가방, 방 정리, 양치 등 ${HeartService.starters.length}가지예요.\n넣은 뒤에 고치거나 지울 수 있어요.',
          action: PillButton(
            '한 번에 넣기',
            onPressed: () =>
                ref.read(heartServiceProvider).addStarters(child.id, by: editorName(ref)),
          ),
        ),
      if (live.isNotEmpty)
        LifeCard(
          onTap: () => showHeartSheet(context, const _GraduateHelp()),
          child: Row(
            children: [
              const PixelIcon('tier_grass', size: PixelSize.md),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Text(
                  '습관 졸업은 어떻게 하나요?',
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
            ],
          ),
        ),
      for (final i in ref.watch(newStartersProvider(child.id)).valueOrNull ?? const <int>[])
        _NewStarter(childId: child.id, index: i),
      for (final t in ready) _Graduate(task: t),
      if (live.isNotEmpty) ...[
        _group(context, '기본 할 일', live.where((t) => t.taskGroup != 'power').toList(), edit),
        for (final p in HeartPower.values)
          _group(
            context,
            p.title,
            live.where((t) => t.taskGroup == 'power' && t.power == p.no).toList(),
            edit,
          ),
        Text(
          '마음 헤아리기 · 도전하기 · 사이좋게는 아이가 체크하면 어땠는지 한 줄 물어봐요. 안 써도 괜찮아요.',
          style: lifeText(AppText.body, color: LifeColors.sub),
        ),
      ],
      if (graduated.isNotEmpty) _group(context, '졸업한 할 일 ${graduated.length}개', graduated, null),
    ];
  }

  Widget _group(
    BuildContext context,
    String title,
    List<HeartTask> tasks,
    void Function(HeartTask)? onTap,
  ) {
    if (tasks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        const SizedBox(height: AppGap.sm),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Column(
            children: [
              for (final t in tasks)
                InkWell(
                  onTap: onTap == null ? null : () => onTap(t),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        PixelIcon(taskIcon(t.title, power: t.power), size: PixelSize.sm),
                        const SizedBox(width: AppGap.cozy),
                        Expanded(
                          child: Text(
                            t.title,
                            style: lifeText(AppText.title, weight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          [
                            ?t.timeLabel,
                            // '매일'은 모든 줄에 붙어 눈에 걸리기만 한다.
                            if (onTap != null && t.weekdays != 127) weekdaysLabel(t.weekdays),
                          ].join(' · '),
                          style: lifeText(AppText.label, color: LifeColors.sub),
                        ),
                        if (onTap != null)
                          const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String weekdaysLabel(int bits) => bits & onceAWeek == 0
    ? _daysLabel(bits)
    : '${_daysLabel(bits)} 중 하루';

String _daysLabel(int bits) => switch (bits & 127) {
  127 => '매일',
  31 => '평일',
  96 => '주말',
  final b => [
    for (var i = 0; i < 7; i++)
      if (b & (1 << i) != 0) weekdayNames[i],
  ].join(' '),
};

/// 앱이 새로 권하는 기본 할 일. 넣거나 거절하면 사라진다.
class _NewStarter extends ConsumerWidget {
  const _NewStarter({required this.childId, required this.index});
  final String childId;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (title, power, _) = HeartService.starters[index];
    void answer(bool add) =>
        ref.read(heartServiceProvider).answerStarter(childId, index, add: add, by: editorName(ref));
    return LifeCard(
      color: LifeColors.warm,
      child: Row(
        children: [
          PixelIcon(taskIcon(title, power: power), size: PixelSize.lg),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('새 기본 할 일', style: lifeText(AppText.label, color: warmInk)),
                Text(title, style: lifeText(AppText.bodyLg, weight: FontWeight.w800)),
              ],
            ),
          ),
          PillButton('넣기', small: true, onPressed: () => answer(true)),
          IconButton(
            tooltip: '안 넣기',
            onPressed: () => answer(false),
            icon: const Icon(Icons.close, size: 18, color: LifeColors.sub),
          ),
        ],
      ),
    );
  }
}

/// 오래 잘 해 온 할 일을 졸업시킬지 묻는다.
class _Graduate extends ConsumerWidget {
  const _Graduate({required this.task});
  final HeartTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LifeCard(
    color: LifeColors.warm,
    child: Row(
      children: [
        const Fox(FoxFace.cheer, size: 48),
        const SizedBox(width: AppGap.cozy),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '‘${task.title}’,\n이제 졸업할까요?',
                style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
              ),
              if (ref.watch(habitScoresProvider(task.childId))[task.id] case final s?)
                Text(
                  '최근 ${s.total}일 중 ${s.done}일 했어요',
                  style: lifeText(AppText.label, color: warmInk),
                ),
            ],
          ),
        ),
        PillButton('졸업', small: true, onPressed: () => graduate(context, ref, task)),
      ],
    ),
  );
}

/// 습관 졸업 설명
class _GraduateHelp extends StatelessWidget {
  const _GraduateHelp();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('습관 졸업', style: lifeText(AppText.heading, weight: FontWeight.w800)),
      const SizedBox(height: AppGap.md),
      for (final (title, body) in const [
        ('8주가 지나면 앱이 물어봐요', '할 일을 넣은 지 8주가 되면 이 화면에 ‘이제 졸업할까요?’ 카드가 떠요. 최근 4주 동안 며칠 했는지도 보여요.'),
        (
          '부모가 정해요',
          '말하지 않아도 스스로 하면 [졸업]을 누르세요. 아직이면 그대로 두면 돼요. 더 일찍 졸업시키려면 할 일을 눌러 맨 아래 [졸업시키기]를 누르세요.',
        ),
        ('졸업하면', '매일 목록에서 빠지고, 아이에게 축하 카드가 가고, 아이의 ‘내 기록’에 블록이 하나 쌓여요. 빈자리에 새 도전을 넣어 주세요.'),
      ]) ...[
        Text(title, style: lifeText(AppText.title, weight: FontWeight.w800)),
        const SizedBox(height: AppGap.xxs),
        Text(body, style: lifeText(AppText.bodyLg, height: 1.55)),
        const SizedBox(height: AppGap.lg),
      ],
    ],
  );
}

Future<bool> graduate(BuildContext context, WidgetRef ref, HeartTask task) async {
  final yes = await heartConfirm(
    context,
    '‘${task.title}’ 졸업',
    '매일 목록에서 빠지고, 아이에게 축하 카드가 가요.',
    '졸업시키기',
  );
  if (!yes) return false;
  await ref.read(heartServiceProvider).graduateTask(task, by: editorName(ref));
  return true;
}

/// 할 일 추가·수정
class TaskPage extends ConsumerStatefulWidget {
  const TaskPage({super.key, required this.childId, this.editing, this.title, this.suggestionId});
  final String childId;
  final HeartTask? editing;

  /// 아이의 제안에서 왔을 때 미리 채울 이름과 그 제안
  final String? title;
  final String? suggestionId;

  @override
  ConsumerState<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends ConsumerState<TaskPage> {
  late final _title = TextEditingController(text: widget.editing?.title ?? widget.title);
  late int? _power = widget.editing?.power;
  late int _days = widget.editing?.weekdays ?? 127;
  late String? _time = widget.editing?.timeLabel;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final service = ref.read(heartServiceProvider);
    final by = editorName(ref);
    final ok = await heartTry(context, () async {
      await service.saveTask(
        widget.childId,
        id: widget.editing?.id,
        title: _title.text,
        power: _power,
        timeLabel: _time,
        weekdays: _days,
        by: by,
      );
      if (widget.suggestionId case final id?) {
        await service.markSeen(widget.childId, id, reply: '좋은 생각이야! 할 일에 넣었어.', by: by);
      }
    });
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    Navigator.of(context).pop();
  }

  Future<void> _pickTime() async {
    final parts = (_time ?? '20:30').split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 20,
        minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30,
      ),
    );
    if (t == null || !mounted) return;
    setState(
      () => _time = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
    );
  }

  Future<void> _delete() async {
    final yes = await heartConfirm(
      context,
      '할 일을 지울까요?',
      '앞으로 목록에 나오지 않아요. 지난 기록은 그대로 남아요.',
      '지우기',
    );
    if (!yes) return;
    await ref.read(heartServiceProvider).deleteTask(widget.editing!.id, by: editorName(ref));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;
    final head = lifeText(AppText.title, weight: FontWeight.w800);
    return HeartFormPage(
      title: editing == null ? '할 일 추가' : '할 일 고치기',
      action: editing == null ? '추가' : '저장',
      dirty: _title.text.trim() != (editing?.title ?? widget.title ?? '').trim(),
      onAction: _busy || _title.text.trim().isEmpty || _days & 127 == 0 ? null : _save,
      children: [
        TextField(
          controller: _title,
          maxLength: 40,
          style: lifeText(AppText.titleLg),
          decoration: const InputDecoration(hintText: '예) 준비물 챙기기', counterText: ''),
        ),
        Text('어디에 넣을까요? (안 고르면 기본 할 일)', style: head),
        PowerPicker(value: _power, onChanged: (v) => setState(() => _power = v)),
        if (HeartPower.of(_power)?.byStory ?? false)
          Text(
            '마음에 관한 일이에요. 아이가 체크하면 어땠는지 한 줄 물어봐요. 안 해도 해낸 비율은 내려가지 않아요.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
        Text('요일', style: head),
        Row(
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) const SizedBox(width: AppGap.xs),
              Expanded(
                child: Semantics(
                  selected: _days & (1 << i) != 0,
                  button: true,
                  child: LifeCard(
                    radius: AppRadius.md,
                    color: _days & (1 << i) != 0 ? LifeColors.ink : LifeColors.fog,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    onTap: () => setState(() => _days ^= 1 << i),
                    child: Text(
                      weekdayNames[i],
                      textAlign: TextAlign.center,
                      style: lifeText(
                        AppText.bodyLg,
                        weight: FontWeight.w700,
                        color: _days & (1 << i) != 0 ? Colors.white : LifeColors.sub,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('고른 요일 중 하루만 하면 돼요', style: lifeText(AppText.bodyLg)),
          subtitle: Text(
            '먼저 한 날이 있으면 다른 날에는 안 나와요.',
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          value: _days & onceAWeek != 0,
          onChanged: (_) => setState(() => _days ^= onceAWeek),
        ),
        Row(
          children: [
            Expanded(child: Text('시간 표시 (알림은 울리지 않아요)', style: head)),
            if (_time != null)
              IconButton(
                tooltip: '시간 지우기',
                onPressed: () => setState(() => _time = null),
                icon: const Icon(Icons.close, size: 18),
              ),
            PillButton(_time ?? '없음', small: true, dark: false, onPressed: _pickTime),
          ],
        ),
        if (editing != null)
          Row(
            children: [
              Expanded(child: PillButton('지우기', small: true, dark: false, onPressed: _delete)),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: PillButton(
                  '졸업시키기',
                  small: true,
                  dark: false,
                  onPressed: () async {
                    if (await graduate(context, ref, editing) && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }
}
