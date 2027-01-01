import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/app_database.dart';
import '../../practice.dart';
import '../../providers/database_provider.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/photos.dart';
import '../avatar_crop_screen.dart';
import 'heart_widgets.dart';

// 이야기 아래에서 주고받는 말: 하트 누르기, 댓글, 답글.
// 여기 하트는 '좋아요'일 뿐, 모으는 하트가 아니다. 그래서 숫자 대신 누가 눌렀는지를 보여 준다.

Child? _childOf(WidgetRef ref, String id) =>
    (ref.watch(childrenListProvider).valueOrNull ?? const <Child>[])
        .where((c) => c.id == id)
        .firstOrNull;

/// 글쓴이 이름. 아이가 쓴 것은 역할 이름('아들') 대신 아이 이름으로 보인다.
String _nameOf(WidgetRef ref, String childId, String who) =>
    who == AppSettings.childRole ? _childOf(ref, childId)?.name ?? who : who;

/// 댓글 옆 동그란 얼굴. 사진이 없으면 이름 첫 글자.
class TalkFace extends ConsumerWidget {
  const TalkFace({super.key, required this.childId, required this.who, this.size = 36});
  final String childId;
  final String who;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = who == AppSettings.childRole ? _childOf(ref, childId) : null;
    // 아이 사진은 이 폰에만 있다. 엄마·아빠 얼굴은 등록한 것이 두 폰에 같이 보인다.
    final path = child?.avatarPath;
    final face = ref.watch(facesProvider(childId))[who];
    final ImageProvider? image = path != null && File(path).existsSync()
        ? FileImage(File(path))
        : face != null
        ? MemoryImage(face)
        : null;
    final name = child?.name ?? who;
    final (tint, ink) = powerColors(switch (who) {
      '아빠' => HeartPower.siblings,
      '엄마' => HeartPower.others,
      _ => HeartPower.first,
    });
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tint,
        image: image == null ? null : DecorationImage(image: image, fit: BoxFit.cover),
      ),
      child: image != null
          ? null
          : Text(
              name.isEmpty ? '?' : name.characters.first,
              style: lifeText(size * 0.42, weight: FontWeight.w800, color: ink),
            ),
    );
  }
}

/// 엄마·아빠가 댓글에 나올 자기 얼굴을 고른다. 작게 줄여 가족 기록에 넣으므로 다른 폰에도 보인다.
Future<void> pickMyFace(BuildContext context, WidgetRef ref) async {
  if (ref.read(practiceProvider) != null) {
    return heartToast(context, '체험에서는 사진을 넣지 않아요.');
  }
  final me = editorName(ref);
  final db = ref.read(databaseProvider);
  final service = ref.read(heartServiceProvider);
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1200,
    maxHeight: 1200,
  );
  if (picked == null) return;
  final bytes = await picked.readAsBytes();
  if (!context.mounted) return;
  final cropped = await Navigator.of(
    context,
  ).push<dynamic>(MaterialPageRoute(builder: (_) => AvatarCropScreen(imageData: bytes)));
  if (cropped is! List<int>) return;
  final small = base64Encode(await shrinkFace(Uint8List.fromList(cropped)));
  for (final c in await db.allChildrenRaw()) {
    if (c.deletedAt == null) await service.saveFace(c.id, me, small);
  }
  if (context.mounted) heartToast(context, '얼굴을 바꿨어요. 다른 폰에도 보여요.');
}

/// 가족 기록이 무거워지지 않게 가로세로 96으로 줄인다.
Future<Uint8List> shrinkFace(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 96, targetHeight: 96);
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  codec.dispose();
  return data!.buffer.asUint8List();
}

