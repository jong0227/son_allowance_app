import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

// 가족회의 준비: 아이가 한 주 동안 한 일을 보고 자랑할 것을 골라 발표한다.
// 빠뜨린 일은 보여 주지 않는다(부모 가족회의 화면에서만). 여기서 하트를 약속하지도 않는다.

/// 자랑으로 고를 수 있는 것 하나
/// [praise]는 받은 칭찬 카드
typedef Proof = ({String text, String icon, HeartPower? power, bool praise});

/// 여섯 힘에 들지 않는 자랑을 모으는 칸
const otherProofs = '기타 자랑하기';

/// 한 주를 숫자와 자랑거리로 모은 것
class WeekFacts {
  WeekFacts._(this.done, this.dids, this.stories, this.praises, this.proofs, this.powers);
  final int done, dids, stories, praises;
  final List<Proof> proofs;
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
    final counts = <String, ({int n, int? power})>{};
    for (final d in days.values) {
      for (final t in d.tasks.where((t) => d.done.contains(t.id))) {
        counts[t.title] = (n: (counts[t.title]?.n ?? 0) + 1, power: t.power);
      }
    }
    final tasks = counts.entries.toList()..sort((a, b) => b.value.n.compareTo(a.value.n));
    final dids = <String, ({int n, int? power})>{};
    for (final n in week.where((n) => n.kind == 'did')) {
      dids[n.message] = (n: (dids[n.message]?.n ?? 0) + 1, power: n.power);
    }
    final praises = week.where((n) => n.kind == 'praise').toList();
    String icon(int? power, String other) => HeartPower.of(power)?.icon ?? other;
    String times(String text, int n) => n > 1 ? '$text $n번' : text;
    // 칭찬 카드를 맨 앞에 둔다. 같은 말은 한 번만.
    final proofs = <String, Proof>{};
    void add(String text, String icon, int? power, {bool praise = false}) => proofs.putIfAbsent(
      text,
      () => (text: text, icon: icon, power: HeartPower.of(power), praise: praise),
    );
    for (final n in praises) {
      add(n.message, icon(n.power, 'praise_card'), n.power, praise: true);
    }
    for (final MapEntry(:key, :value) in dids.entries) {
      add(times(key, value.n), icon(value.power, 'day_record'), value.power);
    }
    for (final e in tasks) {
      add('${e.key} ${e.value.n}번', taskIcon(e.key, power: e.value.power), e.value.power);
    }
    for (final s in stories) {
      add(_storyProof(s), icon(s.power, s.kind.icon), s.power);
    }
    return WeekFacts._(
      tasks.fold(0, (a, e) => a + e.value.n),
      dids.values.fold(0, (a, e) => a + e.n),
      stories.length,
      praises.length,
      proofs.values.toList(),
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

/// 회의에서 그대로 읽어도 되는 말
String pitchScript(WeekFacts now, WeekFacts? before, WeekPitch pitch) {
  final more = now.done - (before?.done ?? now.done);
  final top = now.topPower;
  const nth = ['첫', '두', '세', '네', '다섯', '여섯', '일곱'];
  return [
    '이번 회의에서 제 한 주를 발표할게요.',
    if (now.done > 0) '할 일을 ${now.done}번 했어요.',
    if (more > 0 && before!.done > 0) '지난번보다 $more번 더 했어요!',
    if (top != null) '가장 많이 쓴 힘은 ‘${top.power.label}’이고, ${top.count}번 썼어요.',
    for (final (i, p) in pitch.ordered.indexed)
      '${nth[i]} 번째, ${pitch.powerOf(p) == null ? '' : '‘${pitch.powerOf(p)!.label}’ '}자랑은 “$p”입니다.',
    if (pitch.say.isNotEmpty) pitch.say,
    '들어 주셔서 고맙습니다!',
  ].join('\n');
}

/// '내 기록' 맨 위의 입구
class PitchEntry extends ConsumerWidget {
  const PitchEntry({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monday = mondayOf(ref.watch(todayProvider));
    final n = ref.watch(pitchProvider((childId: childId, monday: monday)))?.picks.length ?? 0;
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
                  n == 0 ? '회의에서 말할 칭찬과 자랑을 골라 봐' : '말할 것 $n개를 골라 뒀어',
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

/// 자랑 고르기
class PitchPage extends ConsumerStatefulWidget {
  const PitchPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<PitchPage> createState() => _PitchPageState();
}

class _PitchPageState extends ConsumerState<PitchPage> {
  final _say = TextEditingController();
  final _own = TextEditingController();
  WeekPitch _pitch = const WeekPitch();
  WeekPitch _saved = const WeekPitch();
  bool _lastWeek = false;
  final _open = <String>{};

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
  }

  void _load() {
    _saved =
        ref.read(pitchProvider((childId: widget.childId, monday: _monday))) ?? const WeekPitch();
    _pitch = _saved;
    _say.text = _saved.say;
  }

  @override
  void dispose() {
    _say.dispose();
    _own.dispose();
    super.dispose();
  }

  WeekPitch get _now =>
      WeekPitch(say: _say.text.trim(), picks: _pitch.picks, powers: _pitch.powers);

  Future<void> _save() async {
    final pitch = _now;
    await ref
        .read(heartServiceProvider)
        .savePitch(widget.childId, _monday, pitch, by: editorName(ref));
    if (mounted) setState(() => _saved = pitch);
  }

  bool _toggle(String text, int? power) {
    final next = _pitch.toggle(text, power);
    if (next == null) {
      heartToast(context, pitchFull);
      return false;
    }
    setState(() => _pitch = next);
    return true;
  }

  void _addOwn() {
    final text = _own.text.trim();
    if (text.isEmpty || _pitch.picks.contains(text)) return;
    if (_toggle(text, null)) _own.clear();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(todayProvider);
    final monday = _monday;
    final facts = WeekFacts.watch(ref, widget.childId, monday);
    final proofs = facts?.proofs ?? const <Proof>[];
    final known = {for (final p in proofs) p.text};
    List<Proof> of(HeartPower? power) => [
      for (final p in proofs)
        if (p.power == power) p,
      // 직접 적었거나, 고른 뒤 기록이 바뀐 자랑도 다시 뺄 수 있게 남긴다.
      for (final t in facts == null ? const <String>[] : _pitch.picks)
        if (!known.contains(t) && _pitch.powerOf(t) == power)
          (text: t, icon: power?.icon ?? 'day_record', power: power, praise: false),
    ];
    final head = lifeText(AppText.titleLg, weight: FontWeight.w800);
    return HeartFormPage(
      title: '가족회의 준비',
      action: '발표 화면 보기',
      dirty: _now != _saved,
      onAction: facts == null
          ? null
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
          labels: const ['지난주', '이번 주'],
          value: _lastWeek ? 0 : 1,
          onChanged: (i) async {
            if (_now != _saved) await _save(); // 고르던 것을 잃지 않게
            if (!mounted) return;
            setState(() {
              _lastWeek = i == 0;
              _load();
            });
          },
        ),
        if (facts != null) PitchNumbers(facts),
        Row(
          children: [
            Expanded(child: Text('회의에서 말할 것을 골라 봐', style: head)),
            Text(
              '${_pitch.picks.length}/${WeekPitch.most}',
              style: lifeText(AppText.titleLg, weight: FontWeight.w900, color: LifeColors.lav),
            ),
          ],
        ),
        if (facts != null && facts.proofs.isEmpty)
          Text(
            '아직 기록이 없어. ‘오늘’ 화면에서 한 일을 적으면 여기에 모여.',
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
        for (final p in HeartPower.values)
          if (of(p) case final list when list.isNotEmpty) _group(p, list),
        _group(null, of(null)),
        Text('하고 싶은 말', style: head),
        TextField(
          controller: _say,
          minLines: 2,
          maxLines: 5,
          maxLength: 200,
          style: lifeText(AppText.titleLg, height: 1.5),
          decoration: const InputDecoration(hintText: '왜 칭찬받을 만한지 이야기해 봐', counterText: ''),
        ),
        StarterChips(
          const ['제일 뿌듯했던 건 …', '어려웠지만 …', '다음 주에는 …'],
          controller: _say,
          color: LifeColors.heartBgTop,
        ),
      ],
    );
  }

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
              PixelIcon(power?.icon ?? 'praise_card', size: PixelSize.sm),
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
        const SizedBox(height: AppGap.xs),
        for (final p in all ? list : list.take(4))
          Semantics(
            checked: _pitch.picks.contains(p.text),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => _toggle(p.text, p.power?.no),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    PixelIcon(p.praise ? 'praise_card' : p.icon, size: PixelSize.sm),
                    const SizedBox(width: AppGap.cozy),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (p.praise)
                            Text(
                              '받은 칭찬 카드',
                              style: lifeText(
                                AppText.caption,
                                weight: FontWeight.w800,
                                color: LifeColors.lav,
                              ),
                            ),
                          Text(
                            p.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: lifeText(AppText.title, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppGap.sm),
                    TickMark(_pitch.picks.contains(p.text)),
                  ],
                ),
              ),
            ),
          ),
        if (!all)
          PillButton(
            '${list.length - 4}개 더 보기',
            small: true,
            dark: false,
            onPressed: () => setState(() => _open.add(name)),
          ),
        if (power == null)
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('ownProof'),
                  controller: _own,
                  maxLength: 60,
                  onSubmitted: (_) => _addOwn(),
                  style: lifeText(AppText.title),
                  decoration: const InputDecoration(
                    hintText: '여기 없는 자랑을 적어 봐',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: AppGap.sm),
              PillButton('넣기', small: true, onPressed: _own.text.trim().isEmpty ? null : _addOwn),
            ],
          ),
      ],
    );
  }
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
        (facts.praises, '칭찬 카드'),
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

