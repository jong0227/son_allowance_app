import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/heart_prompts.dart';
import '../../data/stickers.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/character_pop.dart';
import '../../widgets/life_art.dart';
import '../../widgets/photos.dart';
import 'buddy_screen.dart';
import 'heart_widgets.dart';
import 'sticker_pick.dart';
import 'sticker_screen.dart';
import 'story_book.dart';

/// 마음에 관한 일을 체크한 바로 뒤에 어땠는지 묻는다. 쓰지 않아도 체크는 그대로다.
Future<void> askStory(
  BuildContext context,
  String childId, {
  required int power,
  required String what,
}) => showHeartSheet(
  context,
  Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: BlockBurst(child: BigFox(size: 150))),
        const SizedBox(height: AppGap.sm),
        Text(
          '해냈구나! 체크해 뒀어',
          textAlign: TextAlign.center,
          style: lifeText(AppText.numSm, weight: FontWeight.w900),
        ),
        const SizedBox(height: AppGap.xs),
        Text(
          '해 보니까 어땠어? 한 줄만 들려줘.\n안 써도 괜찮아.',
          textAlign: TextAlign.center,
          style: lifeText(AppText.bodyLg, color: LifeColors.sub, height: 1.5),
        ),
        const SizedBox(height: AppGap.lg),
        Row(
          children: [
            Expanded(
              child: PillButton('괜찮아', dark: false, onPressed: () => Navigator.of(context).pop()),
            ),
            const SizedBox(width: AppGap.sm),
            Expanded(
              child: PillButton(
                '이야기 쓰기',
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => StoryPage(
                      childId: childId,
                      kind: StoryKind.brag,
                      power: power,
                      challenge: what,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

/// 아이 '이야기': 글 활동, 자랑, 할 일 제안. 하트는 붙지 않는다.
class StoryScreen extends ConsumerWidget {
  const StoryScreen({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider(child.id));
    void write(StoryKind k, {String? question}) =>
        openHeartPage(context, StoryPage(childId: child.id, kind: k, question: question));
    final today = ref.watch(todayProvider);
    final question = pickOfDay(dailyQuestions, today);
    final answered = answeredQuestion(stories, today, question);
    final streak = diaryStreak(diaryDates(stories), today);
    final month = stories
        .where((s) => s.date.year == today.year && s.date.month == today.month)
        .length;

    return HeartBody(
      children: [
        Text('이야기', style: lifeText(AppText.numMd, weight: FontWeight.w900)),
        LifeCard(
          color: LifeColors.warm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          onTap: answered ? null : () => write(StoryKind.mind, question: question),
          child: Row(
            children: [
              Fox(answered ? FoxFace.cheer : FoxFace.thinking, size: 84),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '오늘의 질문',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                    Text(
                      keepWords(question),
                      semanticsLabel: question,
                      style: lifeText(AppText.heading, weight: FontWeight.w800, height: 1.35),
                    ),
                    const SizedBox(height: AppGap.xs),
                    Text(
                      answered ? '답했어! 내일 새 질문이 와.' : '한 줄로 답하기 ›',
                      style: lifeText(AppText.body, weight: FontWeight.w800, color: warmInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final (i, k) in StoryKind.values.where((k) => !k.isNote).indexed) ...[
              if (i > 0) const SizedBox(width: AppGap.sm),
              Expanded(
                child: LifeCard(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                  onTap: () => write(k),
                  child: Column(
                    children: [
                      PixelIcon(k.icon, size: PixelSize.lg),
                      const SizedBox(height: AppGap.sm),
                      Text(
                        k.label,
                        maxLines: 1,
                        style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                      ),
                      if (k == StoryKind.english && streak > 0)
                        StreakBadge(streak)
                      else
                        Text(
                          switch (k) {
                            StoryKind.english => '오늘 단어 3개',
                            StoryKind.reading => '별점 주기',
                            _ => '기분 고르기',
                          },
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.caption, color: LifeColors.sub),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        Row(
          children: [
            for (final (i, k) in StoryKind.values.where((k) => k.isNote).indexed) ...[
              if (i > 0) const SizedBox(width: AppGap.sm),
              Expanded(
                child: LifeCard(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  onTap: () => write(k),
                  child: Row(
                    children: [
                      PixelIcon(k.icon, size: PixelSize.sm),
                      const SizedBox(width: AppGap.sm),
                      Expanded(
                        child: Text(
                          k.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        StickerCard(childId: child.id),
        SectionTitle(
          '내가 남긴 이야기',
          trailing: month == 0
              ? null
              : Text(
                  '이번 달 $month개',
                  style: lifeText(AppText.body, weight: FontWeight.w700, color: LifeColors.lav),
                ),
        ),
        if (stories.isEmpty)
          LifeCard(
            child: Text(
              '첫 이야기를 기다리고 있어.',
              textAlign: TextAlign.center,
              style: lifeText(AppText.body, color: LifeColors.sub),
            ),
          )
        else ...[
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Column(
              children: [
                for (final (i, s) in stories.take(5).indexed)
                  StoryLine(
                    s,
                    childId: child.id,
                    onTap: () => openHeartPage(
                      context,
                      StoryReadPage(
                        childId: child.id,
                        ids: [for (final x in stories) x.id],
                        start: i,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          StoryBookCard(childId: child.id),
        ],
      ],
    );
  }
}

/// 영어 일기를 쓴 날들
Iterable<DateTime> diaryDates(List<Story> stories) =>
    stories.where((s) => s.kind == StoryKind.english).map((s) => s.date);

/// 불꽃과 '3일째'. 이어 쓴 날이 없으면 쓰지 않는다(끊겼다고 알리지 않는다).
class StreakBadge extends StatelessWidget {
  const StreakBadge(this.days, {super.key});
  final int days;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const PixelIcon('streak', size: AppText.titleLg),
      const SizedBox(width: 2),
      Flexible(
        child: Text(
          '$days일 연속',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: lifeText(AppText.label, weight: FontWeight.w900, color: warmInk),
        ),
      ),
    ],
  );
}

/// 영어 일기를 쓰는 화면 맨 위의 일곱 칸. 이레마다 새로 채운다.
class StreakCard extends ConsumerWidget {
  const StreakCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final dates = diaryDates(ref.watch(storiesProvider(childId))).toList();
    final days = diaryStreak(dates, today);
    final wrote = dates.any((d) => dayOf(d) == today);
    // 이레를 채운 다음 날에는 새 줄을 시작한다.
    final full = days == 0 || (days % 7 == 0 && !wrote) ? 0 : (days - 1) % 7 + 1;
    return LifeCard(
      color: LifeColors.warm,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            days == 0
                ? '오늘 쓰면 첫 번째 불꽃이 켜져'
                : wrote
                ? '영어 일기 $days일 연속! 오늘도 썼어'
                : '영어 일기 $days일 연속! 오늘 쓰면 ${days + 1}일이야',
            style: lifeText(AppText.body, weight: FontWeight.w800, color: warmInk),
          ),
          const SizedBox(height: AppGap.xs),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  Opacity(
                    opacity: i < full ? 1 : .22,
                    child: const PixelIcon('streak', size: PixelSize.md),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 오늘의 질문에 이미 답했는지
bool answeredQuestion(List<Story> stories, DateTime today, String question) => stories.any(
  (s) =>
      s.kind == StoryKind.mind &&
      dayOf(s.date) == today &&
      splitMindTitle(s.title).question == question,
);

class StoryLine extends ConsumerWidget {
  const StoryLine(this.story, {super.key, required this.childId, this.onTap});
  final String childId;
  final Story story;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = story;
    final talks = ref.watch(commentsProvider(childId))[s.id]?.length ?? 0;
    final fresh = ref.watch(newCommentsProvider(childId))[s.id] ?? 0;
    final mind = s.kind == StoryKind.mind;
    final mood = mind ? moodOf(splitMindTitle(s.title).mood) : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (mood != null)
              Icon(mood.icon, size: PixelSize.sm, color: mood.color)
            else
              PixelIcon(HeartPower.of(s.power)?.icon ?? s.kind.icon, size: PixelSize.sm),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [s.kind.label, '${s.date.month}월 ${s.date.day}일', ?mood?.label].join(' · '),
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                  Text(
                    s.title == null || mind ? s.text : '${s.title} · ${s.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            if (talks > 0 || s.seen != null) ...[
              const SizedBox(width: AppGap.sm),
              Text(
                talks > 0
                    ? '댓글 $talks'
                    : s.seen!.message.isEmpty
                    ? '봤어요'
                    : ref.watch(settingsProvider.select((x) => x.isChild))
                    ? '답장 왔어'
                    : '${s.seen!.author}가 답함',
                style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
              ),
            ],
            if (fresh > 0) ...[const SizedBox(width: AppGap.xs), Badge(label: Text('$fresh'))],
          ],
        ),
      ),
    );
  }
}

/// 이야기 전문
class StoryText extends StatelessWidget {
  const StoryText(this.story, {super.key});
  final Story story;

  @override
  Widget build(BuildContext context) => LifeCard(
    color: LifeColors.fog,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (story.title != null)
          Text(story.title!, style: lifeText(AppText.title, weight: FontWeight.w800)),
        Text(story.text, style: lifeText(AppText.title, height: 1.6)),
      ],
    ),
  );
}

/// 이야기 쓰기(전체 화면)
class StoryPage extends ConsumerStatefulWidget {
  const StoryPage({
    super.key,
    required this.childId,
    required this.kind,
    this.power,
    this.question,
    this.challenge,
    this.editing,
    this.draft,
  });
  final String childId;
  final StoryKind kind;

  /// AI 친구와 이야기해서 만든 일기. 남기기 전에 아이가 고친다.
  final String? draft;
  final int? power;

  /// 마음 일기로 답하는 오늘의 질문
  final String? question;

  /// 해 본 오늘의 도전(자랑하기로 남긴다)
  final String? challenge;
  final Story? editing;

  @override
  ConsumerState<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends ConsumerState<StoryPage> {
  late final _title = TextEditingController(text: _book.book);
  late final _body = TextEditingController(text: widget.draft ?? _old.text);
  late int? _power = widget.editing?.power ?? widget.power;
  late final _photos = PhotoDraft(
    keys: ref.read(photosProvider(widget.childId))[widget.editing?.id] ?? const [],
  );
  bool _busy = false;

  // 고칠 때는 제목·글에 함께 남긴 기분, 질문, 별점, 도전을 다시 나눠 채운다.
  late final _book = splitBookTitle(
    widget.kind == StoryKind.reading ? widget.editing?.title : null,
  );
  late final _mind = splitMindTitle(widget.kind == StoryKind.mind ? widget.editing?.title : null);
  late final _old = splitChallenge(widget.editing?.text ?? '');
  late int _stars = _book.stars;
  late String? _mood = _mind.mood;
  late final _question = widget.question ?? _mind.question;
  late final _challenge = widget.challenge ?? _old.challenge;
  late final _words = pickOfDay(dailyWords, widget.editing?.date ?? DateTime.now());
  late final String _titleAtStart;

  String get _titleNow => switch (widget.kind) {
    StoryKind.reading => bookTitle(_title.text, _stars),
    StoryKind.mind => mindTitle(_mood, _question),
    _ => '',
  };

  /// 기분만 골라도 남길 수 있다.
  String get _bodyNow {
    final text = _body.text.trim();
    if (text.isEmpty && _mood != null && _question == null) return '오늘 기분은 $_mood';
    return text.isEmpty || _challenge == null ? text : '$text$challengeMark$_challenge';
  }

  @override
  void initState() {
    super.initState();
    _titleAtStart = _titleNow;
    _title.addListener(_changed);
    _body.addListener(_changed);
    _photos.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _photos.dispose();
    super.dispose();
  }

  /// 버튼이 넣어 준 말만 있고 직접 쓴 말이 없는 글
  bool get _onlyButtons {
    if (widget.kind == StoryKind.mind && _mood != null) return false;
    var text = _body.text;
    if (text.trim().isEmpty) return false;
    for (final s in [...englishStarters, ...readingStarters, ...mindStarters]) {
      text = text.replaceAll(starterText(s).trim(), '');
    }
    if (widget.kind == StoryKind.english) {
      for (final (word, _) in _words) {
        text = text.replaceAll(RegExp('\\b$word\\b'), '');
      }
    }
    return !text.contains(RegExp('[A-Za-z가-힣0-9]'));
  }

  bool get _dirty => _body.text.trim() != _old.text || _titleNow != _titleAtStart || _photos.dirty;

  Future<void> _save() async {
    setState(() => _busy = true);
    final service = ref.read(heartServiceProvider);
    final stories = ref.read(storiesProvider(widget.childId));
    final dates = [for (final s in stories) s.date];
    // 지금까지 차례대로 모은 스티커를 적어 둔다. 이 이야기부터는 세트를 고른다.
    await service.startStickers(widget.childId, stickerCount(dates), by: editorName(ref));
    if (!mounted) return;
    final ok = await heartTry(context, () async {
      final id = await (widget.kind.isNote
          ? service.saveNote(
              widget.childId,
              id: widget.editing?.id,
              kind: widget.kind.name,
              message: _bodyNow,
              power: _power,
              by: editorName(ref),
            )
          : service.saveActivity(
              widget.childId,
              id: widget.editing?.id,
              type: widget.kind.name,
              title: _titleNow,
              body: _bodyNow,
            ));
      if (mounted) await _photos.save(ref, widget.childId, id);
    });
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    final count = stickerCount([...dates, DateTime.now()]);
    final fresh = widget.editing == null && count > stickerCount(dates);
    final streak = widget.kind == StoryKind.english && widget.editing == null
        ? diaryStreak([...diaryDates(stories), DateTime.now()], DateTime.now())
        : 0;
    if (!fresh) {
      heartToast(
        context,
        widget.editing != null
            ? '고쳤어!'
            : streak > 1
            ? '영어 일기 $streak일 연속!'
            : '이야기를 남겼어!',
      );
    }
    final nav = Navigator.of(context);
    // pop()은 '나갈까요?'를 묻지 않는다(뒤로 가기에만 묻는다).
    nav.pop();
    if (fresh) await showStickerPick(nav.context, widget.childId);
  }

  @override
  Widget build(BuildContext context) => HeartFormPage(
    title: widget.kind.label,
    action: widget.editing == null ? '남기기' : '고치기',
    dirty: _dirty,
    onAction: _busy || _photos.busy || _bodyNow.isEmpty || _onlyButtons ? null : _save,
    children: [
      if (_question ?? _challenge case final prompt?)
        LifeCard(
          color: LifeColors.warm,
          child: Row(
            children: [
              Fox(_challenge == null ? FoxFace.thinking : FoxFace.encourage, size: 64),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _challenge == null ? '오늘의 질문' : '오늘의 도전, 해 보니 어땠어?',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                    Text(
                      keepWords(prompt),
                      semanticsLabel: prompt,
                      style: lifeText(AppText.titleLg, weight: FontWeight.w800, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      if (widget.kind == StoryKind.brag && _challenge == null) ...[
        Text('어떤 힘을 썼어?', style: lifeText(AppText.title, weight: FontWeight.w800)),
        PowerPicker(value: _power, onChanged: (v) => setState(() => _power = v)),
      ],
      if (widget.kind == StoryKind.english && widget.editing == null)
        StreakCard(childId: widget.childId),
      if (widget.kind == StoryKind.mind) _moodPicker(),
      if (widget.kind == StoryKind.english && widget.editing == null && widget.draft == null)
        BuddyEntry(childId: widget.childId),
      if (widget.draft != null)
        Text(
          '네가 들려준 이야기로 만든 일기야. 소리 내어 읽어 보고, 바꾸고 싶은 곳을 고쳐 봐!',
          style: lifeText(AppText.bodyLg, weight: FontWeight.w800, height: 1.5),
        )
      else if (widget.kind == StoryKind.english)
        _wordCard(),
      if (widget.kind == StoryKind.reading) ...[
        TextField(
          controller: _title,
          maxLength: 60,
          decoration: const InputDecoration(hintText: '책 제목', counterText: ''),
        ),
        _starPicker(),
      ],
      TextField(
        controller: _body,
        minLines: widget.kind == StoryKind.english ? 3 : 5,
        maxLines: 12,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        contentInsertionConfiguration: pastePhotos(context, ref, _photos),
        style: lifeText(AppText.titleLg, height: 1.6),
        decoration: InputDecoration(
          hintText: _challenge != null
              ? '잘 안 됐어도 괜찮아. 해 본 이야기를 들려줘'
              : _question != null
              ? '한 줄만 써도 좋아'
              : widget.kind.hint,
          counterText: '',
          suffixIcon: PhotoAddButton(_photos),
        ),
      ),
      if (_photos.keys.isNotEmpty || _photos.busy) PhotoEditRow(_photos, adder: false),
      if (_onlyButtons)
        Text(
          '버튼으로 넣은 말 뒤에 내 이야기를 이어 써 봐!',
          style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.over),
        ),
      if (widget.kind == StoryKind.english) _LengthNote(_body.text.trim().characters.length),
      if (switch (widget.kind) {
            StoryKind.english => englishStarters,
            StoryKind.reading => readingStarters,
            StoryKind.mind when _question == null => mindStarters,
            _ => null,
          }
          case final starters?) ...[
        Text(
          '이렇게 시작해 볼까?',
          style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
        ),
        StarterChips(starters, controller: _body, color: LifeColors.heartBgTop),
      ],
    ],
  );

  Widget _moodPicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('지금 기분은?', style: lifeText(AppText.title, weight: FontWeight.w800)),
      const SizedBox(height: AppGap.sm),
      Row(
        children: [
          for (final (i, m) in moods.indexed) ...[
            if (i > 0) const SizedBox(width: AppGap.xs),
            Expanded(
              child: Semantics(
                selected: m.label == _mood,
                button: true,
                child: LifeCard(
                  color: m.label == _mood ? LifeColors.heartBgTop : LifeColors.fog,
                  radius: AppRadius.md,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  onTap: () => setState(() => _mood = m.label == _mood ? null : m.label),
                  child: Column(
                    children: [
                      Icon(m.icon, size: 30, color: m.color),
                      Text(
                        m.label,
                        maxLines: 1,
                        style: lifeText(
                          AppText.label,
                          weight: m.label == _mood ? FontWeight.w900 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ],
  );

  /// 오늘의 단어. 누르면 글에 들어가고, 쓴 단어에는 체크가 붙는다.
  Widget _wordCard() {
    final text = _body.text.toLowerCase();
    return LifeCard(
      color: LifeColors.heartBgTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '오늘의 단어 · 하나만 써 봐도 좋아',
            style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
          ),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (final (i, (word, meaning)) in _words.indexed) ...[
                if (i > 0) const SizedBox(width: AppGap.sm),
                Expanded(child: _word(word, meaning, RegExp('\\b$word').hasMatch(text))),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _word(String word, String meaning, bool used) => LifeCard(
    radius: AppRadius.md,
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    // 한 낱말은 한 번만 넣어 준다.
    onTap: used ? null : () => insertText(_body, '$word ', newLine: false),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(word, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
              ),
            ),
            if (used) const SizedBox(width: AppGap.xxs),
            if (used) const Icon(Icons.check_circle, size: 16, color: LifeColors.lav),
          ],
        ),
        Text(
          meaning,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: lifeText(AppText.label, color: LifeColors.sub),
        ),
      ],
    ),
  );

  Widget _starPicker() => Row(
    children: [
      Expanded(
        child: Text('얼마나 재미있었어?', style: lifeText(AppText.title, weight: FontWeight.w800)),
      ),
      for (var i = 1; i <= 5; i++)
        IconButton(
          tooltip: '별 $i개',
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
          padding: EdgeInsets.zero,
          onPressed: () => setState(() => _stars = _stars == i ? 0 : i),
          icon: Icon(
            i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 32,
            color: i <= _stars ? LifeColors.fire : LifeColors.sub,
          ),
        ),
    ],
  );
}

/// 영어 일기 권장 글자 수. 한두 문장이면 이 안에 들어온다. 막지는 않고 알려 주기만 한다.
const englishGoal = 100;

/// 글 상자 밑의 '40/100'. 권장보다 길어지면 주황색으로 바뀐다.
class _LengthNote extends StatelessWidget {
  const _LengthNote(this.length);
  final int length;

  @override
  Widget build(BuildContext context) {
    final over = length > englishGoal;
    final color = over ? LifeColors.over : LifeColors.sub;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: over ? LifeColors.warm : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              over ? '권장보다 길어졌어. 그대로 남겨도 돼!' : '한두 문장이면 충분해',
              style: lifeText(AppText.body, weight: FontWeight.w700, color: color),
            ),
          ),
          const SizedBox(width: AppGap.sm),
          Text(
            '$length/$englishGoal',
            style: lifeText(AppText.bodyLg, weight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
