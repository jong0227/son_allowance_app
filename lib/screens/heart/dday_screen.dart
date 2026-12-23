import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dday.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 아이의 '기다리는 날' 화면
class DDayPage extends StatelessWidget {
  const DDayPage({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context) => HeartSubPage(
    title: '기다리는 날',
    child: HeartBody(children: [DDayList(childId: childId)]),
  );
}

/// 기다리는 날 목록. 아이 화면과 부모의 '할 일·소원'이 같이 쓴다. 누구나 더하고 고칠 수 있다.
class DDayList extends ConsumerWidget {
  const DDayList({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final days = ref.watch(ddaysProvider(childId));
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    void open([DDay? d]) => openHeartPage(context, DDayForm(childId: childId, editing: d));
    final shown = ref.watch(shownDDayProvider(childId));
    final pinned = days.any((d) => d.key == ref.watch(ddayPinProvider(childId)));
    void pick(String? key) => ref.read(ddayPinProvider(childId).notifier).pick(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown != null) ...[
          _Next(shown, today: today, onTap: () => open(shown)),
          const SizedBox(height: AppGap.md),
        ],
        PillButton('기다리는 날 추가', onPressed: open),
        const SizedBox(height: AppGap.md),
        if (shown != null) ...[
          SectionTitle(isChild ? '어떤 날을 보여 줄까?' : '이 폰에 보여 줄 날'),
          const SizedBox(height: AppGap.sm),
          LifeCard(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              children: [
                _row(
                  on: !pinned,
                  title: '가장 가까운 날',
                  note: isChild ? '날이 지나면 저절로 바뀌어' : '날이 지나면 저절로 바뀌어요',
                  onTap: () => pick(null),
                ),
                for (final d in days)
                  _row(
                    on: pinned && d.key == shown.key,
                    title: d.title,
                    note: dayLabel(d.next(today)),
                    left: ddayLabel(d.left(today)),
                    onTap: () => pick(d.key),
                    onEdit: () => open(d),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppGap.md),
        ],
        Text(
          isChild
              ? '생일이나 여행처럼 기다리는 날을 더 넣어 봐. 엄마 아빠 폰에서도 보여.'
              : '아이도 자기 폰에서 넣고 고칠 수 있어요. 음력 생일은 해마다 날짜가 달라서, 그해 날짜를 ‘이번 한 번만’으로 넣어 주세요.',
          style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
        ),
      ],
    );
  }

  /// 한 줄을 누르면 그날을 고르고, 연필을 누르면 고친다.
  Widget _row({
    required bool on,
    required String title,
    required String note,
    required VoidCallback onTap,
    String? left,
    VoidCallback? onEdit,
  }) => Semantics(
    selected: on,
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              Icon(
                on ? Icons.radio_button_checked : Icons.radio_button_off,
                color: on ? LifeColors.lav : LifeColors.sub,
              ),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: lifeText(AppText.title, weight: FontWeight.w800)),
                    Text(note, style: lifeText(AppText.label, color: LifeColors.sub)),
                  ],
                ),
              ),
              if (left != null)
                Text(
                  left,
                  style: lifeText(AppText.titleLg, weight: FontWeight.w900, color: LifeColors.lav),
                ),
              if (onEdit != null)
                IconButton(
                  tooltip: '$title 고치기',
                  icon: const Icon(Icons.edit_outlined, size: 18, color: LifeColors.sub),
                  onPressed: onEdit,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// '오늘' 화면에 보이는 날
class _Next extends StatelessWidget {
  const _Next(this.day, {required this.today, required this.onTap});
  final DDay day;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final left = day.left(today);
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.all(AppGap.xl),
      onTap: onTap,
      child: Column(
        children: [
          Fox(left == 0 ? FoxFace.cheer : FoxFace.normal, size: 96),
          const SizedBox(height: AppGap.sm),
          Text(
            left == 0 ? '오늘이야!' : 'D-$left',
            style: lifeText(AppText.numHero, weight: FontWeight.w900, color: warmInk),
          ),
          Text(
            left == 0 ? day.title : '$left밤 자면 ${day.title}',
            textAlign: TextAlign.center,
            style: lifeText(AppText.heading, weight: FontWeight.w800),
          ),
          Text(dayLabel(day.next(today)), style: lifeText(AppText.body, color: LifeColors.sub)),
        ],
      ),
    );
  }
}

/// 기다리는 날 추가·수정
class DDayForm extends ConsumerStatefulWidget {
  const DDayForm({super.key, required this.childId, this.editing});
  final String childId;
  final DDay? editing;

