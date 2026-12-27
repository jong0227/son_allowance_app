import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';
import 'story_talk.dart';
import 'week_report.dart';

// 가족회의: ① 꾸준히 한 일은 몇 번 중 몇 번, 특별한 일은 요일마다 돌아보고 ② 자랑을 골라 한 줄씩 다듬고 ③ 가족 앞에서 한 장씩 발표한다.
// 그다음 엄마·아빠가 한마디를 남기고, 아주 잘한 주에는 주말 선물을 정한다(meeting_screen).
// 자랑은 아이가 **한 일**만이다. 엄마·아빠가 써 준 칭찬 글은 '받은 칭찬'으로 누가 썼는지와 함께 따로 보인다.
// 빠뜨린 일은 보여 주지 않는다(부모 가족회의 화면에서만). 여기서 하트를 약속하지도 않는다.

/// 자랑으로 고를 수 있는 것 하나
typedef Proof = ({String text, String icon, HeartPower? power});

/// 그날 한 특별한 일 하나. [proof]는 고르면 들어갈 자랑
typedef Deed = ({String label, Proof proof});

/// 날마다(여러 요일에) 하는 일. [proof]는 '방 정리하기 6번 중 5번'
typedef Habit = ({String title, Proof proof, int done, int total});

/// 여섯 힘에 들지 않는 자랑을 모으는 칸
const otherProofs = '기타 자랑하기';

/// 한 주를 숫자와 자랑거리로 모은 것
class WeekFacts {
  WeekFacts._(this.done, this.dids, this.stories, this.cards, this.proofs, this.habits, this.byDay,
      this.powers);
  final int done, dids, stories;

  /// 받은 칭찬 카드(새것부터)
  final List<HeartNote> cards;
  final List<Proof> proofs;

  /// 꾸준히 하는 일. 한 번이라도 한 것만, 많이 한 것부터.
  final List<Habit> habits;

  /// 할 일 이름 → 지금 글([WeekPitch.renew])
  Map<String, String> get texts => {for (final h in habits) h.title: h.proof.text};

  /// 요일마다 한 특별한 일(찾아서 한 일, 이야기, 한 주에 한 번 있는 할 일)
  final Map<DateTime, List<Deed>> byDay;
  final PowerTally powers;

  ({HeartPower power, int count})? get topPower {
    ({HeartPower power, int count})? best;
    powers.forEach((p, m) {
      final n = m.values.fold(0, (a, b) => a + b);
      if (n > (best?.count ?? 0)) best = (power: p, count: n);
    });
    return best;
  }

