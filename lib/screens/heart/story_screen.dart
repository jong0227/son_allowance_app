import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 아이 '이야기': 글 활동, 자랑, 할 일 제안. 하트는 붙지 않는다.
class StoryScreen extends ConsumerWidget {
  const StoryScreen({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider(child.id));
    void write(StoryKind k) => openHeartPage(context, StoryPage(childId: child.id, kind: k));

    return HeartBody(
      children: [
        Text('이야기', style: lifeText(AppText.numMd, weight: FontWeight.w900)),
        LifeCard(
          color: LifeColors.warm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              const Fox(FoxFace.encourage, size: 68),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '오늘은 어떤 일이 있었어?',
                      style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                    ),
                    Text('한 줄만 써도 좋아!', style: lifeText(AppText.body, color: warmInk)),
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
        const SectionTitle('내가 남긴 이야기'),
        if (stories.isEmpty)
          LifeCard(
            child: Text(
              '첫 이야기를 기다리고 있어.',
              textAlign: TextAlign.center,
              style: lifeText(AppText.body, color: LifeColors.sub),
            ),
          )
        else
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Column(
              children: [
                for (final s in stories.take(50))
                  StoryLine(
                    s,
                    onTap: () => showHeartSheet(context, _StoryView(childId: child.id, id: s.id)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class StoryLine extends StatelessWidget {
  const StoryLine(this.story, {super.key, this.onTap});
  final Story story;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = story;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            PixelIcon(HeartPower.of(s.power)?.icon ?? s.kind.icon, size: PixelSize.sm),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${s.kind.label} · ${s.date.month}월 ${s.date.day}일',
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                  Text(
                    s.title == null ? s.text : '${s.title} · ${s.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            if (s.seen case final seen?) ...[
              const SizedBox(width: AppGap.sm),
              Text(
                seen.message.isEmpty ? '봤어요' : '답장 왔어',
                style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.lav),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 남긴 이야기 다시 보기 + 부모의 답
class _StoryView extends ConsumerWidget {
  const _StoryView({required this.childId, required this.id});
  final String childId;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storiesProvider(childId)).where((s) => s.id == id).firstOrNull;
    if (s == null) return const SizedBox(height: 80);
    final seen = s.seen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.kind.label, style: lifeText(AppText.heading, weight: FontWeight.w800)),
        Text(dayLabel(s.date), style: lifeText(AppText.body, color: LifeColors.sub)),
        const SizedBox(height: AppGap.md),
        StoryText(s),
        const SizedBox(height: AppGap.md),
        if (seen != null)
          LifeCard(
            color: LifeColors.warm,
            child: Text(
              seen.message.isEmpty ? '${seen.author}가 봤어요' : '${seen.author}: ${seen.message}',
              style: lifeText(AppText.title, weight: FontWeight.w700),
            ),
          )
        else
          PillButton(
            '고치기',
            dark: false,
            onPressed: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => StoryPage(childId: childId, kind: s.kind, editing: s),
                ),
              );
            },
          ),
      ],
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
    this.editing,
  });
  final String childId;
  final StoryKind kind;
  final int? power;
  final Story? editing;

  @override
  ConsumerState<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends ConsumerState<StoryPage> {
  late final _title = TextEditingController(text: widget.editing?.title);
  late final _body = TextEditingController(text: widget.editing?.text);
  late int? _power = widget.editing?.power ?? widget.power;
  bool _busy = false;

  /// 정답이 아니라 첫마디. AI 도우미는 나중 단계(PLAN 1-1장).
  static const _starters = [
    'Today I …',
    'I felt happy because …',
    'My favorite thing was …',
    'I want to …',
  ];

  @override
  void initState() {
    super.initState();
    _title.addListener(_changed);
    _body.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _body.text.trim() != (widget.editing?.text ?? '') ||
      _title.text.trim() != (widget.editing?.title ?? '');

  void _start(String text) {
    final clean = text.replaceAll('…', '');
    final before = _body.text;
    final next = before.isEmpty || before.endsWith('\n') ? '$before$clean' : '$before\n$clean';
    _body.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final service = ref.read(heartServiceProvider);
    final ok = await heartTry(
      context,
      () => widget.kind.isNote
          ? service.saveNote(
              widget.childId,
              id: widget.editing?.id,
              kind: widget.kind.name,
              message: _body.text,
              power: _power,
              by: editorName(ref),
            )
          : service.saveActivity(
              widget.childId,
              id: widget.editing?.id,
              type: widget.kind.name,
              title: _title.text,
              body: _body.text,
            ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    heartToast(context, widget.editing == null ? '이야기를 남겼어!' : '고쳤어!');
    // pop()은 '나갈까요?'를 묻지 않는다(뒤로 가기에만 묻는다).
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => HeartFormPage(
    title: widget.kind.label,
    action: widget.editing == null ? '남기기' : '고치기',
    dirty: _dirty,
    onAction: _busy || _body.text.trim().isEmpty ? null : _save,
    children: [
      if (widget.kind == StoryKind.brag) ...[
        Text('어떤 힘을 썼어?', style: lifeText(AppText.title, weight: FontWeight.w800)),
        PowerPicker(value: _power, onChanged: (v) => setState(() => _power = v)),
      ],
      if (widget.kind == StoryKind.reading)
        TextField(
          controller: _title,
          maxLength: 60,
          decoration: const InputDecoration(hintText: '책 제목', counterText: ''),
        ),
      TextField(
        controller: _body,
        minLines: 6,
        maxLines: 12,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        style: lifeText(AppText.titleLg, height: 1.6),
        decoration: InputDecoration(hintText: widget.kind.hint, counterText: ''),
      ),
      if (widget.kind == StoryKind.english)
        LifeCard(
          color: LifeColors.heartBgTop,
          child: Row(
            children: [
              const Fox(FoxFace.thinking, size: 64),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '이렇게 시작해 볼까?',
                      style: lifeText(
                        AppText.body,
                        weight: FontWeight.w800,
                        color: LifeColors.lav,
                      ),
                    ),
                    const SizedBox(height: AppGap.snug),
                    Wrap(
                      spacing: AppGap.snug,
                      runSpacing: AppGap.sm,
                      children: [
                        for (final s in _starters)
                          ActionChip(
                            label: Text(s),
                            backgroundColor: Colors.white,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            onPressed: () => _start(s),
                          ),
                      ],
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