  @override
  ConsumerState<DDayForm> createState() => _DDayFormState();
}

class _DDayFormState extends ConsumerState<DDayForm> {
  late final _title = TextEditingController(text: widget.editing?.title);
  late int? _month = widget.editing?.month;
  late int? _day = widget.editing?.day;
  late bool _yearly = widget.editing?.year == null;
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

  bool get _dirty {
    final e = widget.editing;
    return _title.text.trim() != (e?.title ?? '') ||
        _month != e?.month ||
        _day != e?.day ||
        _yearly != (e?.year == null);
  }

  /// 지금 적은 대로의 날. 한 번뿐인 날은 앞으로 올 가장 가까운 그날로 정한다.
  DDay? get _draft {
    final (title, m, d) = (_title.text.trim(), _month, _day);
    if (title.isEmpty || m == null || d == null) return null;
    final key = widget.editing?.key ?? '${DateTime.now().millisecondsSinceEpoch}';
    final day = DDay(key: key, title: title, month: m, day: d);
    if (_yearly) return day;
    final next = day.next(ref.read(todayProvider));
    return DDay(key: key, title: title, month: next.month, day: next.day, year: next.year);
  }

  Future<void> _save(DDay day) async {
    setState(() => _busy = true);
    await ref.read(heartServiceProvider).saveDDay(widget.childId, day, by: editorName(ref));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove(DDay day) async {
    if (await heartConfirm(context, '‘${day.title}’ 지우기', '기다리는 날 목록에서 사라져요.', '지우기')) {
      await _save(day.hide());
    }
  }

  Widget _pick(String unit, int? value, int count, ValueChanged<int?> onChanged) => Expanded(
    child: DropdownButtonFormField<int>(
      key: ValueKey('$unit$count$value'),
      initialValue: value,
      hint: Text(unit),
      menuMaxHeight: 360,
      items: [
        for (var i = 1; i <= count; i++)
          DropdownMenuItem(
            value: i,
            child: Text('$i$unit', style: lifeText(AppText.titleLg, weight: FontWeight.w700)),
          ),
      ],
      onChanged: onChanged,
    ),
  );

  Widget _choice(String label, bool yearly) => Expanded(
    child: Semantics(
      selected: _yearly == yearly,
      button: true,
      child: LifeCard(
        radius: AppRadius.md,
        color: _yearly == yearly ? LifeColors.ink : LifeColors.fog,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        onTap: () => setState(() => _yearly = yearly),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: lifeText(
            AppText.bodyLg,
            weight: FontWeight.w700,
            color: _yearly == yearly ? Colors.white : LifeColors.sub,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final editing = widget.editing;
    final draft = _draft;
    final head = lifeText(AppText.title, weight: FontWeight.w800);
    return HeartFormPage(
      title: editing == null ? '기다리는 날 추가' : '기다리는 날 고치기',
      action: editing == null ? '추가' : '저장',
      dirty: _dirty,
      onAction: _busy || draft == null ? null : () => _save(draft),
      children: [
        Text('무슨 날이야?', style: head),
        TextField(
          controller: _title,
          maxLength: DDay.maxTitle,
          style: lifeText(AppText.titleLg),
          decoration: const InputDecoration(hintText: '예) 내 생일', counterText: ''),
        ),
        if (editing == null)
          StarterChips(const ['내 생일', '동생 생일', '엄마 생일', '아빠 생일', '가족 여행'], controller: _title),
        Text('언제야?', style: head),
        Row(
          children: [
            _pick('월', _month, 12, (m) {
              setState(() {
                _month = m;
                if (_day case final d?) _day = min(d, DDay.lastDay(m!));
              });
            }),
            const SizedBox(width: AppGap.sm),
            _pick('일', _day, DDay.lastDay(_month ?? 1), (d) => setState(() => _day = d)),
          ],
        ),
        Row(
          children: [
            _choice('해마다 와', true),
            const SizedBox(width: AppGap.sm),
            _choice('이번 한 번만', false),
          ],
        ),
        if (draft != null)
          LifeCard(
            color: LifeColors.warm,
            child: Text(
              switch (draft.left(today)) {
                0 => '오늘이 ${draft.title}!',
                final n => '${dayLabel(draft.next(today))}, $n밤 자면 돼!',
              },
              textAlign: TextAlign.center,
              style: lifeText(AppText.bodyLg, weight: FontWeight.w800, color: warmInk),
            ),
          ),
        if (editing != null)
          PillButton('지우기', dark: false, onPressed: _busy ? null : () => _remove(editing)),
      ],
    );
  }
}
