import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../demo.dart';
import '../../practice.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/english_buddy.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'buddy_screen.dart';
import 'heart_widgets.dart';
import 'week_pitch.dart';

// AI의 한 주 정리. 금요일 저녁 6시부터 볼 수 있다. AI는 기록을 모아 정리하고 생각할 질문만 건넨다.
// 무엇을 자랑할지 고르고 할 말을 쓰는 것은 아이가 한다. 여기서 발표 내용을 채워 주지 않는다.

/// AI에게 보낼 한 주 기록. 했거나 적어 둔 것만 담는다.
String weekRecord(WeekFacts facts, WeekFacts? before, WeekPitch pitch) {
  final last = {for (final h in before?.habits ?? const <Habit>[]) h.title: h};
  return [
    '날마다 하는 일:',
    for (final h in facts.habits)
      '- ${h.proof.text}'
          '${last[h.title] == null ? '' : ' (지난주 ${last[h.title]!.total}번 중 ${last[h.title]!.done}번)'}',
    '',
    '특별한 일:',
    for (final MapEntry(key: d, value: list) in facts.byDay.entries)
      for (final x in list) '- ${weekdayOf(d)}요일: ${x.label}',
    '',
    if (facts.cards.isNotEmpty) ...[
      '엄마 아빠에게 받은 칭찬 카드:',
      for (final c in facts.cards) '- ${c.message}',
      '',
    ],
    if (pitch.picks.isNotEmpty) ...[
      '아이가 이미 고른 자랑과 쓴 말:',
      for (final p in pitch.ordered) '- $p${pitch.why[p] == null ? '' : ': ${pitch.why[p]}'}',
    ],
  ].join('\n');
}

