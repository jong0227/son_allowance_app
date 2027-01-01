import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import '../../widgets/photos.dart';
import 'heart_widgets.dart';
import 'shop_screen.dart';
import 'story_talk.dart';

// 물어보고 답을 받는 두 가지.
// - 소원 물어보기: 아이가 가게에 없는 소원을 묻고, 엄마·아빠가 가게에 넣거나 답을 한다.
//   넣어 준다고 약속하지 않는다. 하트 수는 부모가 정한다.
// - 앱에 바라는 점: 가족 누구나 자기 폰에서 적고 댓글을 단다. 부모가 '해결 중'·'해결했어요'로 알려 주고,
//   한꺼번에 복사해 간다. 맨 위 Lifecraft 글씨를 두 번 눌러도 열린다.

String _day(DateTime d) => '${d.month}월 ${d.day}일';

// ---------------- 소원 물어보기 ----------------

/// 하트 가게의 입구. 새 답이 오면 알려 준다.
class WishAskEntry extends ConsumerWidget {
  const WishAskEntry({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fresh = ref.watch(newAnswersProvider(childId)).length;
    final waiting = ref.watch(waitingAsksProvider(childId)).length;
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: () => openHeartPage(context, WishAskPage(childId: childId)),
      child: Row(
        children: [
          const PixelIcon('wish_gift', size: PixelSize.md),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('원하는 소원 물어보기', style: lifeText(AppText.bodyLg, weight: FontWeight.w800)),
                Text(
                  fresh > 0
                      ? '답이 왔어! 눌러서 봐'
                      : waiting > 0
                      ? '엄마 아빠가 $waiting개를 생각하고 있어'
                      : '여기 없는 소원을 엄마 아빠에게 물어봐',
                  style: lifeText(
                    AppText.label,
                    weight: fresh > 0 ? FontWeight.w800 : FontWeight.w600,
                    color: fresh > 0 ? LifeColors.heart : LifeColors.sub,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
        ],
      ),
    );
  }
}

/// 아이: 소원을 묻고 답을 본다.
class WishAskPage extends ConsumerStatefulWidget {
  const WishAskPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<WishAskPage> createState() => _WishAskPageState();
}

class _WishAskPageState extends ConsumerState<WishAskPage> {
  final _text = TextEditingController();
  final _why = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(openedCardsProvider.notifier).openAll([
        for (final a in ref.read(newAnswersProvider(widget.childId))) a.mark,
      ]);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _why.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .saveAsk(widget.childId, AskKind.wish, _text.text, why: _why.text, by: editorName(ref)),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    _text.clear();
    _why.clear();
    FocusScope.of(context).unfocus();
    heartToast(context, '물어봤어! 답을 기다려 보자');
  }

  @override
  Widget build(BuildContext context) {
    final asks = ref.watch(asksProvider((childId: widget.childId, kind: AskKind.wish)));
    return HeartSubPage(
      title: '원하는 소원 물어보기',
      child: HeartBody(
        gap: AppGap.md,
        children: [
          LifeCard(
            color: LifeColors.warm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('어떤 소원이 있으면 좋겠어?', style: lifeText(AppText.titleLg, weight: FontWeight.w900)),
                const SizedBox(height: AppGap.sm),
                TextField(
                  key: const Key('askText'),
                  controller: _text,
                  maxLength: 30,
                  style: lifeText(AppText.titleLg),
                  decoration: const InputDecoration(
                    hintText: '예) 아빠랑 캠핑 가기',
                    counterText: '',
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: AppGap.sm),
                TextField(
                  key: const Key('askWhy'),
                  controller: _why,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 100,
                  style: lifeText(AppText.title),
                  decoration: const InputDecoration(
                    hintText: '왜 하고 싶어? (안 써도 돼)',
                    counterText: '',
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: AppGap.md),
                PillButton(
                  '엄마 아빠에게 물어보기',
                  onPressed: _busy || _text.text.trim().isEmpty ? null : _send,
                ),
              ],
            ),
          ),
          if (asks.isNotEmpty) const SectionTitle('내가 물어본 소원'),
          for (final a in asks) _mine(a),
        ],
      ),
    );
  }

  Widget _mine(Ask a) => LifeCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.text, style: lifeText(AppText.title, weight: FontWeight.w800)),
              Text(
                switch (a.status) {
                  AskStatus.wait => '${_day(a.date)}에 물어봤어 · 생각하는 중',
                  AskStatus.yes => '하트 가게에 들어왔어!',
                  AskStatus.later => '${a.answeredBy}의 답',
                },
                style: lifeText(
                  AppText.label,
                  weight: FontWeight.w700,
                  color: a.status == AskStatus.yes ? LifeColors.lav : LifeColors.sub,
                ),
              ),
              if (a.reply.isNotEmpty) ...[
                const SizedBox(height: AppGap.xs),
                Text('“${a.reply}”', style: lifeText(AppText.bodyLg, height: 1.5)),
              ],
            ],
          ),
        ),
        if (a.status == AskStatus.wait)
          IconButton(
            tooltip: '그만 물어보기',
            visualDensity: VisualDensity.compact,
            onPressed: () => ref.read(heartServiceProvider).deleteNote(a.id),
            icon: const Icon(Icons.close, size: 18),
          ),
      ],
    ),
  );
}