  /// 자료를 아직 읽는 중이면 null
  static WeekFacts? watch(WidgetRef ref, String childId, DateTime monday) {
    final range = weekRange(childId, monday);
    final days = ref.watch(heartRangeProvider(range)).valueOrNull;
    final notes = ref.watch(heartNotesProvider(childId)).valueOrNull;
    if (days == null || notes == null) return null;
    bool inWeek(DateTime d) => !d.isBefore(range.from) && d.isBefore(range.to);
    final week = notes.where((n) => inWeek(n.date)).toList();
    final stories = ref
        .watch(storiesProvider(childId))
        .where((s) => s.kind != StoryKind.suggest && inWeek(s.date))
        .toList();
    final today = ref.watch(todayProvider);
    final counts = <String, ({int n, int all, int? power})>{};
    for (final MapEntry(key: date, value: d) in days.entries) {
      for (final t in d.tasks) {
        final did = d.done.contains(t.id);
        // 쉬는 날과, 아직 하루가 남은 오늘은 안 했다고 세지 않는다.
        if (!did && (d.rest || date == today)) continue;
        final c = counts[t.title];
        counts[t.title] = (n: (c?.n ?? 0) + (did ? 1 : 0), all: (c?.all ?? 0) + 1, power: t.power);
      }
    }
    counts.removeWhere((_, c) => c.n == 0);
    // 한 주에 한 번 하는 일(분리수거, 도서관)은 꾸준히 하는 일이 아니라 그날의 특별한 일이다.
    final weekly = {
      for (final t in ref.watch(heartTasksProvider(childId)).valueOrNull ?? const <HeartTask>[])
        if (t.weekdays & onceAWeek != 0 || (t.weekdays & (t.weekdays - 1)) == 0) t.title,
    };
    final tasks = counts.entries.toList()..sort((a, b) => b.value.n.compareTo(a.value.n));
    final dids = <String, ({int n, int? power})>{};
    for (final n in week.where((n) => n.kind == 'did')) {
      dids[n.message] = (n: (dids[n.message]?.n ?? 0) + 1, power: n.power);
    }
    final praises = week.where((n) => n.kind == 'praise').toList();
    String icon(int? power, String other) => HeartPower.of(power)?.icon ?? other;
    String times(String text, int n) => n > 1 ? '$text $n번' : text;
    final proofs = <String, Proof>{}; // 같은 말은 한 번만
    Proof add(String text, String icon, int? power) =>
        proofs.putIfAbsent(text, () => (text: text, icon: icon, power: HeartPower.of(power)));
    final didProofs = {
      for (final MapEntry(:key, :value) in dids.entries)
        key: add(times(key, value.n), icon(value.power, 'day_record'), value.power),
    };
    final taskProofs = {
      for (final e in tasks)
        e.key: add(
          weekly.contains(e.key) ? e.key : '${e.key} ${e.value.all}번 중 ${e.value.n}번',
          taskIcon(e.key, power: e.value.power),
          e.value.power,
        ),
    };
    final habits = <Habit>[
      for (final e in tasks)
        if (!weekly.contains(e.key))
          (title: e.key, proof: taskProofs[e.key]!, done: e.value.n, total: e.value.all),
    ];
    final storyProofs = {
      for (final s in stories) s.id: add(_storyProof(s), icon(s.power, s.kind.icon), s.power),
    };
    final byDay = <DateTime, List<Deed>>{
      for (final MapEntry(key: d, value: day) in days.entries)
        d: [
          for (final n in week)
            if (n.kind == 'did' && dayOf(n.date) == d)
              (label: n.message, proof: didProofs[n.message]!),
          for (final s in stories)
            if (dayOf(s.date) == d) (label: _storyProof(s), proof: storyProofs[s.id]!),
          for (final t in day.tasks)
            if (weekly.contains(t.title) && day.done.contains(t.id))
              (label: t.title, proof: taskProofs[t.title]!),
        ],
    };
    return WeekFacts._(
      tasks.fold(0, (a, e) => a + e.value.n),
      dids.values.fold(0, (a, e) => a + e.n),
      stories.length,
      praises,
      proofs.values.toList(),
      habits,
      byDay,
      tallyPowers(days, week),
    );
  }

  static String _storyProof(Story s) => switch (s.kind) {
    StoryKind.english => '영어 일기 쓰기 (${weekdayOf(s.date)}요일)',
    StoryKind.reading => '책 읽고 기록하기${s.title == null ? '' : ' · ${s.title}'}',
    StoryKind.mind => '마음 일기 쓰기 (${weekdayOf(s.date)}요일)',
    _ => s.text.split('\n').first,
  };
}

/// '내 기록' 맨 위의 입구
class PitchEntry extends ConsumerWidget {
  const PitchEntry({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monday = mondayOf(ref.watch(todayProvider));
    final n = ref.watch(pitchProvider((childId: childId, monday: monday)))?.picks.length ?? 0;
    final report = ref.watch(buddyOnProvider) && ref.watch(needsPitchProvider(childId));
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: asChild(context, ref, () => openHeartPage(context, PitchPage(childId: childId))),
      child: Row(
        children: [
          const Fox(FoxFace.encourage, size: 64),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('가족회의 준비하기', style: lifeText(AppText.titleLg, weight: FontWeight.w900)),
                Text(
                  report
                      ? 'AI가 쓴 한 주 보고서를 볼 수 있어'
                      : n == 0
                      ? '이번 주에 뭘 했는지 보고 자랑을 골라 봐' : '자랑 $n개를 골라 뒀어',
                  style: lifeText(AppText.body, weight: FontWeight.w700, color: warmInk),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: warmInk),
        ],
      ),
    );
  }
}

/// 가족회의 준비: 돌아보기 → 자랑 다듬기 → 발표하기
class PitchPage extends ConsumerStatefulWidget {
  const PitchPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<PitchPage> createState() => _PitchPageState();
}

class _PitchPageState extends ConsumerState<PitchPage> {
  final _say = TextEditingController();
  final _own = TextEditingController();
  final _why = TextEditingController();

  /// 지금 한 줄을 쓰고 있는 자랑
  String? _editing;
  WeekPitch _pitch = const WeekPitch();
  WeekPitch _saved = const WeekPitch();
  bool _lastWeek = false;
  int _step = 0;

  /// 요일별(false) | 힘별(true)
  bool _byPower = false;
  late DateTime _day = ref.read(todayProvider);
  final _open = <String>{};
  bool _allHabits = false;

