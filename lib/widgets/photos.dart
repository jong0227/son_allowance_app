import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../practice.dart';
import '../providers/heart_provider.dart';
import '../providers/photo_provider.dart';
import '../screens/heart/heart_widgets.dart';
import '../services/photo_store.dart';
import '../theme/app_theme.dart';

// 이야기·댓글·바라는 점에 사진 붙이기. 사진첩, 카메라, 키보드 붙여넣기 세 가지로 넣는다.

/// 쓰는 동안 붙여 둔 사진. 글을 저장한 다음에 [save]로 함께 남긴다.
class PhotoDraft extends ChangeNotifier {
  PhotoDraft({this.max = 3, List<String> keys = const []}) : keys = [...keys], _before = [...keys];
  final int max;
  final List<String> keys;
  final List<String> _before;
  final Map<String, Uint8List> _new = {};
  bool _busy = false;
  bool _gone = false;

  bool get busy => _busy;
  bool get full => keys.length >= max;
  bool get dirty => keys.join() != _before.join();

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }

  /// 줄여서 붙인다. 읽을 수 없는 파일이면 false.
  Future<bool> add(Uint8List bytes) async {
    if (full || _busy) return true;
    _busy = true;
    notifyListeners();
    var ok = true;
    try {
      final jpg = await shrinkPhoto(bytes);
      final key = const Uuid().v4();
      _new[key] = jpg;
      keys.add(key);
    } catch (_) {
      ok = false;
    }
    _busy = false;
    if (!_gone) notifyListeners();
    return ok;
  }

  void remove(String key) {
    keys.remove(key);
    _new.remove(key);
    notifyListeners();
  }

  void clear() {
    keys.clear();
    _new.clear();
    notifyListeners();
  }

  Future<void> save(WidgetRef ref, String childId, String targetId) async {
    if (!dirty) return;
    final store = ref.read(photoStoreProvider);
    final service = ref.read(heartServiceProvider);
    final by = editorName(ref);
    for (final MapEntry(:key, :value) in _new.entries) {
      await store.put(key, value);
    }
    await service.savePhotos(childId, targetId, keys, by: by);
    for (final key in _before.where((k) => !keys.contains(k))) {
      await store.drop(key);
    }
  }
}

/// 지운 글에 붙어 있던 사진도 지운다.
Future<void> dropPhotos(WidgetRef ref, String childId, String targetId) async {
  final keys = ref.read(photosProvider(childId))[targetId];
  if (keys == null) return;
  final store = ref.read(photoStoreProvider);
  await ref.read(heartServiceProvider).savePhotos(childId, targetId, [], by: editorName(ref));
  for (final k in keys) {
    await store.drop(k);
  }
}

Future<void> _attach(BuildContext context, WidgetRef ref, PhotoDraft draft, Uint8List bytes) async {
  if (ref.read(practiceProvider) != null) {
    return heartToast(context, '체험에서는 사진을 넣지 않아요.');
  }
  if (!await draft.add(bytes) && context.mounted) heartToast(context, '이 사진은 읽을 수 없어요.');
}

/// 글 쓰는 칸에 키보드로 붙여넣은 그림(갤럭시 키보드의 클립보드 등)을 받는다.
ContentInsertionConfiguration pastePhotos(BuildContext context, WidgetRef ref, PhotoDraft draft) =>
    ContentInsertionConfiguration(
      onContentInserted: (c) {
        final data = c.data;
        if (data != null) _attach(context, ref, draft, data);
      },
    );

