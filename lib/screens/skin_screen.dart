import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/settings_provider.dart';
import '../providers/skin_provider.dart';
import '../services/skin_package.dart';
import '../theme/app_theme.dart';
import '../widgets/parent_passcode_dialog.dart';
import 'heart/heart_widgets.dart';

/// 스킨에 든 것을 한 줄로
String skinSummary(SkinInfo s) => [
  if (s.friends.isNotEmpty) '하트 친구 ${s.friends.length}명',
  if (s.hasMoney) '용돈 캐릭터',
  if (s.tierCount > 0) '저축 등급 ${s.tierCount}개',
].join(' · ');

/// 아이 폰에서 스킨을 보내거나 지울 때는 부모 암호가 맞아야 한다. 적용하고 바꾸는 것은 그냥 된다.
Future<bool> _parentOk(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsProvider);
  if (!settings.isChild || settings.hasParentPasscode) return askParentPasscode(context, ref);
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('부모 암호가 필요해요'),
      content: const Text('엄마나 아빠 폰의 설정에서 부모 암호를 먼저 정해 주세요. 그다음 여기서 다시 눌러 주세요.'),
      actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('확인'))],
    ),
  );
  return false;
}

/// 설정 > 스킨
class SkinPage extends ConsumerStatefulWidget {
  const SkinPage({super.key});

  @override
  ConsumerState<SkinPage> createState() => _SkinPageState();
}

class _SkinPageState extends ConsumerState<SkinPage> {
  bool _busy = false;

  Future<void> _pick() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    final path = picked?.files.single.path;
    if (path == null || !mounted) return;
    setState(() => _busy = true);
    await openSkinFile(context, File(path));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send(ActiveSkin skin) async {
    if (!await _parentOk(context, ref)) return;
    await Share.shareXFiles([XFile(skin.zip.path, mimeType: 'application/zip')]);
  }

  /// 스킨 그림을 만들 때 AI에게 붙여 넣을 글
  Future<void> _copyGuide() async {
    final guide = await rootBundle.loadString('assets/skin_guide.txt');
    await Clipboard.setData(ClipboardData(text: guide));
    if (mounted) heartToast(context, '지침을 복사했어요. ChatGPT에 붙여 넣으세요.');
  }

  /// 남겨 둔 스킨으로 바꾼다. null이면 기본 그림.
  Future<void> _use(ActiveSkin? skin) async {
    final skins = ref.read(skinProvider.notifier);
    await (skin == null ? skins.clear() : skins.use(skin));
    if (mounted) {
      heartToast(context, skin == null ? '기본 그림으로 바꿨어요.' : '‘${skin.info.name}’ 스킨으로 바꿨어요!');
    }
  }

  Future<void> _remove(ActiveSkin skin) async {
    if (!await _parentOk(context, ref) || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('‘${skin.info.name}’ 스킨을 지울까요?'),
        content: const Text('이 폰에서만 지워요. 다시 쓰려면 스킨 파일을 한 번 더 열어야 해요. 기록은 그대로예요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('지우기')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(skinProvider.notifier).remove(skin);
    if (mounted) heartToast(context, '스킨을 지웠어요.');
  }

  /// 고를 수 있는 그림 한 줄. [skin]이 null이면 기본 그림.
  Widget _choice(ActiveSkin? skin, {required bool on}) {
    final name = skin?.info.name ?? '기본 그림';
    return LifeCard(
      key: ValueKey(skin?.dir ?? 'basic'),
      onTap: on ? null : () => _use(skin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                on ? Icons.check_circle : Icons.circle_outlined,
                semanticLabel: on ? '쓰는 중' : '고르기',
                color: on ? LifeColors.ink : LifeColors.sub,
              ),
              const SizedBox(width: AppGap.sm),
              Expanded(
                child: Text(name, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
              ),
              if (skin != null)
                PopupMenuButton<VoidCallback>(
                  tooltip: '$name 더 보기',
                  onSelected: (run) => run(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: () => _send(skin), child: const Text('다른 폰으로 보내기')),
                    PopupMenuItem(value: () => _remove(skin), child: const Text('이 폰에서 지우기')),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppGap.xs),
          Text(
            skin == null ? '여우와 동물 친구, 블록 탐험가가 나와요.' : skinSummary(skin.info),
            style: lifeText(AppText.bodyLg, color: LifeColors.sub, height: 1.5),
          ),
          if (skin != null) ...[
            const SizedBox(height: AppGap.sm),
            _SkinArt(info: skin.info, all: false, image: (path) => FileImage(skin.file(path))),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skin = ref.watch(activeSkinProvider);
    final saved = ref.watch(savedSkinsProvider).valueOrNull ?? [?skin];
    return HeartSubPage(
      title: '스킨',
      child: HeartBody(
        children: [
          _choice(null, on: skin == null),
          for (final s in saved) _choice(s, on: s.dir == skin?.dir),
          PillButton(_busy ? '파일을 살펴보고 있어요…' : '파일에서 불러오기', onPressed: _busy ? null : _pick),
          if (!ref.watch(settingsProvider.select((s) => s.isChild)))
            PillButton('GPT에게 줄 그림 지침 복사', dark: false, onPressed: _copyGuide),
          LifeCard(
            color: LifeColors.warm,
            child: Text(
              '· 한 번 적용한 스킨은 여기에 남아요. 누르면 언제든 다시 바꿀 수 있어요.\n'
              '· 이름이 같은 스킨을 적용하면 새 것으로 바뀌어요.\n'
              '· 카톡이나 Quick Share로 받은 스킨 파일을 누르고 Lifecraft를 골라도 돼요.\n'
              '· 스킨은 이 폰에만 적용돼요. 다른 폰에는 파일을 보내서 따로 적용해 주세요.\n'
              '· 그림만 바뀌고 하트, 용돈, 이야기 기록은 그대로예요.\n'
              '· 앱을 지우면 스킨도 모두 지워져요. 원래 파일을 보관해 주세요.\n'
              '· 다른 사람이 만든 캐릭터가 들어 있으면 가족끼리만 써 주세요.',
              style: lifeText(AppText.body, height: 1.6, color: warmInk),
            ),
          ),
        ],
      ),
    );
  }
}

/// 스킨 파일을 검사하고 미리보기를 연다. 이상하면 까닭을 알리고 쓰던 그림을 그대로 둔다.
Future<void> openSkinFile(BuildContext context, File file) async {
  try {
    final skin = await readSkin(file);
    if (context.mounted) await openHeartPage(context, SkinPreviewPage(skin: skin));
  } on SkinError catch (e) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('스킨을 열 수 없어요'),
        content: Text('${e.message}\n\n지금 쓰는 그림은 그대로예요.'),
        actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('확인'))],
      ),
    );
  }
}