  DateTime get _monday {
    final m = mondayOf(ref.read(todayProvider));
    return _lastWeek ? DateTime(m.year, m.month, m.day - 7) : m;
  }

  @override
  void initState() {
    super.initState();
    _load();
    _say.addListener(() => setState(() {}));
    _own.addListener(() => setState(() {}));
    _why.addListener(() => setState(() {}));
  }

  void _load() {
    _saved =
        ref.read(pitchProvider((childId: widget.childId, monday: _monday))) ?? const WeekPitch();
    _pitch = _saved;
    _editing = null;
    _say.text = _saved.say;
  }

  @override
  void dispose() {
    _say.dispose();
    _own.dispose();
    _why.dispose();
    super.dispose();
  }

  WeekPitch get _now {
    final p = _pitch.copyWith(say: _say.text.trim());
    final e = _editing;
    return e != null && p.picks.contains(e) ? p.explain(e, _why.text.trim()) : p;
  }

  Future<void> _save() async {
    final pitch = _now;
    if (pitch == _saved) return;
    await ref
        .read(heartServiceProvider)
        .savePitch(widget.childId, _monday, pitch, by: editorName(ref));
    if (mounted) {
      setState(() {
        _saved = pitch;
        _pitch = pitch;
      });
    }
  }

  void _edit(String? pick) => setState(() {
    _pitch = _now;
    _editing = pick;
    _why.text = _pitch.why[pick] ?? '';
  });

  bool _toggle(String text, int? power) {
    final next = _now.toggle(text, power);
    if (next == null) {
      heartToast(context, pitchFull);
      return false;
    }
    setState(() => _pitch = next);
    return true;
  }

  void _toggleCard(HeartNote card) {
    final next = _now.toggleCard(card.id);
    next == null ? heartToast(context, cardsFull) : setState(() => _pitch = next);
  }

  void _addOwn() {
    final text = _own.text.trim();
    if (text.isEmpty || _pitch.picks.contains(text)) return;
    if (_toggle(text, null)) _own.clear();
  }

  Future<void> _go(int step) async {
    await _save();
    if (!mounted) return;
    setState(() => _step = step);
    // 다듬을 차례가 되면 아직 안 쓴 첫 자랑을 펼쳐 둔다.
    _edit(step == 1 ? _pitch.ordered.where((p) => !_pitch.why.containsKey(p)).firstOrNull : null);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(todayProvider);
    final monday = _monday;
    final facts = WeekFacts.watch(ref, widget.childId, monday);
    if (facts != null) {
      _pitch = _pitch.renew(facts.texts);
      _saved = _saved.renew(facts.texts);
      if (_editing case final e? when !_pitch.picks.contains(e)) {
        _editing = WeekPitch(picks: [e]).renew(facts.texts).picks.single;
      }
    }
    return HeartFormPage(
      key: ValueKey(_step), // 단계를 넘기면 맨 위부터
      title: '가족회의 준비',
      action: switch (_step) {
        0 => '다음: 자랑 다듬기',
        1 => '다음: 하고 싶은 말',
        _ => '발표 화면 보기',
      },
      dirty: _now != _saved,
      onAction: facts == null
          ? null
          : _step < 2
          ? () => _go(_step + 1)
          : () async {
              await _save();
              if (context.mounted) {
                await openHeartPage(
                  context,
                  PitchShowPage(childId: widget.childId, monday: monday),
                );
              }
            },
      children: [
        HeartTabs(
          labels: const ['1 돌아보기', '2 자랑 다듬기', '3 발표하기'],
          value: _step,
          onChanged: (i) => _go(i),
        ),
        if (facts != null)
          ...switch (_step) {
            0 => _look(facts, monday),
            1 => _polish(),
            _ => _speak(facts),
          },
      ],
    );
  }