Future<void> pickPhoto(BuildContext context, WidgetRef ref, PhotoDraft draft) async {
  if (ref.read(practiceProvider) != null) {
    return heartToast(context, '체험에서는 사진을 넣지 않아요.');
  }
  ImageSource? from;
  await showHeartSheet(
    context,
    Builder(
      builder: (c) => Row(
        children: [
          for (final (source, label, icon) in const [
            (ImageSource.gallery, '사진첩에서', Icons.photo_library_outlined),
            (ImageSource.camera, '사진 찍기', Icons.photo_camera_outlined),
          ]) ...[
            if (source == ImageSource.camera) const SizedBox(width: AppGap.cozy),
            Expanded(
              child: LifeCard(
                color: LifeColors.heartBgTop,
                padding: const EdgeInsets.symmetric(vertical: 24),
                onTap: () {
                  from = source;
                  Navigator.pop(c);
                },
                child: Column(
                  children: [
                    Icon(icon, size: 40, color: LifeColors.lav),
                    const SizedBox(height: AppGap.sm),
                    Text(label, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
  if (from == null) return;
  try {
    // 큰 원본을 통째로 읽지 않게 먼저 조금 줄여 받는다.
    final x = await ImagePicker().pickImage(source: from!, maxWidth: 1600, maxHeight: 1600);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (context.mounted) await _attach(context, ref, draft, bytes);
  } on PlatformException {
    if (context.mounted) heartToast(context, '사진을 가져오지 못했어요.');
  }
}

/// 쓰는 화면: 붙인 사진들과 '사진 넣기'
/// 글 칸 안에 넣는 사진 단추. 자리를 따로 차지하지 않는다.
class PhotoAddButton extends ConsumerWidget {
  const PhotoAddButton(this.draft, {super.key});
  final PhotoDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: '사진 넣기',
    onPressed: draft.full || draft.busy ? null : () => pickPhoto(context, ref, draft),
    icon: const Icon(Icons.add_photo_alternate_outlined, color: LifeColors.lav, size: 28),
  );
}

class PhotoEditRow extends ConsumerWidget {
  const PhotoEditRow(this.draft, {super.key, this.adder = true});
  final PhotoDraft draft;

  /// 빈 '사진 넣기' 칸을 보여 줄지. 글 칸에 [PhotoAddButton]이 있으면 끈다.
  final bool adder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => Wrap(
      spacing: AppGap.sm,
      runSpacing: AppGap.sm,
      children: [
        for (final k in draft.keys)
          Stack(
            children: [
              switch (draft._new[k]) {
                final Uint8List jpg => _frame(Image.memory(jpg, fit: BoxFit.cover)),
                null => _Thumb(k),
              },
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  tooltip: '사진 빼기',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(backgroundColor: Colors.white70),
                  onPressed: () => draft.remove(k),
                  icon: const Icon(Icons.close, size: 16, color: LifeColors.ink),
                ),
              ),
            ],
          ),
        if (draft.busy)
          _frame(const Center(child: CircularProgressIndicator()))
        else if (adder && !draft.full)
          Semantics(
            button: true,
            label: '사진 넣기',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => pickPhoto(context, ref, draft),
              child: _frame(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_photo_alternate_outlined, color: LifeColors.lav, size: 28),
                    Text('사진 넣기', style: lifeText(AppText.label, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

const _side = 84.0;

Widget _frame(Widget child) => Container(
  width: _side,
  height: _side,
  clipBehavior: Clip.antiAlias,
  decoration: BoxDecoration(
    color: LifeColors.heartBgTop,
    borderRadius: BorderRadius.circular(AppRadius.md),
  ),
  child: child,
);

class _Thumb extends ConsumerWidget {
  const _Thumb(this.photo);
  final String photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _frame(_Picture(photo, fit: BoxFit.cover));
}

/// 사진 한 장. 아직 못 받았으면 눌러서 다시 받는다.
class _Picture extends ConsumerWidget {
  const _Picture(this.photo, {required this.fit});
  final String photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(photoProvider(photo));
    if (p.isLoading) return const Center(child: CircularProgressIndicator());
    final jpg = p.valueOrNull;
    if (jpg != null) {
      return Image.memory(jpg, fit: fit, gaplessPlayback: true, semanticLabel: '붙인 사진');
    }
    return InkWell(
      onTap: () => ref.invalidate(photoProvider(photo)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.refresh, color: LifeColors.sub),
          Text('다시 받기', style: lifeText(AppText.label, color: LifeColors.sub)),
        ],
      ),
    );
  }
}

/// 읽는 화면: 붙인 사진들. 누르면 크게 본다. 없으면 아무것도 나오지 않는다.
class PhotoRow extends ConsumerWidget {
  const PhotoRow({super.key, required this.childId, required this.targetId});
  final String childId, targetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(photosProvider(childId))[targetId] ?? const <String>[];
    if (keys.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppGap.sm),
      child: Wrap(
        spacing: AppGap.sm,
        runSpacing: AppGap.sm,
        children: [
          for (final (i, k) in keys.indexed)
            GestureDetector(
              onTap: ref.watch(photoProvider(k)).valueOrNull == null
                  ? null
                  : () => showDialog<void>(context: context, builder: (_) => _Big(keys, i)),
              child: _Thumb(k),
            ),
        ],
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.keys, this.start);
  final List<String> keys;
  final int start;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: Colors.black,
    child: SafeArea(
      child: Stack(
        children: [
          PageView(
            controller: PageController(initialPage: start),
            children: [
              for (final k in keys)
                InteractiveViewer(
                  maxScale: 5,
                  child: Center(child: _Picture(k, fit: BoxFit.contain)),
                ),
            ],
          ),
          Positioned(
            right: 4,
            top: 4,
            child: IconButton(
              tooltip: '닫기',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}
