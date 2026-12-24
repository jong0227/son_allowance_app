import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';

/// 정해 둔 할 일 말고 그날 특별히 한 일을 적는 창("게임하기 전에 방 정리 먼저 했어").
Future<void> showDidSheet(BuildContext context, String childId, DateTime date, {int? power}) =>
    showHeartSheet(context, _DidSheet(childId: childId, date: date, power: power));

/// 한 번 누르면 그날 한 일로 남고, 다시 누르면 지워진다.
Future<void> toggleDid(
  BuildContext context,
  WidgetRef ref,
  String childId,
  DateTime date,
  HeartNote past, {
  bool undo = true,
}) async {
  final added = await toggleDidText(
    context,
    ref,
    childId,
    date,
    past.message,
    past.power,
    undo: undo,
  );
  if (added && context.mounted) popDone(context, past.message);
}

/// 새로 적었으면 true
Future<bool> toggleDidText(
  BuildContext context,
  WidgetRef ref,
  String childId,
  DateTime date,
  String message,
  int? power, {
  bool undo = true,
}) async {
  final today = ref
      .read(didsProvider(childId))
      .where((n) => dayOf(n.date) == dayOf(date) && n.message == message)
      .firstOrNull;
  final service = ref.read(heartServiceProvider);
  final by = editorName(ref);
  Future<void> add() => service.addDid(childId, date, message: message, power: power, by: by);
  final ok = await heartTry(context, () => today != null ? service.removeDid(today.id) : add());
  if (!ok) return false;
  if (today == null) {
    HapticFeedback.lightImpact();
    // 방금 지웠다는 안내가 남아 있으면 이야기 쓰기의 단추를 가린다.
    if (context.mounted) ScaffoldMessenger.of(context).removeCurrentSnackBar();
    return true;
  } else if (undo && context.mounted) {
    // 잘못 눌러 지운 글을 다시 쓰지 않아도 되게
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('지웠어'),
          persist: false,
          action: SnackBarAction(label: '되돌리기', onPressed: () => heartTry(context, add)),
        ),
      );
  }
  return false;
}

class _DidSheet extends ConsumerStatefulWidget {
  const _DidSheet({required this.childId, required this.date, this.power});
  final String childId;
  final DateTime date;
  final int? power;

  @override
  ConsumerState<_DidSheet> createState() => _DidSheetState();
}

class _DidSheetState extends ConsumerState<_DidSheet> {
  final _text = TextEditingController();

  /// 직접 고른 힘. 고르기 전에는 글을 보고 어울리는 힘을 골라 둔다.
  late int? _power = widget.power;
  late bool _chosen = widget.power != null;
  bool _busy = false;

  /// 창이 열려 있는 동안에는 체크를 풀어도 목록에서 사라지지 않게 붙잡아 둔다.
  final _rows = <String, HeartNote>{};

  static const _examples = ['놀기 전에 할 일 먼저 했어', '내가 쓴 물건 스스로 치웠어', '동생을 도와줬어'];

  @override
  void initState() {
    super.initState();
    _text.addListener(
      () => setState(() {
        if (!_chosen) _power = guessPower(_text.text)?.no;
      }),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .addDid(
            widget.childId,
            widget.date,
            message: _text.text,
            power: _power,
            by: editorName(ref),
          ),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    HapticFeedback.lightImpact();
    heartToast(context, '적었어! 다음에는 한 번만 누르면 돼');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    for (final n in ref.watch(recentDidsProvider(widget.childId)).take(8)) {
      _rows.putIfAbsent(n.message, () => n);
    }
    final recent = _rows.values;
    final done = {
      for (final n in ref.watch(didsProvider(widget.childId)))
        if (dayOf(n.date) == dayOf(widget.date)) n.message,
    };
    final head = lifeText(AppText.title, weight: FontWeight.w800);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('또 어떤 일을 했어?', style: lifeText(AppText.heading, weight: FontWeight.w800)),
        const SizedBox(height: AppGap.md),
        if (recent.isNotEmpty) ...[
          Text('전에 했던 일 (누르면 바로 적혀)', style: head),
          const SizedBox(height: AppGap.sm),
          for (final n in recent) ...[
            Semantics(
              checked: done.contains(n.message),
              child: LifeCard(
                color: LifeColors.fog,
                radius: AppRadius.md,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                onTap: () => toggleDid(context, ref, widget.childId, widget.date, n, undo: false),
                child: Row(
                  children: [
                    PixelIcon(HeartPower.of(n.power)?.icon ?? 'day_record', size: PixelSize.sm),
                    const SizedBox(width: AppGap.sm),
                    Expanded(
                      child: Text(
                        n.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: AppGap.sm),
                    PowerTag(n.power),
                    const SizedBox(width: AppGap.sm),
                    TickMark(done.contains(n.message)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppGap.snug),
          ],
          const SizedBox(height: AppGap.cozy),
          Text('새로 적기', style: head),
          const SizedBox(height: AppGap.sm),
        ],
        TextField(
          controller: _text,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          style: lifeText(AppText.titleLg),
          decoration: const InputDecoration(hintText: '예) 게임하기 전에 방 정리 먼저 했어', counterText: ''),
        ),
        if (recent.isEmpty) ...[
          const SizedBox(height: AppGap.sm),
          Wrap(
            spacing: AppGap.snug,
            children: [
              for (final e in _examples)
                ActionChip(
                  label: Text(e),
                  backgroundColor: LifeColors.heartBgTop,
                  side: BorderSide.none,
                  onPressed: () => _text.value = TextEditingValue(
                    text: e,
                    selection: TextSelection.collapsed(offset: e.length),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppGap.md),
        Text('어떤 힘을 썼어?', style: head),
        const SizedBox(height: AppGap.sm),
        PowerPicker(
          value: _power,
          onChanged: (v) => setState(() {
            _power = v;
            _chosen = true;
          }),
        ),
        const SizedBox(height: AppGap.lg),
        PillButton('적기', onPressed: _busy || _text.text.trim().isEmpty ? null : _add),
      ],
    );
  }
}