  /// AI 보고서를 읽고, 마음에 들면 권한 자랑과 할 말로 발표를 채운다.
  Future<void> _openReport(WeekFacts facts) async {
    await _save();
    if (!mounted) return;
    final use = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WeekReportPage(childId: widget.childId, monday: _monday),
      ),
    );
    final report = ref.read(weekReportProvider((childId: widget.childId, monday: _monday)));
    if (use != true || !mounted || report == null) return;
    // 보고서를 쓴 뒤 하루가 지나 숫자가 바뀐 자랑은 지금 것으로 넣는다.
    final fresh = report.renamed({
      for (final p in report.picks)
        p.text: WeekPitch(picks: [p.text]).renew(facts.texts).picks.single,
    });
    setState(() {
      _pitch = fresh.into(_now, {for (final p in facts.proofs) p.text: p.power?.no});
      _say.text = _pitch.say;
    });
    await _go(1);
    if (mounted) heartToast(context, 'AI가 고른 자랑을 넣었어. 네 말로 고쳐 봐!');
  }

  Widget _head(String text) => Row(
    children: [
      Expanded(
        child: Text(text, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
      ),
      Text(
        '${_pitch.picks.length}/${WeekPitch.most}',
        style: lifeText(AppText.titleLg, weight: FontWeight.w900, color: LifeColors.lav),
      ),
    ],
  );

  // ---- 1 돌아보기 ----

  List<Widget> _look(WeekFacts facts, DateTime monday) {
    final today = ref.read(todayProvider);
    final days = [for (var i = 0; i < 7; i++) DateTime(monday.year, monday.month, monday.day + i)];
    final day = days.contains(_day) ? _day : days.last;
    final deeds = facts.byDay[day] ?? const <Deed>[];
    final cards = facts.cards.where((c) => dayOf(c.date) == day).toList();
    final known = {for (final p in facts.proofs) p.text};
    // 직접 적었거나, 고른 뒤 기록이 바뀐 자랑도 다시 뺄 수 있게 남긴다.
    final extra = _pitch.picks.where((t) => !known.contains(t)).toList();
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    return [
      HeartTabs(
        labels: const ['지난주', '이번 주'],
        value: _lastWeek ? 0 : 1,
        onChanged: (i) async {
          await _save(); // 고르던 것을 잃지 않게
          if (!mounted) return;
          setState(() {
            _lastWeek = i == 0;
            _day = _lastWeek ? _monday : ref.read(todayProvider);
            _load();
          });
        },
      ),
      if (ref.watch(buddyOnProvider))
        ReportEntry(childId: widget.childId, monday: monday, onOpen: () => _openReport(facts)),
      PitchNumbers(facts),
      _head('자랑하고 싶은 일을 골라 봐'),
      if (!_byPower) ...[
        if (facts.habits.isNotEmpty) ...[
          _part('꾸준히 한 일'),
          Column(
            children: [
              for (final h in _allHabits ? facts.habits : facts.habits.take(6)) _habitRow(h),
              if (!_allHabits && facts.habits.length > 6)
                PillButton(
                  '${facts.habits.length - 6}개 더 보기',
                  small: true,
                  dark: false,
                  onPressed: () => setState(() => _allHabits = true),
                ),
            ],
          ),
        ],
        _part('특별히 한 일'),
        Row(
          children: [
            for (final d in days)
              Expanded(
                child: _dayChip(
                  d,
                  on: d == day,
                  count: d.isAfter(today) ? null : facts.byDay[d]?.length ?? 0,
                ),
              ),
          ],
        ),
        if (deeds.isEmpty)
          Text('${weekdayOf(day)}요일에는 적어 둔 특별한 일이 없어. 생각나는 일이 있으면 아래에 적어 봐.', style: sub)
        else
          Column(
            children: [
              for (final d in deeds)
                _row(d.proof, d.label, note: d.proof.text == d.label ? null : d.proof.text),
            ],
          ),
        if (cards.isNotEmpty) ...[
          Text('이날 받은 칭찬', style: lifeText(AppText.title, weight: FontWeight.w800)),
          for (final c in cards) _cardRow(c),
        ],
      ] else ...[
        for (final p in HeartPower.values)
          if ([
                for (final x in facts.proofs)
                  if (x.power == p) x,
              ]
              case final list when list.isNotEmpty)
            _group(p, list),
        if ([
              for (final x in facts.proofs)
                if (x.power == null) x,
            ]
            case final list when list.isNotEmpty)
          _group(null, list),
      ],
      if (extra.isNotEmpty)
        Column(
          children: [
            for (final t in extra)
              _row((
                text: t,
                icon: _pitch.powerOf(t)?.icon ?? 'day_record',
                power: _pitch.powerOf(t),
              ), t),
          ],
        ),
      Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('ownProof'),
              controller: _own,
              maxLength: 60,
              onSubmitted: (_) => _addOwn(),
              style: lifeText(AppText.title),
              decoration: const InputDecoration(hintText: '여기 없는 자랑을 적어 봐', counterText: ''),
            ),
          ),
          const SizedBox(width: AppGap.sm),
          PillButton('넣기', small: true, onPressed: _own.text.trim().isEmpty ? null : _addOwn),
        ],
      ),
      PillButton(
        _byPower ? '요일별로 보기' : '힘별로 모아 보기',
        small: true,
        dark: false,
        onPressed: () => setState(() => _byPower = !_byPower),
      ),
    ];
  }

  /// 요일 단추. [count]가 null이면 아직 안 온 날
  Widget _dayChip(DateTime d, {required bool on, required int? count}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Semantics(
      selected: on,
      button: true,
      child: LifeCard(
        radius: AppRadius.md,
        color: on ? LifeColors.ink : LifeColors.fog,
        padding: const EdgeInsets.symmetric(vertical: 8),
        onTap: count == null ? null : () => setState(() => _day = d),
        child: Column(
          children: [
            Text(
              weekdayOf(d),
              style: lifeText(
                AppText.title,
                weight: FontWeight.w800,
                color: on
                    ? Colors.white
                    : count == null
                    ? LifeColors.sub
                    : LifeColors.ink,
              ),
            ),
            Text(
              count == null || count == 0 ? '·' : '$count',
              style: lifeText(AppText.label, color: on ? Colors.white : LifeColors.sub),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _row(Proof p, String label, {String? note}) {
    final on = _pitch.picks.contains(p.text);
    return _tickRow(
      on: on,
      icon: p.icon,
      label: label,
      note: note == null ? null : '이번 주 ${note.substring(label.length).trim()}',
      onTap: () => _toggle(p.text, p.power?.no),
    );
  }

  Widget _part(String text) =>
      Text(text, style: lifeText(AppText.title, weight: FontWeight.w800, color: LifeColors.lav));

  Widget _habitRow(Habit h) => _tickRow(
    on: _pitch.picks.contains(h.proof.text),
    icon: h.proof.icon,
    label: h.title,
    extra: TimesDots(done: h.done, total: h.total),
    onTap: () => _toggle(h.proof.text, h.proof.power?.no),
  );

  Widget _cardRow(HeartNote c) => _tickRow(
    on: _pitch.cards.contains(c.id),
    icon: 'praise_card',
    label: '“${c.message}”',
    note: '${c.author}가 써 준 카드',
    onTap: () => _toggleCard(c),
  );

  Widget _tickRow({
    required bool on,
    required String icon,
    required String label,
    String? note,
    Widget? extra,
    required VoidCallback onTap,
  }) => Semantics(
    checked: on,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            PixelIcon(icon, size: PixelSize.sm),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.title, weight: FontWeight.w700),
                  ),
                  if (note != null)
                    Text(note, style: lifeText(AppText.label, color: LifeColors.sub)),
                  ?extra,
                ],
              ),
            ),
            const SizedBox(width: AppGap.sm),
            TickMark(on),
          ],
        ),
      ),
    ),
  );

  Widget _group(HeartPower? power, List<Proof> list) {
    final name = power?.title ?? otherProofs;
    final (tint, ink) = powerColors(power);
    final all = _open.contains(name) || list.length <= 5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LifeCard(
          color: tint,
          radius: AppRadius.md,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            children: [
              PixelIcon(power?.icon ?? 'day_record', size: PixelSize.sm),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: Text(
                  name,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w900, color: ink),
                ),
              ),
            ],
          ),
        ),
        for (final p in all ? list : list.take(4)) _row(p, p.text),
        if (!all)
          PillButton(
            '${list.length - 4}개 더 보기',
            small: true,
            dark: false,
            onPressed: () => setState(() => _open.add(name)),
          ),
      ],
    );
  }

  // ---- 2 자랑 다듬기 ----

  List<Widget> _polish() => [
    _head('어떻게 했는지 한 줄씩 덧붙여 봐'),
    if (_pitch.picks.isEmpty)
      const FoxNote(FoxFace.thinking, '아직 고른 자랑이 없어', body: '‘1 돌아보기’에서 먼저 골라 봐.'),
    for (final p in _pitch.ordered)
      LifeCard(
        color: powerColors(_pitch.powerOf(p)).$1,
        onTap: _editing == p ? null : () => _edit(p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PixelIcon(_pitch.powerOf(p)?.icon ?? 'day_record', size: PixelSize.md),
                const SizedBox(width: AppGap.cozy),
                Expanded(
                  child: Text(p, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: '자랑에서 빼기',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _toggle(p, null),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            if (_editing == p) ...[
              const SizedBox(height: AppGap.sm),
              TextField(
                key: const Key('why'),
                controller: _why,
                minLines: 2,
                maxLines: 4,
                maxLength: 120,
                style: lifeText(AppText.titleLg, height: 1.5),
                decoration: const InputDecoration(
                  hintText: '어떻게 했어? 왜 뿌듯해?',
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: AppGap.sm),
              StarterChips(
                const ['처음에는 …', '어려웠지만 …', '하고 나니까 …'],
                controller: _why,
                color: Colors.white,
              ),
            ] else
              Text(
                _pitch.why[p] ?? '눌러서 한 줄 쓰기 ›',
                style: lifeText(AppText.title, color: LifeColors.sub, height: 1.5),
              ),
          ],
        ),
      ),
  ];

  // ---- 3 발표하기 ----

  List<Widget> _speak(WeekFacts facts) => [
    Text('하고 싶은 말', style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
    TextField(
      controller: _say,
      minLines: 2,
      maxLines: 5,
      maxLength: 200,
      style: lifeText(AppText.titleLg, height: 1.5),
      decoration: const InputDecoration(hintText: '이번 주의 나는 어땠어?', counterText: ''),
    ),
    StarterChips(
      const ['제일 뿌듯했던 건 …', '지난주보다 자란 건 …', '다음 주에는 …'],
      controller: _say,
      color: LifeColors.heartBgTop,
    ),
    if (facts.cards.isNotEmpty) ...[
      Text('같이 보여 줄 칭찬 카드', style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
      Column(children: [for (final c in facts.cards) _cardRow(c)]),
    ],
    FamilyAnswer(childId: widget.childId, monday: _monday),
  ];
}

/// '6번 중 5번'을 동그라미로. 한 만큼 채운다.
class TimesDots extends StatelessWidget {
  const TimesDots({super.key, required this.done, required this.total, this.big = false});
  final int done, total;
  final bool big;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < total; i++)
        Padding(
          padding: EdgeInsets.only(right: big ? AppGap.sm : AppGap.xs),
          child: Icon(
            i < done ? Icons.circle : Icons.circle_outlined,
            size: big ? 24 : 11,
            color: i < done ? LifeColors.fire : LifeColors.line,
          ),
        ),
      if (!big) ...[
        const SizedBox(width: AppGap.xs),
        Text(
          '$total번 중 $done번',
          style: lifeText(AppText.body, weight: FontWeight.w700, color: LifeColors.sub),
        ),
      ],
    ],
  );
}