/// 부모: 아이가 물어본 소원 하나. 가게에 넣거나 답을 한다.
class WishAskCard extends ConsumerWidget {
  const WishAskCard(this.ask, {super.key});
  final Ask ask;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final added = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => WishPage(title: ask.text)));
    if (added != true || !context.mounted) return;
    await ref.read(heartServiceProvider).answerAsk(ask.id, AskStatus.yes, by: editorName(ref));
    if (context.mounted) heartToast(context, '가게에 넣었어요. 아이에게도 알려 줘요.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => LifeCard(
    color: LifeColors.warm,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const PixelIcon('wish_gift', size: PixelSize.md),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '이런 소원이 있으면 좋겠대요 · ${_day(ask.date)}',
                    style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                  ),
                  Text(ask.text, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                  if (ask.why.isNotEmpty)
                    Text('“${ask.why}”', style: lifeText(AppText.body, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppGap.sm),
        Row(
          children: [
            Expanded(
              child: PillButton(
                '답하기',
                small: true,
                dark: false,
                onPressed: () => showHeartSheet(context, _Answer(ask)),
              ),
            ),
            const SizedBox(width: AppGap.sm),
            Expanded(child: PillButton('가게에 넣기', small: true, onPressed: () => _add(context, ref))),
          ],
        ),
      ],
    ),
  );
}

/// 가게에 넣지 않고 말로 답한다. 까닭을 적어야 아이가 왜인지 안다.
class _Answer extends ConsumerStatefulWidget {
  const _Answer(this.ask);
  final Ask ask;

  @override
  ConsumerState<_Answer> createState() => _AnswerState();
}

class _AnswerState extends ConsumerState<_Answer> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await ref
        .read(heartServiceProvider)
        .answerAsk(widget.ask.id, AskStatus.later, reply: _text.text, by: editorName(ref));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('‘${widget.ask.text}’', style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
      const SizedBox(height: AppGap.sm),
      TextField(
        key: const Key('askReply'),
        controller: _text,
        minLines: 2,
        maxLines: 4,
        maxLength: 150,
        style: lifeText(AppText.title, height: 1.5),
        decoration: const InputDecoration(hintText: '아이가 읽을 답을 적어 주세요', counterText: ''),
      ),
      const SizedBox(height: AppGap.sm),
      Wrap(
        spacing: AppGap.snug,
        runSpacing: AppGap.snug,
        children: [
          for (final t in const [
            '좋은 생각이야. 가족회의에서 같이 정하자.',
            '재미있겠다! 언제 할 수 있을지 알아볼게.',
            '지금은 어려워. 대신 다른 걸 같이 찾아보자.',
          ])
            ActionChip(label: Text(t), onPressed: () => _text.text = t),
        ],
      ),
      const SizedBox(height: AppGap.md),
      PillButton('답 보내기', onPressed: _text.text.trim().isEmpty ? null : _send),
    ],
  );
}

// ---------------- 앱에 바라는 점 ----------------

const _areas = ['하트', '용돈', '수학·과학', '게임', '다른 앱'];

/// 바라는 점의 모습. [AskStatus.later]를 '해결 중'으로 쓴다(옛 앱에서도 읽힌다).
const _ideaSteps = [
  (AskStatus.wait, '올렸어요', LifeColors.sub),
  (AskStatus.later, '해결 중이에요', LifeColors.lav),
  (AskStatus.yes, '해결했어요', LifeColors.fire),
];

/// 앱에 바라는 점. 아이도 부모도 쓰고, 누르면 댓글을 달 수 있다. 부모는 한꺼번에 복사한다.
class IdeaPage extends ConsumerStatefulWidget {
  const IdeaPage({super.key, required this.childId});
  final String childId;

  @override
  ConsumerState<IdeaPage> createState() => _IdeaPageState();
}

