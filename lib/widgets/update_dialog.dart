import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../demo.dart';
import '../providers/settings_provider.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';

final updateServiceProvider = Provider<UpdateService>((_) => const UpdateService());

/// 앱을 열 때 새 버전을 저절로 확인할지. 시험용 앱과 개발 중에는 하지 않는다.
final autoUpdateCheckProvider = Provider<bool>((_) => kReleaseMode && !kDemo);

/// 하루에 한 번, 앱을 열었을 때 새 버전이 있으면 알린다.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate> {
  static const _key = 'updateCheckedOn';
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

  /// 다른 화면이나 창이 떠 있으면 방해하지 않는다(일기 쓰는 중, 스킨 미리보기).
  bool get _free => mounted && (ModalRoute.of(context)?.isCurrent ?? true);

  Future<void> _check() async {
    if (_busy || !_free || !ref.read(autoUpdateCheckProvider)) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (prefs.getString(_key) == today) return;
    _busy = true;
    try {
      final info = await ref.read(updateServiceProvider).check();
      if (info == null || !_free) return; // 다음에 앱을 열 때 다시 본다
      await prefs.setString(_key, today);
      if (!info.hasUpdate) await ref.read(updateServiceProvider).clean();
      if (info.hasUpdate && info.apkUrl != null && mounted) await showUpdateDialog(context, info);
    } catch (e) {
      debugPrint('update check: $e'); // 인터넷이 없으면 조용히 넘어간다
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> showUpdateDialog(BuildContext context, UpdateInfo info) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => UpdateDialog(info: info),
);

enum _Step { ask, allow, download, install, failed }

/// 새 버전 알림 → 받기 → 설치를 한 창에서 한다.
class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({super.key, required this.info});
  final UpdateInfo info;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  late final _service = ref.read(updateServiceProvider);
  late final AppLifecycleListener _life;
  _Step _step = _Step.ask;
  int _got = 0;
  int? _total;
  String? _retry;
  String _error = '';
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () {
        if (_step == _Step.allow) _start(); // 허용하고 돌아왔으면 이어서 받는다
      },
    );
    UpdateService.channel.setMethodCallHandler((call) async {
      if (call.method != 'failed') return;
      // 3은 설치 창에서 사용자가 취소한 것
      _fail(call.arguments == 3 ? '설치를 취소했어요.' : '설치하지 못했어요. 폰에 빈 공간이 있는지 보고 다시 해 주세요.');
    });
  }

  @override
  void dispose() {
    _closed = true;
    _life.dispose();
    UpdateService.channel.setMethodCallHandler(null);
    super.dispose();
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _step = _Step.failed;
      _error = message;
    });
  }

  Future<void> _start() async {
    if (_step == _Step.download || _step == _Step.install) return;
    try {
      if (!await _service.canInstall()) {
        if (mounted) setState(() => _step = _Step.allow);
        return;
      }
      if (!mounted || _step == _Step.download) return;
      setState(() {
        _step = _Step.download;
        _got = 0;
        _total = widget.info.apkBytes;
        _retry = null;
      });
      final apk = await _service.download(
        widget.info,
        cancelled: () => _closed,
        onProgress: (got, total) {
          // 화면 숫자(0.1MB)가 바뀔 때만 다시 그린다.
          if (!mounted || (_mb(got) == _mb(_got) && total == _total)) return;
          setState(() {
            _got = got;
            _total = total;
            _retry = null;
          });
        },
        onRetry: (why) {
          if (mounted) setState(() => _retry = why);
        },
      );
      if (apk == null || !mounted) return;
      setState(() => _step = _Step.install);
      await _service.install(apk);
    } on UpdateError catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('업데이트하지 못했어요. 릴리즈 페이지에서 받아 주세요.');
    }
  }

  static String _mb(int bytes) => (bytes / (1 << 20)).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final u = widget.info;
    final mb = u.apkBytes == null ? '' : ' (${(u.apkBytes! / (1 << 20)).round()}MB)';
    final later = TextButton(
      onPressed: () => Navigator.pop(context),
      child: Text(_step == _Step.download ? '그만 받기' : '나중에'),
    );
    final (title, body, actions) = switch (_step) {
      _Step.ask => (
        '새 버전이 있어요!',
        '지금 v${u.currentVersion} → 새 버전 v${u.latestVersion}$mb\n\n'
            '업데이트해도 기록은 그대로예요. 와이파이에서 받는 게 좋아요.',
        [later, FilledButton(onPressed: _start, child: const Text('업데이트'))],
      ),
      _Step.allow => (
        '처음 한 번만 허용해 주세요',
        '다음 화면에서 Lifecraft의 스위치를 켜고 뒤로 돌아오면 바로 받기 시작해요.',
        [
          later,
          FilledButton(onPressed: _service.openInstallSettings, child: const Text('허용하러 가기')),
        ],
      ),
      _Step.download => ('새 버전을 받고 있어요', null, [later]),
      _Step.install => (
        '설치하고 있어요',
        '설치하는 동안 앱이 꺼져요. 잠시 뒤 다시 열어 주세요.\n설치할지 묻는 창이 나오면 ‘업데이트’를 눌러 주세요.',
        [TextButton(onPressed: () => Navigator.pop(context), child: const Text('닫기'))],
      ),
      _Step.failed => (
        '업데이트를 마치지 못했어요',
        '$_error\n\n지금 쓰는 앱과 기록은 그대로예요.',
        [
          TextButton(
            onPressed: () =>
                launchUrl(Uri.parse(u.releaseUrl), mode: LaunchMode.externalApplication),
            child: const Text('릴리즈 페이지'),
          ),
          later,
          FilledButton(onPressed: _start, child: const Text('다시 하기')),
        ],
      ),
    };
    return PopScope(
      canPop: _step != _Step.download,
      child: AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (body != null) Text(body),
            if (_step == _Step.download) ...[
              // 아직 하나도 안 왔으면 0%로 멈춘 것처럼 보이지 않게 움직이는 막대를 보여 준다.
              LinearProgressIndicator(
                value: _got == 0 || (_total ?? 0) == 0 ? null : (_got / _total!).clamp(0, 1),
              ),
              const SizedBox(height: AppGap.sm),
              Text(
                _got == 0
                    ? '파일을 부르고 있어요'
                    : '${_mb(_got)}MB${_total == null ? '' : ' / ${_mb(_total!)}MB'}',
              ),
              if (_retry case final why?) ...[
                const SizedBox(height: AppGap.sm),
                Text('$why\n이어서 다시 받고 있어요.'),
              ],
            ],
            if (_step == _Step.install) ...[
              const SizedBox(height: AppGap.lg),
              const LinearProgressIndicator(),
            ],
          ],
        ),
        actions: actions,
      ),
    );
  }
}
