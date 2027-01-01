import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/heart_prompts.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import '../../widgets/photos.dart';
import 'heart_widgets.dart';
import 'praise_screen.dart';
import 'story_screen.dart';
import 'story_talk.dart';

/// 이야기 책으로 들어가는 칸: 종류마다 몇 개 모았는지
class StoryBookCard extends ConsumerWidget {
  const StoryBookCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(storiesProvider(childId));
    void open([StoryKind? k]) => openHeartPage(context, StoryBookPage(childId: childId, kind: k));
    return LifeCard(
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(
            '이야기 책',
            trailing: Row(
              children: [
                Text(
                  '${all.length}개 모두 보기',
                  style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                ),
                const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
              ],
            ),
          ),
          const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (final (i, (k, name)) in const [
                (StoryKind.english, '영어'),
                (StoryKind.reading, '독서'),
                (StoryKind.mind, '마음'),
                (StoryKind.brag, '자랑'),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: AppGap.snug),
                Expanded(
                  child: LifeCard(
                    color: LifeColors.fog,
                    radius: AppRadius.md,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                    onTap: () => open(k),
                    child: Column(
                      children: [
                        PixelIcon(k.icon, size: PixelSize.sm),
                        const SizedBox(height: AppGap.xxs),
                        Text(
                          '$name ${all.where((s) => s.kind == k).length}',
                          maxLines: 1,
                          style: lifeText(AppText.body, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 남긴 이야기를 다시 보는 책. 종류별로 고르고, 낱말로 찾고, 책장처럼 넘겨 읽는다.
/// 아이와 부모가 같이 쓴다.
class StoryBookPage extends ConsumerStatefulWidget {
  const StoryBookPage({super.key, required this.childId, this.kind});
  final String childId;
  final StoryKind? kind;

  @override
  ConsumerState<StoryBookPage> createState() => _StoryBookPageState();
}

class _StoryBookPageState extends ConsumerState<StoryBookPage> {
  late StoryKind? _kind = widget.kind;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(storiesProvider(widget.childId));
    final word = _search.text.trim().toLowerCase();
    final shown = all
        .where((s) => _kind == null || s.kind == _kind)
        .where((s) => word.isEmpty || '${s.title ?? ''} ${s.text}'.toLowerCase().contains(word))
        .toList();
    void read(Story s) => openHeartPage(
      context,
      StoryReadPage(
        childId: widget.childId,
        ids: [for (final x in shown) x.id],
        start: shown.indexOf(s),
      ),
    );

    // 글이 몇백 개가 되어도 보이는 것만 그리도록 한 줄씩 나눠 둔다.
    final rows = <Widget Function()>[
      () => _filters(all),
      () => TextField(
        controller: _search,
        decoration: InputDecoration(
          hintText: '낱말로 찾기',
          prefixIcon: const Icon(Icons.search),
          fillColor: Colors.white,
          suffixIcon: word.isEmpty
              ? null
              : IconButton(tooltip: '지우기', onPressed: _search.clear, icon: const Icon(Icons.close)),
        ),
      ),
      if (word.isEmpty) ?_summary(shown, read),
      if (shown.isEmpty)
        () => FoxNote(
          FoxFace.sleepy,
          word.isEmpty ? '아직 이야기가 없어요' : '‘${_search.text.trim()}’ 이야기는 없어요',
        ),
    ];
    for (var i = 0; i < shown.length;) {
      final d = shown[i].date;
      var end = i;
      while (end < shown.length &&
          shown[end].date.year == d.year &&
          shown[end].date.month == d.month) {
        end++;
      }
      final month = shown.sublist(i, end);
      rows.add(
        () => SectionTitle(
          '${d.year}년 ${d.month}월',
          trailing: Text(
            '${month.length}개',
            style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
          ),
        ),
      );
      if (_kind == StoryKind.reading) {
        for (var r = 0; r < month.length; r += 3) {
          rows.add(() => _shelf(month.skip(r).take(3).toList(), read));
        }
      } else {
        rows.addAll([for (final s in month) () => _entry(s, read)]);
      }
      i = end;
    }

    return HeartSubPage(
      title: '이야기 책',
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppGap.cozy),
        itemBuilder: (_, i) => Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: rows[i]()),
        ),
      ),
    );
  }

  Widget _filters(List<Story> all) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final k in [null, ...StoryKind.values])
          if (all.where((s) => k == null || s.kind == k).length case final n
              when k == null || n > 0) ...[
            ChoiceChip(
              label: Text(
                '${switch (k) {
                  null => '전체',
                  StoryKind.brag => '자랑',
                  StoryKind.suggest => '제안',
                  _ => k.label,
                }} $n',
              ),
              selected: k == _kind,
              onSelected: (_) => setState(() => _kind = k),
            ),
            const SizedBox(width: AppGap.snug),
          ],
      ],
    ),
  );

  /// 종류마다 모은 보람이 보이는 한 줄: 영어 낱말 수, 읽은 책, 기분, 옛날 이야기 하나
  Widget Function()? _summary(List<Story> shown, void Function(Story) read) {
    if (shown.isEmpty) return null;
    Widget line(String icon, String small, String big) => LifeCard(
      color: LifeColors.warm,
      child: Row(
        children: [
          PixelIcon(icon, size: PixelSize.lg),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  small,
                  style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                ),
                Text(big, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
    switch (_kind) {
      case StoryKind.english:
        final words = shown.fold(0, (a, s) => a + englishWords(s.text));
        return () => line('act_english', '지금까지 쓴 영어', '일기 ${shown.length}편, 낱말 $words개');
      case StoryKind.reading:
        final books = {for (final s in shown) splitBookTitle(s.title).book.trim()}..remove('');
        final best = shown.where((s) => splitBookTitle(s.title).stars == 5).length;
        return () => line(
          'act_reading',
          '내 책장',
          best == 0 ? '책 ${books.length}권' : '책 ${books.length}권, 별 다섯 개는 $best번',
        );
      case StoryKind.mind:
        final counts = {
          for (final m in moods)
            m: shown.where((s) => splitMindTitle(s.title).mood == m.label).length,
        };
        if (counts.values.every((n) => n == 0)) return null;
        return () => LifeCard(
          child: Row(
            children: [
              for (final MapEntry(key: m, value: n) in counts.entries)
                Expanded(
                  child: Column(
                    children: [
                      Icon(m.icon, size: PixelSize.md, color: n == 0 ? LifeColors.line : m.color),
                      Text(
                        m.label,
                        maxLines: 1,
                        style: lifeText(AppText.caption, color: LifeColors.sub),
                      ),
                      Text('$n', style: lifeText(AppText.body, weight: FontWeight.w800)),
                    ],
                  ),
                ),
            ],
          ),
        );
      case null:
        // 일주일보다 오래된 이야기 가운데 날마다 하나를 꺼내 준다.
        final today = ref.watch(todayProvider);
        final old = shown
            .where((s) => s.kind != StoryKind.suggest && today.difference(dayOf(s.date)).inDays > 7)
            .toList();
        if (old.isEmpty) return null;
        final s = pickOfDay(old, today);
        return () => LifeCard(
          color: LifeColors.warm,
          onTap: () => read(s),
          child: Row(
            children: [
              const Fox(FoxFace.thinking, size: 56),
              const SizedBox(width: AppGap.cozy),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '이런 날도 있었어 · ${s.date.month}월 ${s.date.day}일',
                      style: lifeText(AppText.label, weight: FontWeight.w800, color: warmInk),
                    ),
                    Text(
                      splitChallenge(s.text).text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: lifeText(AppText.title, weight: FontWeight.w800, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      default:
        return null;
    }
  }

  /// 일기장 한 쪽 미리 보기: 왼쪽에 날짜, 오른쪽에 글 석 줄
  Widget _entry(Story s, void Function(Story) read) {
    final mind = s.kind == StoryKind.mind ? splitMindTitle(s.title) : null;
    final mood = moodOf(mind?.mood);
    final head = switch (s.kind) {
      StoryKind.reading => s.title,
      StoryKind.mind => mind?.question,
      _ => null,
    };
    return LifeCard(
      onTap: () => read(s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Text(
                  '${s.date.day}',
                  maxLines: 1,
                  style: lifeText(AppText.numSm, weight: FontWeight.w900, height: 1.2),
                ),
                Text(weekdayOf(s.date), style: lifeText(AppText.label, color: LifeColors.sub)),
              ],
            ),
          ),
          const SizedBox(width: AppGap.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (mood != null)
                      Icon(mood.icon, size: 18, color: mood.color)
                    else
                      PixelIcon(HeartPower.of(s.power)?.icon ?? s.kind.icon, size: 18),
                    const SizedBox(width: AppGap.xs),
                    Expanded(
                      child: Text(
                        [s.kind.label, ?mood?.label].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: lifeText(AppText.label, color: LifeColors.sub),
                      ),
                    ),
                    if (_talkOf(s) case final talk?)
                      Text(
                        talk,
                        style: lifeText(
                          AppText.label,
                          weight: FontWeight.w800,
                          color: LifeColors.lav,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppGap.xxs),
                if (head != null)
                  Text(
                    head,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                  ),
                Text(
                  splitChallenge(s.text).text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.bodyLg, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _talkOf(Story s) {
    final n = ref.watch(commentsProvider(widget.childId))[s.id]?.length ?? 0;
    if (n > 0) return '댓글 $n';
    return s.seen?.message.isNotEmpty ?? false ? '답장' : null;
  }

  /// 책장 한 칸(책 세 권)
  Widget _shelf(List<Story> books, void Function(Story) read) => Row(
    children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(width: AppGap.sm),
        Expanded(
          child: i < books.length
              ? _cover(books[i], () => read(books[i]))
              : const SizedBox.shrink(),
        ),
      ],
    ],
  );

  Widget _cover(Story s, VoidCallback onTap) {
    final (:book, :stars) = splitBookTitle(s.title);
    // 같은 책은 늘 같은 색 표지가 되게 이름으로 고른다.
    final (tint, ink) = powerColors(
      HeartPower.values[book.codeUnits.fold(0, (a, b) => a + b) % HeartPower.values.length],
    );
    return Semantics(
      button: true,
      child: LifeCard(
        color: tint,
        radius: AppRadius.sm,
        padding: const EdgeInsets.fromLTRB(10, 12, 8, 8),
        onTap: onTap,
        child: SizedBox(
          height: 116,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  book.trim().isEmpty ? '제목 없는 책' : book,
                  overflow: TextOverflow.fade,
                  style: lifeText(AppText.bodyLg, weight: FontWeight.w800, color: ink, height: 1.3),
                ),
              ),
              if (stars > 0)
                FittedBox(
                  child: Text('★' * stars, style: lifeText(AppText.body, color: ink)),
                ),
              Text(
                '${s.date.month}월 ${s.date.day}일',
                maxLines: 1,
                style: lifeText(AppText.caption, color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 이야기 하나를 큰 글씨로 읽는다. 옆으로 밀면 앞뒤 이야기로 넘어간다.
class StoryReadPage extends ConsumerStatefulWidget {
  const StoryReadPage({super.key, required this.childId, required this.ids, this.start = 0});
  final String childId;

  /// 넘겨 볼 이야기(새것부터)
  final List<String> ids;
  final int start;

  @override
  ConsumerState<StoryReadPage> createState() => _StoryReadPageState();
}

class _StoryReadPageState extends ConsumerState<StoryReadPage> {
  late int _at = widget.start;
  late final _pages = PageController(initialPage: widget.start);
  final _focus = FocusNode();
  StoryComment? _replyTo;

  @override
  void dispose() {
    _focus.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _go(int step) => _pages.animateToPage(
    _at + step,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final byId = {for (final s in ref.watch(storiesProvider(widget.childId))) s.id: s};
    final n = widget.ids.length;
    final now = byId[widget.ids[_at]];
    if (now != null) _read(now.id);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return HeartSubPage(
      title: byId[widget.ids[_at]]?.kind.label ?? '이야기',
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: n,
              onPageChanged: (i) => setState(() {
                _at = i;
                _replyTo = null;
              }),
              itemBuilder: (_, i) {
                final s = byId[widget.ids[i]];
                return s == null
                    ? const Center(child: Text('지운 이야기'))
                    : HeartBody(gap: AppGap.md, children: _story(s));
              },
            ),
          ),
          if (n > 1 && !typing)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: '더 새 이야기',
                  onPressed: _at == 0 ? null : () => _go(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('${_at + 1} / $n', style: lifeText(AppText.bodyLg, weight: FontWeight.w800)),
                IconButton(
                  tooltip: '더 옛날 이야기',
                  onPressed: _at == n - 1 ? null : () => _go(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          if (now != null)
            CommentBar(
              key: ValueKey(now.id),
              childId: widget.childId,
              storyId: now.id,
              focus: _focus,
              replyTo: _replyTo,
              onDone: () => setState(() => _replyTo = null),
            ),
        ],
      ),
    );
  }

  /// 펼쳐 본 이야기의 댓글은 더는 새 댓글이 아니다.
  void _read(String storyId) {
    if (!ref.watch(newCommentsProvider(widget.childId)).containsKey(storyId)) return;
    final ids = [
      for (final c in ref.read(commentsProvider(widget.childId))[storyId] ?? const <StoryComment>[])
        c.id,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(openedCardsProvider.notifier).openAll(ids);
    });
  }

  Future<void> _delete(Story s, bool isChild) async {
    final yes = await heartConfirm(
      context,
      isChild ? '이 이야기를 지울까?' : '이 이야기를 지울까요?',
      isChild ? '댓글도 같이 안 보이게 돼. 되돌릴 수 없어.' : '댓글도 같이 안 보이고 되돌릴 수 없어요. 아이 폰에서도 사라져요.',
      '지우기',
    );
    if (!yes || !mounted) return;
    await dropPhotos(ref, widget.childId, s.id);
    await ref.read(heartServiceProvider).deleteStory(s.id);
    if (!mounted) return;
    heartToast(context, isChild ? '이야기를 지웠어' : '이야기를 지웠어요');
    Navigator.of(context).pop();
  }

  List<Widget> _story(Story s) {
    final isChild = ref.watch(settingsProvider.select((x) => x.isChild));
    final (:text, :challenge) = splitChallenge(s.text);
    final mind = s.kind == StoryKind.mind ? splitMindTitle(s.title) : null;
    final mood = moodOf(mind?.mood);
    final book = s.kind == StoryKind.reading ? splitBookTitle(s.title) : null;
    final power = HeartPower.of(s.power);
    final head = mind != null ? mind.question : book?.book;
    final seen = s.seen;
    return [
      LifeCard(
        padding: const EdgeInsets.all(AppGap.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (mood != null)
                    Icon(mood.icon, size: PixelSize.lg, color: mood.color)
                  else
                    PixelIcon(power?.icon ?? s.kind.icon, size: PixelSize.lg),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.date.year}년 ${dayLabel(s.date)}',
                          style: lifeText(AppText.body, color: LifeColors.sub),
                        ),
                        if (mood?.label ?? power?.label case final tag?)
                          Text(tag, style: lifeText(AppText.body, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 28, color: LifeColors.line),
              if (head != null && head.trim().isNotEmpty) ...[
                Text(
                  keepWords(head),
                  semanticsLabel: head,
                  style: lifeText(AppText.numSm, weight: FontWeight.w900, height: 1.4),
                ),
                const SizedBox(height: AppGap.xs),
              ],
              if (book != null && book.stars > 0) ...[
                Text(
                  '${'★' * book.stars}${'☆' * (5 - book.stars)}',
                  semanticsLabel: '별 ${book.stars}개',
                  style: lifeText(AppText.titleLg, color: warmInk),
                ),
                const SizedBox(height: AppGap.sm),
              ],
              SelectableText(text, style: lifeText(AppText.heading, height: 1.8)),
              PhotoRow(childId: widget.childId, targetId: s.id),
              if (challenge != null) ...[
                const SizedBox(height: AppGap.md),
                Text('해 본 일: $challenge', style: lifeText(AppText.body, color: LifeColors.sub)),
              ],
            ],
          ),
        ),
      ),
      if (!isChild && seen == null)
        StoryReply(childId: widget.childId, story: s)
      else if (!isChild && s.kind != StoryKind.suggest && seen!.message.isEmpty)
        PillButton(
          '칭찬 카드 쓰기',
          small: true,
          dark: false,
          onPressed: () => openHeartPage(context, PraisePage.of(widget.childId, s)),
        )
      else if (!isChild && s.kind != StoryKind.suggest)
        PraisedAlready(childId: widget.childId, story: s),
      StoryTalk(
        childId: widget.childId,
        storyId: s.id,
        seen: s.seen,
        onReply: (c) {
          setState(() => _replyTo = c);
          _focus.requestFocus();
        },
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (isChild && seen == null)
            TextButton(
              onPressed: () => openHeartPage(
                context,
                StoryPage(childId: widget.childId, kind: s.kind, editing: s),
              ),
              child: Text('고치기', style: lifeText(AppText.bodyLg, color: LifeColors.sub)),
            ),
          TextButton(
            onPressed: () => _delete(s, isChild),
            child: Text(
              isChild ? '지우기' : '이야기 지우기',
              style: lifeText(AppText.bodyLg, color: LifeColors.sub),
            ),
          ),
        ],
      ),
    ];
  }
}