/// 발표 화면. 회의 때 가족에게 보여 주며 읽는다.
class PitchShowPage extends ConsumerWidget {
  const PitchShowPage({super.key, required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = WeekFacts.watch(ref, childId, monday);
    final before = WeekFacts.watch(
      ref,
      childId,
      DateTime(monday.year, monday.month, monday.day - 7),
    );
    final pitch = ref.watch(pitchProvider((childId: childId, monday: monday))) ?? const WeekPitch();
    final end = DateTime(monday.year, monday.month, monday.day + 6);
    return HeartSubPage(
      title: '나의 한 주 발표',
      child: facts == null
          ? const SizedBox.shrink()
          : HeartBody(
              children: [
                Row(
                  children: [
                    const Fox(FoxFace.cheer, size: 84),
                    const SizedBox(width: AppGap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${monday.month}월 ${monday.day}일 ~ ${end.month}월 ${end.day}일',
                            style: lifeText(AppText.body, color: LifeColors.sub),
                          ),
                          Text(
                            '나, 이만큼 했어!',
                            style: lifeText(AppText.numLg, weight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                PitchNumbers(facts),
                PitchPicks(pitch),
                LifeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle('이렇게 말해 봐'),
                      const SizedBox(height: AppGap.sm),
                      Text(
                        pitchScript(facts, before, pitch),
                        style: lifeText(AppText.titleLg, height: 1.7),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
                    Text(
                      p,
                      style: lifeText(AppText.heading, weight: FontWeight.w800, height: 1.4),
                    ),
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