class _IdeaPageState extends ConsumerState<IdeaPage> {
  final _text = TextEditingController();
  final _photos = PhotoDraft();
  String _area = _areas.first;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _photos.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _photos.dispose();
    super.dispose();
  }

  Future<void> _send(bool isChild) async {
    setState(() => _busy = true);
    final ok = await heartTry(context, () async {
      final id = await ref
          .read(heartServiceProvider)
          .saveAsk(widget.childId, AskKind.idea, _text.text, area: _area, by: editorName(ref));
      if (mounted) await _photos.save(ref, widget.childId, id);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    _text.clear();
    _photos.clear();
    FocusScope.of(context).unfocus();
    heartToast(context, isChild ? '적어 뒀어. 고마워!' : '적어 뒀어요. 가족 폰에서 같이 보여요.');
  }

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final all = ref.watch(ideasProvider);
    // 해결 중인 것이 맨 위, 해결한 것은 아래에 따로
    final open = [
      for (final step in const [AskStatus.later, AskStatus.wait])
        ...all.where((i) => i.ask.status == step),
    ];
    final done = all.where((i) => i.ask.status == AskStatus.yes).toList();
    final news = ref.watch(ideaNewsProvider);
    if (news.marks.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(openedCardsProvider.notifier).openAll(news.marks);
      });
    }
    return HeartSubPage(
      title: '앱에 바라는 점',
      child: HeartBody(
        gap: AppGap.md,
        children: [
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isChild ? '어떻게 바뀌면 좋겠어?' : '무엇을 고치거나 더하면 좋을까요?',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w900),
                ),
                const SizedBox(height: AppGap.sm),
                Wrap(
                  spacing: AppGap.snug,
                  children: [
                    for (final a in _areas)
                      ChoiceChip(
                        label: Text(a),
                        selected: a == _area,
                        onSelected: (_) => setState(() => _area = a),
                      ),
                  ],
                ),
                const SizedBox(height: AppGap.sm),
                TextField(
                  key: const Key('ideaText'),
                  controller: _text,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 300,
                  contentInsertionConfiguration: pastePhotos(context, ref, _photos),
                  style: lifeText(AppText.title, height: 1.5),
                  decoration: InputDecoration(
                    hintText: _area == '다른 앱'
                        ? (isChild ? '어떤 앱인지도 적어 줘' : '어떤 앱인지도 적어 주세요')
                        : (isChild ? '예) 스티커가 더 많으면 좋겠어' : '예) 글씨가 더 컸으면 좋겠어요'),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: AppGap.sm),
                PhotoEditRow(_photos),
                const SizedBox(height: AppGap.sm),
                PillButton(
                  '보내기',
                  onPressed: _busy || _photos.busy || _text.text.trim().isEmpty
                      ? null
                      : () => _send(isChild),
                ),
              ],
            ),
          ),
          if (open.isNotEmpty)
            SectionTitle(
              isChild ? '우리 가족이 바라는 점' : '모인 요청 ${open.length}개',
              trailing: isChild
                  ? null
                  : PillButton(
                      '모두 복사',
                      small: true,
                      dark: false,
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: ideasText([for (final i in open) i.ask])),
                        );
                        heartToast(context, '복사했어요. 원하는 곳에 붙여 넣으세요.');
                      },
                    ),
            ),
          for (final i in open) _IdeaRow(i, fresh: news.talks.containsKey(i.ask.id)),
          if (done.isNotEmpty) SectionTitle(isChild ? '해결한 것' : '해결한 요청'),
          for (final i in done) _IdeaRow(i, fresh: news.talks.containsKey(i.ask.id)),
          Text(
            isChild
                ? '맨 위 Lifecraft 글씨를 두 번 누르면 언제든 여기로 올 수 있어.'
                : '맨 위 Lifecraft 글씨를 두 번 누르면 언제든 여기로 올 수 있어요.',
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
        ],
      ),
    );
  }
}

class _IdeaStatus extends StatelessWidget {
  const _IdeaStatus(this.ask);
  final Ask ask;

  @override
  Widget build(BuildContext context) {
    final (_, label, color) = _ideaSteps.firstWhere((s) => s.$1 == ask.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        label,
        style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.ink),
      ),
    );
  }
}

String _ideaBy(Ask a) => [if (a.area.isNotEmpty) a.area, a.author, _day(a.date)].join(' · ');

class _IdeaRow extends ConsumerWidget {
  const _IdeaRow(this.idea, {required this.fresh});
  final Idea idea;

