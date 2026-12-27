import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/heart_prompts.dart';
import '../../demo.dart';
import '../../practice.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/english_buddy.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';
import 'key_share.dart';
import 'story_screen.dart';

/// 영어 일기 화면의 입구. 꺼져 있으면 부모 폰에 켜 달라고 부탁한다.
class BuddyEntry extends ConsumerWidget {
  const BuddyEntry({super.key, required this.childId});
  final String childId;

  void _start(BuildContext context) => Navigator.of(
    context,
  ).pushReplacement(MaterialPageRoute<void>(builder: (_) => BuddyPage(childId: childId)));

  /// 암호는 묻지 않는다. 이 폰에 인증키가 없으면 엄마 아빠 폰에 켜 달라고 부탁한다.
  Future<void> _open(BuildContext context, WidgetRef ref) async {
    if (ref.read(buddyOnProvider)) return _start(context);
    if (!ref.read(settingsProvider).isChild) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => BuddySettingsPage(childId: childId)),
      );
      return;
    }
    final ok = await heartTry(
      context,
      () => ref.read(keyShareProvider).ask(childId, by: editorName(ref)),
    );
    if (!ok || !context.mounted) return;
    await showHeartSheet(context, KeyAskSheet(childId: childId, onStart: () => _start(context)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(buddyOnProvider);
    final asked = ref.watch(keyAskProvider(childId));
    return LifeCard(
      color: LifeColors.lav,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: () => _open(context, ref),
      child: Row(
        children: [
          const Fox(FoxFace.encourage, size: 60, always: true),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI 친구랑 이야기하며 쓰기',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w900, color: Colors.white),
                ),
                Text(
                  on
                      ? '영어로 써 보면 고칠 곳을 알려 줘'
                      : asked == null
                      ? '눌러서 엄마 아빠에게 켜 달라고 하자'
                      : '엄마 아빠를 기다리는 중이야',
                  style: lifeText(AppText.body, weight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }
}

/// AI 친구와 이야기하며 영어 일기 쓰기
class BuddyPage extends ConsumerStatefulWidget {
  const BuddyPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<BuddyPage> createState() => _BuddyPageState();
}

class _BuddyPageState extends ConsumerState<BuddyPage> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final _started = DateTime.now();
  late final (String, String) _opening = pickOfDay(buddyOpenings, ref.read(todayProvider));
  late final _lines = <ChatLine>[ChatLine(_opening.$1, ko: _opening.$2)];
  late int _level = _guessLevel();
  BuddyHelp _help = BuddyHelp.fix;
  Buddy? _buddy;
  String _diary = '';
  bool _done = false;
  bool _waiting = false;
  String? _error;

  int get _turns => _lines.where((l) => l.mine).length;

  /// 요즘 쓴 영어 일기 길이로 첫 단계를 고른다. 아이가 바꿀 수 있다.
  int _guessLevel() {
    final recent = ref
        .read(storiesProvider(widget.childId))
        .where((s) => s.kind == StoryKind.english)
        .take(5)
        .map((s) => englishWords(s.text))
        .toList();
    if (recent.isEmpty) return 0;
    final mean = recent.fold(0, (a, b) => a + b) / recent.length;
    return mean < 8
        ? 0
        : mean < 20
        ? 1
        : 2;
  }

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

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _waiting) return;
    // 전에 배운 문장 세 개를 넘겨 다시 써 보게 한다.
    _buddy ??= ref.read(buddyMakerProvider)(
      level: _level,
      opening: _opening.$1,
      learned: ref
          .read(buddyChatsProvider(widget.childId))
          .expand((n) => ChatLine.decode(n.message).reversed)
          .map((l) => l.better)
          .where((b) => b.isNotEmpty)
          .take(3)
          .toList(),
      help: _help,
    );
    setState(() {
      _lines.add(ChatLine(text, mine: true));
      _text.clear();
      _waiting = true;
      _error = null;
    });
    _toEnd();
    try {
      final r = await _buddy!.send(text);
      _lines
        ..[_lines.length - 1] = ChatLine(text, mine: true, better: r.better, tip: r.tip, more: r.more)
        ..add(ChatLine(r.say, ko: r.ko));
      _diary = r.diary;
      _done = _done || r.done;
      // 일기로 끝내지 않아도 부모가 볼 수 있게 주고받을 때마다 남긴다.
      await ref
          .read(heartServiceProvider)
          .saveChat(widget.childId, _started, ChatLine.encode(_lines), by: editorName(ref));
    } on BuddyError catch (e) {
      _lines.removeLast();
      if (mounted) {
        _error = e.message;
        // 엄마 아빠가 인증키를 바꿨으면 새로 받아 온다. 전에 허락한 폰이면 저절로 온다.
        if (e.badKey && ref.read(settingsProvider).isChild) {
          _buddy = null; // 다음 말은 새 인증키로 보낸다
          _error = 'AI를 다시 연결하고 있어. 조금 뒤에 다시 보내 줘.';
          ref
              .read(keyShareProvider)
              .ask(widget.childId, by: editorName(ref))
              .catchError((Object _) {});
        }
        _text.text = text; // 다시 쓰지 않게 돌려준다
      }
    }
    if (!mounted) return;
    setState(() => _waiting = false);
    _toEnd();
  }

  /// 문장을 시작하는 말을 넣어 준다. 끝에 붙이고, 낱말 묻기는 따옴표 사이에서 쓰게 한다.
  void _put(String words) {
    final old = _text.text.trimRight();
    final text = old.isEmpty ? words : '$old ${words == 'because ' ? words : words.trimLeft()}';
    final quote = text.lastIndexOf('""');
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: quote < 0 ? text.length : quote + 1),
    );
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    MediaQuery.disableAnimationsOf(context)
        ? _scroll.jumpTo(end)
        : _scroll.animateTo(
            end,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          );
  });

  void _finish() => Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => StoryPage(childId: widget.childId, kind: StoryKind.english, draft: _diary),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final use = ref.watch(buddyUseProvider);
    final left = use.leftToday;
    final canFinish = _diary.isNotEmpty && (_done || _turns >= 3 || left <= 0) && !_waiting;
    return HeartSubPage(
      title: 'AI 친구와 영어 일기',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: BuddyMeter(use)),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  children: [
                    LifeCard(
                      color: LifeColors.warm,
                      child: Text(
                        '나는 사람이 아니라 AI야. 영어로 써 봐, 틀려도 괜찮아! 모르는 낱말만 한국어로 써도 돼.\n'
                        '이름, 학교, 주소, 전화번호는 쓰지 말자. 이 대화는 엄마 아빠도 볼 수 있어.'
                        '${kDemo || ref.watch(practiceProvider) != null ? '\n(체험이라 정해진 대답만 해.)' : ''}',
                        style: lifeText(AppText.body, height: 1.5, color: warmInk),
                      ),
                    ),
                    const SizedBox(height: AppGap.md),
                    if (_turns == 0) ...[
                      Text('어떻게 말해 볼까?', style: lifeText(AppText.body, weight: FontWeight.w800)),
                      const SizedBox(height: AppGap.xs),
                      HeartTabs(
                        labels: buddyLevels,
                        value: _level,
                        onChanged: (i) => setState(() => _level = i),
                      ),
                      const SizedBox(height: AppGap.md),
                      Text('틀린 곳은 어떻게 할까?', style: lifeText(AppText.body, weight: FontWeight.w800)),
                      const SizedBox(height: AppGap.xs),
                      HeartTabs(
                        labels: [for (final h in BuddyHelp.values) h.label],
                        value: _help.index,
                        onChanged: (i) => setState(() => _help = BuddyHelp.values[i]),
                      ),
                      const SizedBox(height: AppGap.md),
                    ],
                    for (final l in _lines) ChatBubble(l),
                    if (_waiting)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '친구가 생각하고 있어…',
                          style: lifeText(AppText.body, color: LifeColors.sub),
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          _error!,
                          style: lifeText(
                            AppText.body,
                            weight: FontWeight.w800,
                            color: LifeColors.over,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (canFinish)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: PillButton('이야기한 걸로 일기 만들기', onPressed: _finish),
                  ),
                ),
              if (left > 0) ...[
                if (mostlyKorean(_text.text))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Text(
                      '영어로 먼저 써 보자! 모르는 낱말만 한국어로 써도 돼.',
                      style: lifeText(
                        AppText.body,
                        weight: FontWeight.w800,
                        color: const Color(0xFF1F6B45),
                      ),
                    ),
                  ),
                _Starters(onTap: _put),
              ],
              BuddyInput(
                controller: _text,
                waiting: _waiting,
                onSend: _send,
                hint: '영어로 써 봐',
                alone: '일기는 혼자서도 쓸 수 있어!',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 첫 말을 꺼내기 어려울 때 누르는 말. 번역 대신 스스로 문장을 이어 쓰게 한다.
class _Starters extends StatelessWidget {
  const _Starters({required this.onTap});
  final ValueChanged<String> onTap;

  static const _words = [
    ('이 낱말 영어로?', 'How do you say "" in English?'),
    ('I went to …', 'I went to '),
    ('I played …', 'I played '),
    ('I ate …', 'I ate '),
    ('I was …', 'I was '),
    ('because …', 'because '),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
    child: Row(
      children: [
        for (final (label, words) in _words)
          Padding(
            padding: const EdgeInsets.only(right: AppGap.sm),
            child: LifeCard(
              radius: AppRadius.md,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => onTap(words),
              child: Text(label, style: lifeText(AppText.body, weight: FontWeight.w800)),
            ),
          ),
      ],
    ),
  );
}

/// 아래의 말하는 칸. 오늘 횟수를 다 쓰면 칸 대신 안내가 나온다. 쓰는 화면이 글자마다 다시 그려 준다.
class BuddyInput extends ConsumerWidget {
  const BuddyInput({
    super.key,
    required this.controller,
    required this.waiting,
    required this.onSend,
    required this.hint,
    required this.alone,
  });
  final TextEditingController controller;
  final bool waiting;
  final VoidCallback onSend;
  final String hint;

  /// 이번 달 토큰을 다 썼을 때 덧붙이는 말
  final String alone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final use = ref.watch(buddyUseProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: use.leftToday <= 0
          ? Column(
              children: [
                Text(
                  use.leftTokens == 0
                      ? '이번 달 토큰을 다 썼어. $alone'
                      : use.canAddMore
                      ? '오늘 하기로 한 만큼 다 했어!'
                      : '오늘은 여기까지! 내일 또 이야기하자.',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                ),
                if (use.canAddMore) ...[
                  const SizedBox(height: AppGap.sm),
                  PillButton('횟수 바꾸기', dark: false, onPressed: () => showBuddyUse(context)),
                ],
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 300,
                    textCapitalization: TextCapitalization.sentences,
                    style: lifeText(AppText.titleLg),
                    decoration: InputDecoration(
                      hintText: hint,
                      counterText: '',
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppGap.sm),
                IconButton.filled(
                  tooltip: '보내기',
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  style: IconButton.styleFrom(backgroundColor: LifeColors.ink),
                  onPressed: waiting || controller.text.trim().isEmpty ? null : onSend,
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
            ),
    );
  }
}

String _comma(int n) => '$n'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

/// 오늘 남은 횟수와 이번 달 남은 토큰. 누르면 아이가 오늘 횟수를 고친다.
class BuddyMeter extends StatelessWidget {
  const BuddyMeter(this.use, {super.key});
  final BuddyUse use;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    onTap: () => showBuddyUse(context),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                use.free ? '오늘 ${use.today}번 이야기했어' : '오늘 ${use.leftToday}번 남았어',
                style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
              ),
            ),
            Text(
              '이번 달 토큰 ${(use.leftShare * 100).ceil()}%',
              style: lifeText(AppText.body, color: LifeColors.sub),
            ),
            const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
          ],
        ),
        const SizedBox(height: AppGap.snug),
        LifeBar(use.leftShare, color: LifeColors.lav),
      ],
    ),
  );
}

