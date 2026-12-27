import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/key_box.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'buddy_screen.dart';
import 'heart_widgets.dart';

/// 두 폰에서 견주는 숫자
class _Code extends StatelessWidget {
  const _Code(this.lock);
  final String lock;

  @override
  Widget build(BuildContext context) => LifeCard(
    color: LifeColors.fog,
    child: Text(
      KeyBox.code(lock),
      textAlign: TextAlign.center,
      style: lifeText(AppText.numXl, weight: FontWeight.w900),
    ),
  );
}

/// 아이 폰: 엄마 아빠에게 켜 달라고 부탁한 뒤 기다리는 창. 인증키가 오면 저절로 바뀐다.
class KeyAskSheet extends ConsumerWidget {
  const KeyAskSheet({super.key, required this.childId, required this.onStart});
  final String childId;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(buddyOnProvider);
    final lock = ref.watch(keyAskProvider(childId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Fox(on ? FoxFace.cheer : FoxFace.encourage, size: 120)),
        const SizedBox(height: AppGap.md),
        Text(
          on ? 'AI 친구가 왔어!' : '엄마 아빠에게 부탁했어!',
          textAlign: TextAlign.center,
          style: lifeText(AppText.heading, weight: FontWeight.w900),
        ),
        const SizedBox(height: AppGap.sm),
        if (on)
          PillButton(
            '이야기하러 가기',
            onPressed: () {
              Navigator.of(context).pop();
              onStart();
            },
          )
        else ...[
          Text(
            '엄마나 아빠 폰의 칭찬하기 화면에 알림이 떠.\n이 숫자가 똑같은지 보고 눌러 달라고 하자.',
            textAlign: TextAlign.center,
            style: lifeText(AppText.bodyLg, height: 1.5),
          ),
          const SizedBox(height: AppGap.md),
          if (lock != null) _Code(lock),
          const SizedBox(height: AppGap.md),
          PillButton('닫기', dark: false, onPressed: () => Navigator.of(context).pop()),
        ],
      ],
    );
  }
}

/// 부모 폰: 아이가 AI 영어 친구를 켜 달라고 했을 때
class KeyAskCard extends ConsumerWidget {
  const KeyAskCard({super.key, required this.childId});
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(waitingKeyAskProvider(childId)) == null) return const SizedBox.shrink();
    ref.watch(buddyKeyProvider); // 창을 열었을 때 '없어요'가 잠깐 비치지 않게 미리 읽는다.
    return LifeCard(
      color: LifeColors.warm,
      onTap: () => showHeartSheet(context, _SendKey(childId)),
      child: Row(
        children: [
          const PixelIcon('act_english', size: PixelSize.md),
          const SizedBox(width: AppGap.cozy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI 영어 친구를 켜 달래요',
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800),
                ),
                Text(
                  '이 폰의 인증키를 아이 폰에서도 쓰게 할 수 있어요',
                  style: lifeText(AppText.label, color: LifeColors.sub),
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

class _SendKey extends ConsumerStatefulWidget {
  const _SendKey(this.childId);
  final String childId;

  @override
  ConsumerState<_SendKey> createState() => _SendKeyState();
}

class _SendKeyState extends ConsumerState<_SendKey> {
  bool _busy = false;

  Future<void> _send(String lock) async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref.read(keyShareProvider).send(widget.childId, lock, by: editorName(ref)),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    heartToast(context, '보냈어요. 아이 폰에서 곧 켜져요.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(waitingKeyAskProvider(widget.childId));
    final has = ref.watch(buddyKeyProvider).valueOrNull != null;
    final use = ref.watch(buddyUseProvider);
    if (lock == null) return Text('보냈거나 취소된 부탁이에요.', style: lifeText(AppText.bodyLg));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          has ? '아이 폰의 숫자와 같은가요?' : '이 폰에는 인증키가 없어요',
          style: lifeText(AppText.heading, weight: FontWeight.w900),
        ),
        const SizedBox(height: AppGap.sm),
        if (has) ...[
          _Code(lock),
          const SizedBox(height: AppGap.sm),
          Text(
            '숫자가 다르면 보내지 마세요. 인증키는 잠가서 보내고 아이 폰만 풀 수 있어요.\n'
            '한 번 보내면 다음부터는 묻지 않아요. 아이 폰에서는 ${use.dailyMax >= buddyFree ? '' : '하루 ${use.dailyMax}번, '}한 달 ${use.monthlyMax ~/ 10000}만 토큰까지 쓰고, 쓴 만큼 요금이 나와요.',
            style: lifeText(AppText.body, color: LifeColors.sub, height: 1.5),
          ),
          const SizedBox(height: AppGap.md),
          PillButton(
            _busy ? '보내는 중…' : '숫자가 같아요. 보내기',
            onPressed: _busy ? null : () => _send(lock),
          ),
        ] else ...[
          Text(
            '인증키가 있는 다른 부모 폰에서 누르거나, 이 폰에 인증키를 먼저 넣어 주세요.',
            style: lifeText(AppText.bodyLg, height: 1.5),
          ),
          const SizedBox(height: AppGap.md),
          PillButton(
            '인증키 넣으러 가기',
            onPressed: () {
              final nav = Navigator.of(context)..pop();
              nav.push(
                MaterialPageRoute<void>(builder: (_) => BuddySettingsPage(childId: widget.childId)),
              );
            },
          ),
        ],
        const SizedBox(height: AppGap.sm),
        PillButton(
          '안 보낼래요',
          dark: false,
          onPressed: () async {
            await ref.read(heartServiceProvider).clearKeyMail(widget.childId);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