/// 한 주를 숫자 네 개로
class PitchNumbers extends StatelessWidget {
  const PitchNumbers(this.facts, {super.key});
  final WeekFacts facts;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, (n, label)) in [
        (facts.done, '한 할 일'),
        (facts.dids, '찾아서 한 일'),
        (facts.stories, '남긴 이야기'),
        (facts.cards.length, '칭찬 카드'),
      ].indexed) ...[
        if (i > 0) const SizedBox(width: AppGap.sm),
        Expanded(
          child: LifeCard(
            color: LifeColors.heartBgTop,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Column(
              children: [
                Text('$n', style: lifeText(AppText.numLg, weight: FontWeight.w900, height: 1.2)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: lifeText(AppText.label, color: LifeColors.sub)),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

/// 발표 화면. 회의 때 가족에게 보여 주며 한 장씩 넘긴다. 아래에 읽어도 되는 말이 나온다.
class PitchShowPage extends ConsumerStatefulWidget {
  const PitchShowPage({super.key, required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  @override
  ConsumerState<PitchShowPage> createState() => _PitchShowPageState();
}

/// 발표 한 장: 크게 보일 것과 읽을 말
typedef Slide = ({List<Widget> body, String say});

class _PitchShowPageState extends ConsumerState<PitchShowPage> {
  final _pages = PageController();
  int _at = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int step) => _pages.animateToPage(
    _at + step,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  List<Slide> _slides(
    WeekFacts facts,
    WeekFacts? before,
    WeekPitch pitch,
    WeekReport? report,
    bool isChild,
  ) {
    final monday = widget.monday;
    final end = DateTime(monday.year, monday.month, monday.day + 6);
    final more = facts.done - (before?.done ?? facts.done);
    final top = facts.topPower;
    const nth = ['첫', '두', '세', '네', '다섯', '여섯', '일곱'];
    final big = lifeText(AppText.numXl, weight: FontWeight.w900, height: 1.4);
    final picks = pitch.ordered;
    final cards = pickedCards(ref, widget.childId, pitch);
    return [
      (
        body: [
          const Center(child: Fox(FoxFace.cheer, size: 150)),
          Text(
            '${monday.month}월 ${monday.day}일 ~ ${end.month}월 ${end.day}일',
            textAlign: TextAlign.center,
            style: lifeText(AppText.titleLg, color: LifeColors.sub),
          ),
          Text('나, 이만큼 했어!', textAlign: TextAlign.center, style: big),
          PitchNumbers(facts),
        ],
        say: [
          '이번 주 제 이야기를 발표할게요.',
          if (facts.done > 0) '할 일을 ${facts.done}번 했어요.',
          if (more > 0 && before!.done > 0) '지난주보다 $more번 더 했어요!',
          if (top != null) '가장 많이 쓴 힘은 ‘${top.power.label}’이에요.',
        ].join(' '),
      ),
      if (report != null)
        (body: [ReportCard(report)], say: 'AI와 함께 쓴 한 주 보고서예요. ${report.headline}'),
      for (final (i, p) in picks.indexed)
        (
          body: [
            LifeCard(
              color: powerColors(pitch.powerOf(p)).$1,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Text(
                    '자랑 ${i + 1}',
                    style: lifeText(
                      AppText.titleLg,
                      weight: FontWeight.w900,
                      color: powerColors(pitch.powerOf(p)).$2,
                    ),
                  ),
                  const SizedBox(height: AppGap.lg),
                  PixelIcon(pitch.powerOf(p)?.icon ?? 'day_record', size: 96),
                  const SizedBox(height: AppGap.lg),
                  Text(keepWords(p), semanticsLabel: p, textAlign: TextAlign.center, style: big),
                  if (timesOf(p) case final t?) ...[
                    const SizedBox(height: AppGap.sm),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TimesDots(done: t.done, total: t.total, big: true),
                    ),
                  ],
                  if (pitch.powerOf(p) case final power?) ...[
                    const SizedBox(height: AppGap.sm),
                    PowerTag(power.no),
                  ],
                  if (pitch.why[p] case final why?) ...[
                    const SizedBox(height: AppGap.lg),
                    Text(
                      '“$why”',
                      textAlign: TextAlign.center,
                      style: lifeText(AppText.numSm, weight: FontWeight.w700, height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
          ],
          say: ['${nth[i]} 번째 자랑은 “$p”입니다.', ?pitch.why[p]].join(' '),
        ),
      if (cards.isNotEmpty)
        (
          body: [
            Text('이런 칭찬도 받았어요', textAlign: TextAlign.center, style: big),
            GotCards(cards),
          ],
          say: '이번 주에 받은 칭찬 카드예요. ${{for (final c in cards) c.author}.join(', ')}, 고맙습니다!',
        ),
      if (pitch.say.isNotEmpty)
        (
          body: [
            const Center(child: Fox(FoxFace.encourage, size: 130)),
            LifeCard(
              color: LifeColors.warm,
              padding: const EdgeInsets.all(AppGap.xl),
              child: Text('“${pitch.say}”', textAlign: TextAlign.center, style: big),
            ),
          ],
          say: pitch.say,
        ),
      (
        body: [
          const Center(child: Fox(FoxFace.normal, size: 130)),
          Text('이제 엄마 아빠 차례!', textAlign: TextAlign.center, style: big),
          FamilyAnswer(
            childId: widget.childId,
            monday: monday,
            empty: isChild
                ? '엄마 아빠가 앱에서 한마디를 남기면 여기에 나와.'
                : '가족회의 화면에서 한마디를 남기면 여기에 나와요.',
          ),
        ],
        say: '들어 주셔서 고맙습니다! 엄마 아빠는 어떻게 들으셨어요?',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final PitchShowPage(:childId, :monday) = widget;
    final facts = WeekFacts.watch(ref, childId, monday);
    final before = WeekFacts.watch(
      ref,
      childId,
      DateTime(monday.year, monday.month, monday.day - 7),
    );
    final key = (childId: childId, monday: monday);
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final title = isChild ? '나의 한 주 발표' : '한 주 발표 같이 보기';
    if (facts == null) return HeartSubPage(title: title, child: const SizedBox.shrink());
    final pitch = (ref.watch(pitchProvider(key)) ?? const WeekPitch()).renew(facts.texts);
    final slides = _slides(facts, before, pitch, ref.watch(weekReportProvider(key)), isChild);
    return HeartSubPage(
      title: title,
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _at = i),
              children: [
                for (final s in slides)
                  LayoutBuilder(
                    builder: (_, box) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight - 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppGap.lg,
                          children: s.body,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: LifeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isChild ? '이렇게 말해 봐' : '아이가 할 말',
                    style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
                  ),
                  Text(
                    slides[_at.clamp(0, slides.length - 1)].say,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.titleLg, weight: FontWeight.w700, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: '앞 장',
                onPressed: _at == 0 ? null : () => _go(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_at + 1} / ${slides.length}',
                style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
              ),
              IconButton(
                tooltip: '다음 장',
                onPressed: _at >= slides.length - 1 ? null : () => _go(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 아이가 발표에서 보여 주려고 고른 칭찬 카드
List<HeartNote> pickedCards(WidgetRef ref, String childId, WeekPitch pitch) => [
  for (final c in ref.watch(praiseCardsProvider(childId)))
    if (pitch.cards.contains(c.id)) c,
];

/// 받은 칭찬: 누가 써 준 말인지 늘 함께 보인다(아이의 자랑과 헷갈리지 않게).
class GotCards extends StatelessWidget {
  const GotCards(this.cards, {super.key});
  final List<HeartNote> cards;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, c) in cards.indexed) ...[
        if (i > 0) const SizedBox(height: AppGap.sm),
        LifeCard(
          color: LifeColors.warm,
          child: Row(
            children: [
              TalkFace(childId: c.childId, who: c.author),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c.author}가 해 준 말',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                    Text(
                      '“${c.message}”',
                      style: lifeText(AppText.titleLg, weight: FontWeight.w700, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// 발표를 들은 엄마·아빠의 한마디와 주말 선물. 아직 없으면 [empty](없으면 아무것도 없다).
class FamilyAnswer extends ConsumerWidget {
  const FamilyAnswer({super.key, required this.childId, required this.monday, this.empty});
  final String childId;
  final DateTime monday;
  final String? empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (childId: childId, monday: monday);
    final notes = ref.watch(feedbackProvider(key));
    final gift = ref.watch(weekendGiftProvider(key));
    if (notes.isEmpty && gift == null) {
      return empty == null
          ? const SizedBox.shrink()
          : Text(
              empty!,
              textAlign: TextAlign.center,
              style: lifeText(AppText.bodyLg, color: LifeColors.sub, height: 1.5),
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final n in notes) ...[
          LifeCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TalkFace(childId: childId, who: n.author),
                const SizedBox(width: AppGap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${n.author}의 한마디',
                        style: lifeText(
                          AppText.label,
                          weight: FontWeight.w800,
                          color: LifeColors.lav,
                        ),
                      ),
                      Text(
                        n.message,
                        style: lifeText(AppText.titleLg, weight: FontWeight.w700, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
        ],
        if (gift != null)
          LifeCard(
            color: LifeColors.warm,
            child: Row(
              children: [
                const PixelIcon('wish_gift', size: PixelSize.lg),
                const SizedBox(width: AppGap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '주말 선물 · ${gift.author}',
                        style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                      ),
                      Text(
                        gift.items.join(', '),
                        style: lifeText(AppText.heading, weight: FontWeight.w900, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 고른 자랑과 하고 싶은 말(발표 화면과 부모 가족회의 화면이 같이 쓴다)
class PitchPicks extends StatelessWidget {
  const PitchPicks(this.pitch, {super.key});
  final WeekPitch pitch;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, p) in pitch.ordered.indexed) ...[
        if (i > 0) const SizedBox(height: AppGap.sm),
        LifeCard(
          color: powerColors(pitch.powerOf(p)).$1,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              PixelIcon(pitch.powerOf(p)?.icon ?? 'praise_card', size: PixelSize.lg),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pitch.powerOf(p)?.title ?? otherProofs,
                      style: lifeText(
                        AppText.body,
                        weight: FontWeight.w800,
                        color: powerColors(pitch.powerOf(p)).$2,
                      ),
                    ),
                    Text(p, style: lifeText(AppText.heading, weight: FontWeight.w800, height: 1.4)),
                    if (pitch.why[p] case final why?)
                      Text('“$why”', style: lifeText(AppText.title, height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
      if (pitch.say.isNotEmpty) ...[
        const SizedBox(height: AppGap.sm),
        LifeCard(
          color: LifeColors.heartBgTop,
          child: Text(
            '“${pitch.say}”',
            style: lifeText(AppText.titleLg, weight: FontWeight.w700, height: 1.5),
          ),
        ),
      ],
    ],
  );
}