/// 이야기나 댓글에 하트 누르기
class _Like extends ConsumerWidget {
  const _Like({required this.childId, required this.target, this.size = 18});
  final String childId;
  final String target;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = editorName(ref);
    final on = ref.watch(likesProvider(childId))[target]?.contains(me) ?? false;
    return IconButton(
      tooltip: on ? '하트 빼기' : '하트 누르기',
      visualDensity: VisualDensity.compact,
      iconSize: size,
      color: on ? LifeColors.heart : LifeColors.sub,
      icon: Icon(on ? Icons.favorite : Icons.favorite_border),
      onPressed: () => ref.read(heartServiceProvider).toggleLike(childId, target, by: me),
    );
  }
}

/// 이야기(또는 앱에 바라는 점) 아래의 하트와 댓글들
class StoryTalk extends ConsumerWidget {
  const StoryTalk({
    super.key,
    required this.childId,
    required this.storyId,
    this.seen,
    required this.onReply,
  });
  final String childId;
  final String storyId;

  /// 부모의 '봤어요'
  final HeartNote? seen;

  /// '답글 달기'를 누른 댓글
  final ValueChanged<StoryComment> onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    final comments = ref.watch(commentsProvider(childId))[storyId] ?? const <StoryComment>[];
    final likes = ref.watch(likesProvider(childId))[storyId] ?? const <String>{};
    final names = [for (final w in likes) _nameOf(ref, childId, w)];
    final seen = this.seen;
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    return LifeCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  names.isNotEmpty
                      ? '${names.join(', ')} 하트를 눌렀어요'
                      : seen != null
                      ? '${seen.author}가 봤어요'
                      : '댓글 ${comments.length}',
                  style: sub,
                ),
              ),
              _Like(childId: childId, target: storyId, size: 26),
            ],
          ),
          // 댓글이 생기기 전 버전의 답장과 칭찬 카드로 보낸 답
          if (seen != null && seen.message.isNotEmpty)
            _line(context, ref, seen.author, seen.message, seen.date),
          for (final t in threads(comments)) ...[
            _comment(context, ref, t.top, isChild: isChild),
            for (final r in t.replies)
              Padding(
                padding: const EdgeInsets.only(left: 40),
                child: _comment(
                  context,
                  ref,
                  r,
                  isChild: isChild,
                  // 답글에 단 답글은 누구에게 하는 말인지 적어 준다.
                  to: r.replyTo == t.top.id
                      ? null
                      : t.replies.where((x) => x.id == r.replyTo).firstOrNull?.author,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _comment(
    BuildContext context,
    WidgetRef ref,
    StoryComment c, {
    required bool isChild,
    String? to,
  }) {
    final mine = c.author == editorName(ref);
    final liked = ref.watch(likesProvider(childId))[c.id] ?? const <String>{};
    return _line(
      context,
      ref,
      c.author,
      to == null ? c.text : '@${_nameOf(ref, childId, to)} ${c.text}',
      c.date,
      small: c.replyTo != null,
      photos: PhotoRow(childId: childId, targetId: c.id),
      like: _Like(childId: childId, target: c.id),
      actions: [
        if (liked.isNotEmpty)
          Text(
            '♥ ${[for (final w in liked) _nameOf(ref, childId, w)].join(', ')}',
            style: lifeText(AppText.label, color: LifeColors.sub),
          ),
        _action(isChild ? '답글 달기' : '답글', () => onReply(c)),
        if (mine || !isChild)
          _action('지우기', () async {
            final yes = await heartConfirm(
              context,
              isChild ? '댓글을 지울까?' : '댓글을 지울까요?',
              c.text,
              '지우기',
            );
            if (!yes || !context.mounted) return;
            await dropPhotos(ref, childId, c.id);
            await ref.read(heartServiceProvider).deleteNote(c.id);
          }),
      ],
    );
  }

  Widget _action(String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        label,
        style: lifeText(AppText.label, weight: FontWeight.w800, color: LifeColors.sub),
      ),
    ),
  );

  Widget _line(
    BuildContext context,
    WidgetRef ref,
    String who,
    String text,
    DateTime date, {
    bool small = false,
    Widget? photos,
    Widget? like,
    List<Widget> actions = const [],
  }) {
    final me = who == editorName(ref) && who != AppSettings.childRole;
    final face = TalkFace(childId: childId, who: who, size: small ? 28 : 36);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          me
              ? InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => pickMyFace(context, ref),
                  child: Semantics(label: '내 얼굴 바꾸기', child: face),
                )
              : face,
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${_nameOf(ref, childId, who)}  ',
                        style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: '${date.month}월 ${date.day}일',
                        style: lifeText(AppText.label, color: LifeColors.sub),
                      ),
                    ],
                  ),
                ),
                Text(text, style: lifeText(AppText.title, height: 1.45)),
                ?photos,
                if (actions.isNotEmpty) Wrap(spacing: AppGap.lg, children: actions),
              ],
            ),
          ),
          ?like,
        ],
      ),
    );
  }
}