  /// 안 읽은 댓글이 있다
  final bool fresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = idea.ask;
    final talks = ref.watch(commentsProvider(idea.childId))[a.id]?.length ?? 0;
    return LifeCard(
      onTap: () => openHeartPage(context, IdeaTalkPage(childId: idea.childId, id: a.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _ideaBy(a),
                  style: lifeText(AppText.label, weight: FontWeight.w700, color: LifeColors.sub),
                ),
              ),
              _IdeaStatus(a),
            ],
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            a.text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: lifeText(AppText.title, height: 1.5),
          ),
          PhotoRow(childId: idea.childId, targetId: a.id),
          const SizedBox(height: AppGap.xs),
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 16, color: LifeColors.sub),
              const SizedBox(width: AppGap.xs),
              Badge(
                isLabelVisible: fresh,
                smallSize: 8,
                child: Text(
                  talks == 0 ? '댓글 달기' : '댓글 $talks',
                  style: lifeText(AppText.body, weight: FontWeight.w700, color: LifeColors.sub),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 바라는 점 하나와 가족의 댓글. 부모는 여기서 어디까지 됐는지 알려 준다.
class IdeaTalkPage extends ConsumerStatefulWidget {
  const IdeaTalkPage({super.key, required this.childId, required this.id});
  final String childId, id;

  @override
  ConsumerState<IdeaTalkPage> createState() => _IdeaTalkPageState();
}

class _IdeaTalkPageState extends ConsumerState<IdeaTalkPage> {
  final _focus = FocusNode();
  StoryComment? _replyTo;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _delete(Ask a, bool isChild) async {
    final yes = await heartConfirm(context, isChild ? '이 글을 지울까?' : '이 요청을 지울까요?', a.text, '지우기');
    if (!yes || !mounted) return;
    await dropPhotos(ref, widget.childId, a.id);
    await ref.read(heartServiceProvider).deleteNote(a.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final a = ref
        .watch(asksProvider((childId: widget.childId, kind: AskKind.idea)))
        .where((x) => x.id == widget.id)
        .firstOrNull;
    if (a == null) {
      // 그사이 다른 폰에서 지웠다
      return HeartSubPage(
        title: '앱에 바라는 점',
        child: Center(child: Text(isChild ? '지운 글이야.' : '지운 글이에요.')),
      );
    }
    final fresh = ref.watch(ideaNewsProvider).talks[a.id];
    if (fresh != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(openedCardsProvider.notifier).openAll(fresh);
      });
    }
    return HeartSubPage(
      title: '앱에 바라는 점',
      child: Column(
        children: [
          Expanded(
            child: HeartBody(
              gap: AppGap.md,
              children: [
                LifeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _ideaBy(a),
                        style: lifeText(
                          AppText.label,
                          weight: FontWeight.w700,
                          color: LifeColors.sub,
                        ),
                      ),
                      const SizedBox(height: AppGap.xs),
                      Text(a.text, style: lifeText(AppText.titleLg, height: 1.5)),
                      PhotoRow(childId: widget.childId, targetId: a.id),
                      const SizedBox(height: AppGap.md),
                      if (isChild)
                        Align(alignment: Alignment.centerLeft, child: _IdeaStatus(a))
                      else
                        Wrap(
                          spacing: AppGap.snug,
                          children: [
                            for (final (status, label, _) in _ideaSteps)
                              ChoiceChip(
                                label: Text(label),
                                selected: a.status == status,
                                onSelected: (_) => ref
                                    .read(heartServiceProvider)
                                    .answerAsk(a.id, status, by: editorName(ref)),
                              ),
                          ],
                        ),
                      if (!isChild || a.author == editorName(ref))
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => _delete(a, isChild),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              child: Text(
                                '지우기',
                                style: lifeText(
                                  AppText.body,
                                  weight: FontWeight.w800,
                                  color: LifeColors.sub,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                StoryTalk(
                  childId: widget.childId,
                  storyId: a.id,
                  onReply: (c) {
                    setState(() => _replyTo = c);
                    _focus.requestFocus();
                  },
                ),
              ],
            ),
          ),
          CommentBar(
            childId: widget.childId,
            storyId: a.id,
            focus: _focus,
            replyTo: _replyTo,
            markSeen: false,
            onDone: () => setState(() => _replyTo = null),
          ),
        ],
      ),
    );
  }
}

/// 붙여 넣기 좋은 글. 이름 대신 역할만 적는다.
String ideasText(List<Ask> ideas) =>
    [for (final a in ideas) '- [${a.area}] ${a.text} (${a.author}, ${_day(a.date)})'].join('\n');