/// 적용하기 전에 보는 화면
class SkinPreviewPage extends ConsumerStatefulWidget {
  const SkinPreviewPage({super.key, required this.skin});
  final SkinPackage skin;

  @override
  ConsumerState<SkinPreviewPage> createState() => _SkinPreviewPageState();
}

class _SkinPreviewPageState extends ConsumerState<SkinPreviewPage> {
  bool _busy = false;

  Future<void> _apply() async {
    setState(() => _busy = true);
    try {
      await ref.read(skinProvider.notifier).apply(widget.skin);
      if (!mounted) return;
      heartToast(context, '새 그림으로 바꿨어요!');
      Navigator.of(context).pop();
    } on SkinError catch (e) {
      if (mounted) heartToast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.skin.info;
    return HeartSubPage(
      title: '스킨 미리보기',
      child: Column(
        children: [
          Expanded(
            child: HeartBody(
              children: [
                LifeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(info.name),
                      const SizedBox(height: AppGap.xs),
                      Text(
                        [
                          skinSummary(info),
                          if (info.friends.isNotEmpty)
                            info.replace ? '하트 화면에 이 친구들만 나와요.' : '여우와 동물 친구도 함께 나와요.',
                          '기록은 바뀌지 않아요.',
                        ].join('\n'),
                        style: lifeText(AppText.bodyLg, color: LifeColors.sub, height: 1.5),
                      ),
                    ],
                  ),
                ),
                _SkinArt(info: info, image: (path) => MemoryImage(widget.skin.images[path]!)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: PillButton('적용하기', onPressed: _busy ? null : _apply),
            ),
          ),
        ],
      ),
    );
  }
}

/// 스킨에 든 그림들. [all]이 아니면 대표 그림만 보여 준다.
class _SkinArt extends StatelessWidget {
  const _SkinArt({required this.info, required this.image, this.all = true});
  final SkinInfo info;
  final ImageProvider Function(String path) image;
  final bool all;

  Widget _pic(BuildContext context, String path, double size) => Image(
    image: ResizeImage(
      image(path),
      width: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      policy: ResizeImagePolicy.fit,
    ),
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
  );

  @override
  Widget build(BuildContext context) {
    Widget wrap(Iterable<String> paths, double size) => Wrap(
      spacing: AppGap.sm,
      runSpacing: AppGap.sm,
      children: [for (final path in paths) _pic(context, path, size)],
    );
    final money = info.files.keys.where((f) => f.startsWith('money/'));
    final tiers = info.files.keys.where((f) => f.startsWith('tiers/'));
    if (!all) {
      return wrap([
        for (final f in info.friends) info.friendFile(f.key, 'normal'),
        if (info.hasMoney) 'money/normal.png',
        if (info.friends.isEmpty && !info.hasMoney) ...tiers.take(6),
      ], 52);
    }
    Widget card(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AppGap.md),
      child: LifeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(title),
            const SizedBox(height: AppGap.sm),
            child,
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in info.friends)
          card(
            f.name,
            wrap([
              for (final face in skinFaces)
                if (info.files.containsKey('heart/${f.key}/$face.png')) 'heart/${f.key}/$face.png',
            ], 52),
          ),
        if (money.isNotEmpty) card('용돈 캐릭터', wrap(money, 72)),
        if (tiers.isNotEmpty) card('저축 등급', wrap(tiers, 40)),
      ],
    );
  }
}

/// 다른 앱에서 'Lifecraft로 열기'로 넘어온 스킨을 집어 미리보기를 연다.
/// 앱을 새로 열 때와 뒤에 있던 앱이 앞으로 올 때 확인한다. 잠금을 푼 뒤의 화면을 감싼다.
class SkinInbox extends ConsumerStatefulWidget {
  const SkinInbox({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SkinInbox> createState() => _SkinInboxState();
}

class _SkinInboxState extends ConsumerState<SkinInbox> {
  late final AppLifecycleListener _life;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      final inbox = await ref.read(skinInboxProvider)();
      if (!await inbox.exists()) return;
      // 먼저 옮겨 두어 같은 파일을 두 번 열지 않는다.
      final file = await inbox.rename('${inbox.path}.open');
      if (mounted) await openSkinFile(context, file);
      await file.delete();
    } on FileSystemException {
      // 못 읽으면 설정 > 스킨에서 고를 수 있다.
    } catch (e) {
      debugPrint('skin inbox: $e');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