Future<void> showBuddyUse(BuildContext context) => showHeartSheet(context, const _BuddyUseSheet());

class _BuddyUseSheet extends ConsumerWidget {
  const _BuddyUseSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final use = ref.watch(buddyUseProvider);
    final set = ref.read(buddyUseProvider.notifier).setGoal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('오늘 몇 번 이야기할까?', style: lifeText(AppText.heading, weight: FontWeight.w900)),
          const SizedBox(height: AppGap.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: '줄이기',
                onPressed: use.free
                    ? () => set(20)
                    : use.limit > max(1, use.today)
                    ? () => set(use.limit - 1)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 110,
                child: Text(
                  use.free ? '마음껏' : '${use.limit}번',
                  textAlign: TextAlign.center,
                  style: lifeText(AppText.numXl, weight: FontWeight.w900),
                ),
              ),
              IconButton.filledTonal(
                tooltip: '늘리기',
                onPressed: use.limit < use.dailyMax
                    ? () => set(use.limit >= 20 ? use.dailyMax : use.limit + 1)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Text(
            use.dailyMax >= buddyFree
                ? '오늘 ${use.today}번 했어'
                : '오늘 ${use.today}번 했어 · 하루에 ${use.dailyMax}번까지 할 수 있어',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
          const SizedBox(height: AppGap.xl),
          SectionTitle('이번 달 남은 토큰', trailing: Text('${(use.leftShare * 100).ceil()}%')),
          const SizedBox(height: AppGap.sm),
          LifeBar(use.leftShare, color: LifeColors.lav, height: 12),
          const SizedBox(height: AppGap.sm),
          Text(
            '${_comma(use.leftTokens)}개 남았어. ${use.leftMonthTurns}번쯤 더 이야기할 수 있어.',
            style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            '토큰은 AI가 글을 읽고 쓸 때 드는 힘이야. 짧게 말하면 적게 들고, 다음 달 1일에 다시 채워져.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// 고친 문장의 낱말과, 아이가 쓴 글에 없던(바뀐) 낱말인지
List<(String, bool)> changedWords(String mine, String better) {
  String bare(String w) => w.toLowerCase().replaceAll(RegExp("[^a-z0-9']"), '');
  final had = [for (final w in mine.split(RegExp(r'\s+'))) bare(w)];
  return [for (final w in better.split(RegExp(r'\s+'))) (w, !had.remove(bare(w)))];
}

/// 말풍선. 친구 말은 뜻을 가려 두고 눌러서 본다. 아이 말에는 고친 문장이 따라온다.
class ChatBubble extends StatefulWidget {
  const ChatBubble(this.line, {super.key, this.open = false});
  final ChatLine line;

  /// 뜻을 처음부터 보여 줄지(부모가 볼 때)
  final bool open;

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  late bool _ko = widget.open;

  @override
  Widget build(BuildContext context) {
    final l = widget.line;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: l.mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: EdgeInsets.only(left: l.mine ? 48 : 0, right: l.mine ? 0 : 32),
              child: LifeCard(
                color: l.mine ? LifeColors.ink : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: l.ko.isEmpty ? null : () => setState(() => _ko = !_ko),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.text,
                      style: lifeText(
                        AppText.titleLg,
                        weight: FontWeight.w700,
                        height: 1.45,
                        color: l.mine ? Colors.white : LifeColors.ink,
                      ),
                    ),
                    if (l.ko.isNotEmpty)
                      Text(
                        _ko ? l.ko : '뜻 보기',
                        style: lifeText(
                          AppText.body,
                          weight: _ko ? FontWeight.w600 : FontWeight.w800,
                          height: 1.5,
                          color: _ko ? LifeColors.sub : LifeColors.lav,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (l.better.isNotEmpty || l.tip.isNotEmpty || l.more.isNotEmpty) ...[
            const SizedBox(height: AppGap.snug),
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: LifeCard(
                color: const Color(0xFFDBF3E2),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.better.isNotEmpty
                          ? '이렇게 쓰면 딱이야'
                          : l.tip.isNotEmpty
                          ? '힌트'
                          : '잘 썼어!',
                      style: lifeText(
                        AppText.label,
                        weight: FontWeight.w800,
                        color: const Color(0xFF1F6B45),
                      ),
                    ),
                    if (l.better.isNotEmpty)
                      Text.rich(
                        TextSpan(
                          children: [
                            for (final (w, changed) in changedWords(l.text, l.better))
                              TextSpan(
                                text: '$w ',
                                style: changed
                                    ? const TextStyle(
                                        color: Color(0xFF1F6B45),
                                        decoration: TextDecoration.underline,
                                      )
                                    : null,
                              ),
                          ],
                        ),
                        style: lifeText(AppText.titleLg, weight: FontWeight.w800, height: 1.45),
                      ),
                    if (l.tip.isNotEmpty) Text(l.tip, style: lifeText(AppText.body, height: 1.5)),
                    if (l.more.isNotEmpty) ...[
                      const SizedBox(height: AppGap.xs),
                      Text(
                        '더 멋지게: ${l.more}',
                        style: lifeText(AppText.body, weight: FontWeight.w700, height: 1.5),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- 부모 ----------------

/// 설정 > AI 영어 친구. 부모 폰에 인증키를 넣어 두면 아이 폰의 부탁을 받아 건넬 수 있다.
class BuddySettingsPage extends ConsumerStatefulWidget {
  const BuddySettingsPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<BuddySettingsPage> createState() => _BuddySettingsPageState();
}

class _BuddySettingsPageState extends ConsumerState<BuddySettingsPage> {
  final _key = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _key.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _turnOn() async {
    setState(() => _busy = true);
    try {
      await ClaudeBuddy.checkKey(_key.text.trim());
      await ref.read(buddyKeyProvider.notifier).save(_key.text);
      _key.clear();
      if (mounted) heartToast(context, '켰어요. 아이 폰에서도 부탁을 보내면 켤 수 있어요.');
    } on BuddyError catch (e) {
      if (mounted) heartToast(context, e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(buddyKeyProvider).valueOrNull != null;
    final chats = ref.watch(buddyChatsProvider(widget.childId));
    final use = ref.watch(buddyUseProvider);
    final plan = ref.read(buddyUseProvider.notifier);
    final sub = lifeText(AppText.body, color: LifeColors.sub, height: 1.5);
    return HeartSubPage(
      title: 'AI 영어 친구',
      child: HeartBody(
        children: [
          if (ref.watch(waitingKeyAskProvider(widget.childId)) != null)
            KeyAskCard(childId: widget.childId),
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(on ? '이 폰에서 켜져 있어요' : '꺼져 있어요'),
                const SizedBox(height: AppGap.sm),
                Text(
                  '아이가 먼저 영어로 쓰면 AI가 틀린 곳과 새로운 표현을 한 가지씩 알려 줘요. '
                  '모르는 낱말은 한국어로 섞어 써도 되지만, 한국어로만 쓰면 번역해 주지 않고 영어로 쓸 힌트를 줘요. '
                  '영어 일기가 아닌 이야기에는 대답하지 않아요.',
                  style: lifeText(AppText.bodyLg, height: 1.5),
                ),
              ],
            ),
          ),
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('하루에 몇 번까지'),
                const SizedBox(height: AppGap.sm),
                HeartTabs(
                  labels: [for (final n in buddyDailyChoices) n == buddyFree ? '마음껏' : '$n번'],
                  value: buddyDailyChoices.indexOf(use.dailyMax),
                  onChanged: (i) => plan.setPlan(daily: buddyDailyChoices[i]),
                ),
                const SizedBox(height: AppGap.lg),
                const SectionTitle('한 달에 쓸 토큰'),
                const SizedBox(height: AppGap.sm),
                HeartTabs(
                  labels: [for (final n in buddyMonthlyChoices) '${n ~/ 10000}만'],
                  value: buddyMonthlyChoices.indexOf(use.monthlyMax),
                  onChanged: (i) => plan.setPlan(monthly: buddyMonthlyChoices[i]),
                ),
                const SizedBox(height: AppGap.md),
                LifeBar(use.leftShare, color: LifeColors.lav, height: 10),
                const SizedBox(height: AppGap.snug),
                Text(
                  '이번 달 ${_comma(use.tokens)}개 쓰고 ${_comma(use.leftTokens)}개 남았어요. '
                  '오늘은 ${use.today}번 이야기했어요.',
                  style: lifeText(AppText.body, weight: FontWeight.w800, height: 1.5),
                ),
                Text(
                  '100만 토큰은 약 2달러예요. 아이는 이 안에서 오늘 횟수를 스스로 정해요. '
                  '이 폰에서 센 어림값이라 실제 남은 요금은 Claude Console에서 확인해 주세요.',
                  style: sub,
                ),
              ],
            ),
          ),
          if (on)
            PillButton(
              '끄고 인증키 지우기',
              dark: false,
              onPressed: () => ref.read(buddyKeyProvider.notifier).clear(),
            )
          else ...[
            TextField(
              controller: _key,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Claude API 인증키',
                hintText: 'sk-ant-…',
                fillColor: Colors.white,
              ),
            ),
            PillButton(
              _busy ? '확인하는 중…' : '확인하고 켜기',
              onPressed: _busy || _key.text.trim().isEmpty ? null : _turnOn,
            ),
          ],
          LifeCard(
            color: LifeColors.warm,
            child: Text(
              '· 인증키는 이 폰에 저장돼요. 아이 폰에서 영어 일기의 AI 친구를 누르면 부탁이 오고, 숫자가 같은지 보고 보내면 아이 폰에서도 켜져요. 한 번 보낸 아이 폰은 다음부터 묻지 않아요.\n'
              '· 위에서 정한 횟수와 토큰도 함께 전해져요. 나중에 바꿀 때는 아이 폰의 부모 모드에서 바꿔요.\n'
              '· 아이가 쓴 글이 AI 회사(Anthropic)로 보내져요. 이름은 보내지 않아요.\n'
              '· 쓴 만큼 요금이 나와요. Claude Console에서 한 달 한도를 꼭 정해 두세요.\n'
              '· AI는 틀릴 수 있어요. 아래에서 대화를 가끔 살펴봐 주세요.',
              style: lifeText(AppText.body, height: 1.6, color: warmInk),
            ),
          ),
          SectionTitle('나눈 대화 ${chats.length}개'),
          if (chats.isEmpty) Text('아직 나눈 대화가 없어요.', style: sub),
          if (chats.isNotEmpty)
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Column(
                children: [
                  for (final n in chats.take(60))
                    InkWell(
                      onTap: () => showChat(context, n),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dayLabel(n.date),
                                style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                              ),
                            ),
                            if (ChatLine.decode(n.message).any((l) => l.text == buddyWorryLine))
                              Text(
                                '꼭 읽어 주세요  ',
                                style: lifeText(
                                  AppText.body,
                                  weight: FontWeight.w800,
                                  color: LifeColors.over,
                                ),
                              ),
                            Text(
                              '${ChatLine.decode(n.message).where((l) => l.mine).length}번 말함',
                              style: sub,
                            ),
                            const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showChat(BuildContext context, HeartNote note) => showHeartSheet(
  context,
  ColoredBox(
    color: Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'AI 친구와 나눈 대화 · ${dayLabel(note.date)}',
          style: lifeText(AppText.titleLg, weight: FontWeight.w800),
        ),
        const SizedBox(height: AppGap.md),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          decoration: BoxDecoration(
            color: LifeColors.heartBgTop,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final l in ChatLine.decode(note.message)) ChatBubble(l, open: true)],
          ),
        ),
      ],
    ),
  ),
);