/// 한 주 정리의 입구. 금요일 저녁 전에는 언제 되는지 알려 준다.
class ReportEntry extends ConsumerWidget {
  const ReportEntry({super.key, required this.childId, required this.monday, required this.onOpen});
  final String childId;
  final DateTime monday;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final past = monday.isBefore(mondayOf(ref.watch(todayProvider)));
    final open = past || ref.watch(meetingTimeProvider);
    final report = ref.watch(weekReportProvider((childId: childId, monday: monday)));
    return LifeCard(
      color: LifeColors.lav,
      onTap: open ? onOpen : null,
      child: Row(
        children: [
          const PixelIcon('day_record', size: PixelSize.lg),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI가 정리한 이번 주',
                  style: lifeText(AppText.label, weight: FontWeight.w800, color: Colors.white),
                ),
                Text(
                  !open
                      ? '금요일 저녁 6시부터 볼 수 있어'
                      : report?.headline ?? '이번 주에 한 일을 모아서 보자',
                  style: lifeText(
                    AppText.titleLg,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (open) const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }
}

/// 한 주 정리 한 장(정리 화면, 발표 화면, 부모 가족회의 화면이 같이 쓴다).
/// [only]를 주면 고른 칸만 보여 준다.
class ReportCard extends StatelessWidget {
  const ReportCard(this.report, {super.key, this.only});
  final WeekReport report;
  final List<String>? only;

  static const icons = {
    '꾸준히 한 일': 'day_record',
    '특별했던 일': 'praise_card',
    '지난주보다 늘어난 일': 'act_made',
    '내가 더 넣은 것': 'act_mind',
  };

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.all(AppGap.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'AI가 모아 본 한 주',
          style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
        ),
        const SizedBox(height: AppGap.xs),
        Text(
          keepWords(report.headline),
          semanticsLabel: report.headline,
          style: lifeText(AppText.numSm, weight: FontWeight.w900, height: 1.4),
        ),
        for (final (title, text) in report.sections)
          if (only?.contains(title) ?? true) ...[
          const SizedBox(height: AppGap.lg),
          Row(
            children: [
              PixelIcon(icons[title]!, size: PixelSize.sm),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: Text(title, style: lifeText(AppText.title, weight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: AppGap.xs),
          Text(text, style: lifeText(AppText.titleLg, height: 1.5)),
        ],
      ],
    ),
  );
}

/// 답을 주지 않고 떠올리게 하는 질문들
class WonderCard extends StatelessWidget {
  const WonderCard(this.questions, {super.key});
  final List<String> questions;

  @override
  Widget build(BuildContext context) => LifeCard(
    color: LifeColors.heartBgTop,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppGap.sm,
      children: [
        Text(
          '생각해 보기',
          style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
        ),
        for (final q in questions)
          Text(
            keepWords(q),
            semanticsLabel: q,
            style: lifeText(AppText.titleLg, weight: FontWeight.w700, height: 1.4),
          ),
      ],
    ),
  );
}

/// 정리한 것을 읽고, 더 보고 싶은 것을 말한다. 고르기와 쓰기는 돌아가서 아이가 한다.
class WeekReportPage extends ConsumerStatefulWidget {
  const WeekReportPage({super.key, required this.childId, required this.monday});
  final String childId;
  final DateTime monday;

  @override
  ConsumerState<WeekReportPage> createState() => _WeekReportPageState();
}

class _WeekReportPageState extends ConsumerState<WeekReportPage> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _started = DateTime.now();
  final _lines = <ChatLine>[];
  bool _waiting = false, _began = false;
  String _reply = '';
  String? _error;

  ({String childId, DateTime monday}) get _key => (childId: widget.childId, monday: widget.monday);

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _write(WeekFacts facts, WeekFacts? before, {bool again = false}) async {
    if (_waiting || ref.read(buddyUseProvider).leftToday <= 0) return;
    final ask = again ? '' : _text.text.trim();
    final now = again ? null : ref.read(weekReportProvider(_key));
    setState(() {
      _waiting = true;
      _error = null;
    });
    try {
      final names = [for (final c in await ref.read(databaseProvider).allChildrenRaw()) c.name];
      if (!mounted) return;
      final service = ref.read(heartServiceProvider), by = editorName(ref);
      final pitch = (ref.read(pitchProvider(_key)) ?? const WeekPitch()).renew(facts.texts);
      final hidden = [for (final p in facts.proofs) hideNames(p.text, names)];
      final r = await ref
          .read(reporterProvider)
          .write(
            record: hideNames(weekRecord(facts, before, pitch), names),
            proofs: hidden,
            now: now,
            ask: hideNames(ask, names),
          );
      // 이름을 가려 보낸 글은 화면에 있는 글로 되돌린다.
      final report = r.report?.renamed({
        for (final (i, p) in facts.proofs.indexed) hidden[i]: p.text,
      });
      if (report != null) await service.saveReport(widget.childId, widget.monday, report, by: by);
      // 무슨 말을 주고받았는지 부모가 볼 수 있게 남긴다.
      if (ask.isNotEmpty) _lines.add(ChatLine(ask, mine: true));
      _lines.add(ChatLine([r.say, if (report != null) report.headline].join('\n')));
      await service.saveChat(widget.childId, _started, ChatLine.encode(_lines), by: by);
      _reply = r.say;
      if (mounted) _text.clear();
    } on BuddyError catch (e) {
      _error = e.message;
    }
    if (!mounted) return;
    setState(() => _waiting = false);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final facts = WeekFacts.watch(ref, widget.childId, widget.monday);
    final m = widget.monday;
    final before = WeekFacts.watch(ref, widget.childId, DateTime(m.year, m.month, m.day - 7));
    final report = ref.watch(weekReportProvider(_key));
    final use = ref.watch(buddyUseProvider);
    // 처음 열면 아이가 말하지 않아도 AI가 먼저 정리해 둔다.
    if (!_began && facts != null && before != null) {
      _began = true;
      if (report == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _write(facts, before);
        });
      }
    }
    final note = lifeText(AppText.body, height: 1.5, color: warmInk);
    return HeartSubPage(
      title: '한 주 정리',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  children: [
                    if (_waiting)
                      FoxNote(
                        FoxFace.thinking,
                        report == null ? '이번 주 기록을 모으고 있어…' : '네 말대로 다시 정리하고 있어…',
                        body: '조금만 기다려 줘.',
                      )
                    else if (_error != null)
                      LifeCard(
                        child: Text(
                          _error!,
                          style: lifeText(
                            AppText.title,
                            weight: FontWeight.w800,
                            color: LifeColors.over,
                          ),
                        ),
                      )
                    else if (_reply.isNotEmpty)
                      ChatBubble(ChatLine(_reply)),
                    if (report != null) ...[
                      const SizedBox(height: AppGap.sm),
                      ReportCard(report),
                      const SizedBox(height: AppGap.md),
                      if (report.wonder.isNotEmpty) ...[
                        WonderCard(report.wonder),
                        const SizedBox(height: AppGap.md),
                      ],
                      PillButton(
                        '이제 내가 골라 볼래',
                        onPressed: _waiting ? null : () => Navigator.of(context).pop(),
                      ),
                    ],
                    if (!_waiting && facts != null && use.leftToday > 0) ...[
                      const SizedBox(height: AppGap.sm),
                      PillButton(
                        report == null ? '이번 주 정리해 줘' : '지금 기록으로 다시 정리하기',
                        small: true,
                        dark: report == null,
                        onPressed: () => _write(facts, before, again: true),
                      ),
                    ],
                    const SizedBox(height: AppGap.md),
                    LifeCard(
                      color: LifeColors.warm,
                      child: Text(
                        'AI는 네 기록을 모아 주기만 해. 무엇을 보여 주고 뭐라고 말할지는 네가 정해.\n'
                        '틀린 게 있으면 고쳐 달라고 해. '
                        '이름, 학교, 주소, 전화번호는 쓰지 말자. 엄마 아빠도 볼 수 있어.'
                        '${kDemo || ref.watch(practiceProvider) != null ? '\n(체험이라 정해진 글만 나와.)' : ''}',
                        style: note,
                      ),
                    ),
                  ],
                ),
              ),
              if (report != null) ...[
                if (use.leftToday > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StarterChips(
                      const ['이것만 모아서 보여 줘: …', '지난주랑 견줘 줘 …', '이런 일도 있었어: …'],
                      controller: _text,
                    ),
                  ),
                BuddyInput(
                  controller: _text,
                  waiting: _waiting,
                  onSend: () => _write(facts!, before),
                  hint: '더 알고 싶은 게 있어?',
                  alone: '발표 준비는 혼자서도 할 수 있어!',
                ),
              ] else if (use.leftToday <= 0)
                BuddyInput(
                  controller: _text,
                  waiting: _waiting,
                  onSend: () {},
                  hint: '',
                  alone: '발표 준비는 혼자서도 할 수 있어!',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
