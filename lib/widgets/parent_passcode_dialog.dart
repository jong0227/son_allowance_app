import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

/// 아이 폰에서 부모만 할 수 있는 일 앞에 부른다. 부모 폰이거나 부모 암호를 정하지 않았으면 바로 true.
Future<bool> askParentPasscode(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsProvider);
  if (!settings.isChild || !settings.hasParentPasscode) return true;
  return await showDialog<bool>(context: context, builder: (_) => const _PasscodeDialog()) ?? false;
}

class _PasscodeDialog extends ConsumerStatefulWidget {
  const _PasscodeDialog();

  @override
  ConsumerState<_PasscodeDialog> createState() => _PasscodeDialogState();
}

class _PasscodeDialogState extends ConsumerState<_PasscodeDialog> {
  final _pin = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _check() {
    if (ref.read(settingsProvider.notifier).verifyParentPasscode(_pin.text)) {
      Navigator.pop(context, true);
    } else {
      _pin.clear();
      setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('부모 암호 입력'),
    content: TextField(
      controller: _pin,
      obscureText: true,
      keyboardType: TextInputType.number,
      autofocus: true,
      maxLength: 6,
      decoration: InputDecoration(labelText: '부모 암호', errorText: _wrong ? '암호가 맞지 않아요.' : null),
      onSubmitted: (_) => _check(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
      FilledButton(onPressed: _check, child: const Text('확인')),
    ],
  );
}