/// 화면 맨 아래의 댓글 쓰는 칸
class CommentBar extends ConsumerStatefulWidget {
  const CommentBar({
    super.key,
    required this.childId,
    required this.storyId,
    required this.focus,
    this.replyTo,
    this.markSeen = true,
    required this.onDone,
  });
  final String childId;
  final String storyId;
  final FocusNode focus;
  final StoryComment? replyTo;

  /// 부모가 달면 '봤어요'도 남길지. 이야기에만 쓴다.
  final bool markSeen;

  /// 보냈거나 답글을 그만둘 때
  final VoidCallback onDone;

  @override
  ConsumerState<CommentBar> createState() => _CommentBarState();
}

class _CommentBarState extends ConsumerState<CommentBar> {
  final _text = TextEditingController();
  final _photos = PhotoDraft(max: 1);
  bool _busy = false;

  /// 사진만 보내도 된다.
  String get _say =>
      _text.text.trim().isEmpty && _photos.keys.isNotEmpty ? '사진' : _text.text.trim();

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

  Future<void> _send() async {
    if (_busy || _photos.busy || _say.isEmpty) return;
    setState(() => _busy = true);
    final ok = await heartTry(context, () async {
      final id = await ref
          .read(heartServiceProvider)
          .addComment(
            widget.childId,
            widget.storyId,
            _say,
            replyTo: widget.replyTo?.id,
            by: editorName(ref),
            isParent: widget.markSeen && !ref.read(settingsProvider).isChild,
          );
      if (mounted) await _photos.save(ref, widget.childId, id);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    _text.clear();
    _photos.clear();
    widget.focus.unfocus();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final to = widget.replyTo;
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (to != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_nameOf(ref, widget.childId, to.author)}에게 답글',
                    style: lifeText(AppText.body, weight: FontWeight.w800, color: LifeColors.lav),
                  ),
                ),
                IconButton(
                  tooltip: '답글 그만두기',
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onDone,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          if (_photos.keys.isNotEmpty || _photos.busy)
            Padding(
              padding: const EdgeInsets.only(bottom: AppGap.snug),
              child: PhotoEditRow(_photos),
            ),
          Row(
            children: [
              TalkFace(childId: widget.childId, who: editorName(ref), size: 32),
              IconButton(
                tooltip: '사진 넣기',
                visualDensity: VisualDensity.compact,
                color: LifeColors.lav,
                onPressed: _photos.full || _photos.busy
                    ? null
                    : () => pickPhoto(context, ref, _photos),
                icon: const Icon(Icons.add_photo_alternate_outlined),
              ),
              Expanded(
                child: TextField(
                  key: const Key('comment'),
                  controller: _text,
                  focusNode: widget.focus,
                  contentInsertionConfiguration: pastePhotos(context, ref, _photos),
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 300,
                  style: lifeText(AppText.title),
                  decoration: InputDecoration(
                    hintText: isChild ? '댓글을 써 봐' : '댓글 달기',
                    counterText: '',
                    isDense: true,
                  ),
                ),
              ),
              IconButton(
                tooltip: '댓글 보내기',
                color: LifeColors.lav,
                onPressed: _busy || _photos.busy || _say.isEmpty ? null : _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
