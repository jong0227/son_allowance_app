import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';

// 하트 모드 화면들이 같이 쓰는 부품.

/// 하트 모드는 밝은 화면만 있다(DESIGN-BRIEF 4장). 폰이 다크모드여도 글자가 묻히지 않게 고정.
/// 입력칸·칩·아래 메뉴 색은 용돈 모드의 베이지·파랑 대신 하트 모드 색으로 바꾼다.
final heartTheme = _heartTheme();

ThemeData _heartTheme() {
  final base = buildLightTheme();
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: LifeColors.lav,
      secondaryContainer: LifeColors.heartBgTop,
      onSecondaryContainer: LifeColors.ink,
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      fillColor: LifeColors.fog,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: const BorderSide(color: LifeColors.lav, width: 2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: LifeColors.fog,
      selectedColor: LifeColors.heartBgTop,
      checkmarkColor: LifeColors.lav,
      side: BorderSide.none,
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => lifeText(
          AppText.caption,
          weight: FontWeight.w700,
          color: s.contains(WidgetState.selected) ? LifeColors.ink : LifeColors.sub,
        ),
      ),
    ),
  );
}

const weekdayNames = ['월', '화', '수', '목', '금', '토', '일'];
String weekdayOf(DateTime d) => weekdayNames[d.weekday - 1];
String dayLabel(DateTime d) => '${d.month}월 ${d.day}일 ${weekdayOf(d)}요일';

/// 따뜻한 바탕(LifeColors.warm) 위의 진한 주황 글자
const warmInk = Color(0xFF93471A);

TextStyle lifeText(
  double size, {
  FontWeight weight = FontWeight.w600,
  Color color = LifeColors.ink,
  double? height,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: -0.3,
);

void heartToast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..clearSnackBars()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(milliseconds: 1400),
      behavior: SnackBarBehavior.floating,
    ),
  );

/// 거절된 일(하트 규칙)은 이유를 그대로 보여 준다. 성공하면 true.
Future<bool> heartTry(BuildContext context, Future<void> Function() work) async {
  try {
    await work();
    return true;
  } on HeartRefused catch (e) {
    if (context.mounted) heartToast(context, e.message);
  } on HeartDayLocked catch (e) {
    if (context.mounted) heartToast(context, '$e');
  }
  return false;
}

/// 제안을 미룰 때 보내는 답. 이 답이 붙은 제안은 가족회의에 다시 나온다.
const suggestLaterReply = '좋은 생각이야. 가족회의에서 같이 이야기하자.';

String editorName(WidgetRef ref) => ref.read(settingsProvider).deviceOwner ?? '';

/// 흰 카드
class LifeCard extends StatelessWidget {
  const LifeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppGap.md),
    this.color = Colors.white,
    this.onTap,
    this.radius = AppRadius.lg,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// 검정 알약 버튼(주 동작)과 연회색 알약 버튼
class PillButton extends StatelessWidget {
  const PillButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.dark = true,
    this.small = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool dark;
  final bool small;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: dark ? LifeColors.ink : LifeColors.fog,
      foregroundColor: dark ? Colors.white : LifeColors.ink,
      disabledBackgroundColor: LifeColors.line,
      disabledForegroundColor: LifeColors.sub,
      shape: const StadiumBorder(),
      minimumSize: Size(0, small ? 36 : 48),
      padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: small ? AppText.body : AppText.title,
        fontWeight: FontWeight.w700,
      ),
    ),
    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
      ),
      ?trailing,
    ],
  );
}

class LifeBar extends StatelessWidget {
  const LifeBar(this.value, {super.key, this.color = LifeColors.fire, this.height = 6});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.xs),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1).toDouble(),
      minHeight: height,
      color: color,
      backgroundColor: LifeColors.line,
    ),
  );
}

/// 하트 수. 빨간 분홍은 하트에만 쓴다.
class HeartCount extends StatelessWidget {
  const HeartCount(this.count, {super.key, this.size = AppText.bodyLg, this.icon = 18});
  final int count;
  final double size;
  final double icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelIcon('heart_full', size: icon, semanticLabel: '하트'),
      const SizedBox(width: AppGap.xs),
      Text(
        '$count',
        style: lifeText(size, weight: FontWeight.w900, color: LifeColors.heart),
      ),
    ],
  );
}

/// 동그란 체크 표시
class TickMark extends StatelessWidget {
  const TickMark(this.on, {super.key});
  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? LifeColors.fire : Colors.white,
      border: Border.all(color: on ? LifeColors.fire : const Color(0xFFC9CBD8), width: 2),
    ),
    child: on ? const Icon(Icons.check, size: 15, color: LifeColors.ink) : null,
  );
}

/// 화면 본문. 넓은 화면(폴드 펼침)에서 줄이 너무 길어지지 않게 가운데로 모은다.
class HeartBody extends StatelessWidget {
  const HeartBody({super.key, required this.children, this.gap = AppGap.lg});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: gap), w],
          ],
        ),
      ),
    ),
  );
}

/// 여섯 가지 힘 고르기(하나, 다시 누르면 풀림)
class PowerPicker extends StatelessWidget {
  const PowerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.options,
    this.counts,
  });
  final int? value;
  final ValueChanged<int?> onChanged;
  final List<HeartPower>? options;

  /// 힘 번호 → 개수. 주면 이름 옆에 보여 준다.
  final Map<int, int>? counts;

  @override
  Widget build(BuildContext context) {
    final list = options ?? HeartPower.values;
    return Column(
      children: [
        for (var r = 0; r < list.length; r += 3) ...[
          if (r > 0) const SizedBox(height: AppGap.sm),
          Row(
            children: [
              for (var i = r; i < r + 3; i++) ...[
                if (i > r) const SizedBox(width: AppGap.sm),
                Expanded(child: i < list.length ? _cell(list[i]) : const SizedBox.shrink()),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _cell(HeartPower p) {
    final on = p.no == value;
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? LifeColors.heartBgTop : LifeColors.fog,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: on ? LifeColors.lav : Colors.transparent, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(on ? null : p.no),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                PixelIcon(p.icon, size: PixelSize.sm),
                const SizedBox(height: AppGap.xs),
                Text(
                  p.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(AppText.label, weight: FontWeight.w700),
                ),
                if (counts != null)
                  Text(
                    '${counts![p.no] ?? 0}장',
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 화면 안의 작은 탭. 고른 칸이 검정.
class HeartTabs extends StatelessWidget {
  const HeartTabs({super.key, required this.labels, required this.value, required this.onChanged});
  final List<String> labels;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.all(AppGap.xs),
    child: Row(
      children: [
        for (final (i, t) in labels.indexed)
          Expanded(
            child: Semantics(
              selected: i == value,
              button: true,
              child: LifeCard(
                radius: AppRadius.md,
                color: i == value ? LifeColors.ink : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                onTap: () => onChanged(i),
                child: Text(
                  t,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: lifeText(
                    AppText.body,
                    weight: FontWeight.w800,
                    color: i == value ? Colors.white : LifeColors.sub,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

Future<bool> heartConfirm(
  BuildContext context,
  String title,
  String body,
  String yes, {
  String no = '취소',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => Theme(
        data: heartTheme,
        child: AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(no)),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(yes)),
          ],
        ),
      ),
    ) ??
    false;

/// 글을 쓰는 전체 화면. 쓰던 글이 있으면 실수로 닫히지 않게 한 번 묻는다.
class HeartFormPage extends StatelessWidget {
  const HeartFormPage({
    super.key,
    required this.title,
    required this.children,
    required this.action,
    required this.onAction,
    required this.dirty,
  });
  final String title;
  final List<Widget> children;
  final String action;
  final VoidCallback? onAction;
  final bool dirty;

  Future<void> _askLeave(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => Theme(
        data: heartTheme,
        child: AlertDialog(
          title: const Text('쓰던 내용을 지우고 나갈까요?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('나가기')),
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('계속 쓰기')),
          ],
        ),
      ),
    );
    if (leave == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: heartTheme,
    child: PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askLeave(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: HeartBody(children: children)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SizedBox(
                    width: double.infinity,
                    child: PillButton(action, onPressed: onAction),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> openHeartPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

Future<void> showHeartSheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  constraints: const BoxConstraints(maxWidth: 600),
  builder: (c) => Theme(
    data: heartTheme,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.85),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 20 + MediaQuery.paddingOf(c).bottom),
        child: child,
      ),
    ),
  ),
);

/// 화면 가득 축하. 자주 나오지 않게 정해진 때만 쓴다(PLAN 1-1장).
Future<void> showCheer(
  BuildContext context, {
  required String small,
  required String big,
  Widget? extra,
  String button = '좋아!',
}) => showDialog<void>(
  context: context,
  builder: (c) => Theme(
    data: heartTheme,
    child: Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(AppGap.xxl),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(c)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        // 카드가 펼쳐지는 느낌
        builder: (_, v, child) => Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateX((1 - v) * -1.2),
          child: Opacity(opacity: v.clamp(0, 1).toDouble(), child: child),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppGap.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Fox(FoxFace.cheer, size: 140),
              const SizedBox(height: AppGap.md),
              Text(
                small,
                textAlign: TextAlign.center,
                style: lifeText(AppText.titleLg, weight: FontWeight.w800, color: warmInk),
              ),
              const SizedBox(height: AppGap.sm),
              Text(
                big,
                textAlign: TextAlign.center,
                style: lifeText(AppText.numSm, weight: FontWeight.w800, height: 1.4),
              ),
              if (extra != null) ...[const SizedBox(height: AppGap.md), extra],
              const SizedBox(height: AppGap.xl),
              SizedBox(
                width: double.infinity,
                child: PillButton(button, onPressed: () => Navigator.pop(c)),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

/// 칭찬 카드 펼치기. 아이 폰이면 펼친 카드를 기억한다.
Future<void> openPraiseCard(BuildContext context, WidgetRef ref, HeartNote note) async {
  final power = HeartPower.of(note.power);
  if (ref.read(settingsProvider).isChild) {
    ref.read(openedCardsProvider.notifier).open(note.id);
  }
  await showCheer(
    context,
    small: '${note.author}의 칭찬 카드',
    big: note.message,
    extra: Column(
      children: [
        // 하트 수는 늦게 읽힐 수 있어 지켜본다(한 번만 읽으면 0으로 보여 하트가 사라진다).
        Consumer(
          builder: (_, ref, _) {
            final amounts = ref.watch(heartAmountsProvider(note.childId)).valueOrNull;
            final hearts = amounts?[note.ledgerId] ?? 0;
            return hearts == 0
                ? const SizedBox.shrink()
                : HeartCount(hearts, size: AppText.numMd, icon: PixelSize.md);
          },
        ),
        if (power != null) ...[
          const SizedBox(height: AppGap.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelIcon(power.icon, size: 18),
              const SizedBox(width: AppGap.xs),
              Text(power.label, style: lifeText(AppText.body, color: LifeColors.sub)),
            ],
          ),
        ],
      ],
    ),
    button: '닫기',
  );
}

/// 칭찬 카드 한 줄
class PraiseLine extends ConsumerWidget {
  const PraiseLine(this.note, {super.key});
  final HeartNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hearts = ref.watch(heartAmountsProvider(note.childId)).valueOrNull?[note.ledgerId] ?? 0;
    final power = HeartPower.of(note.power);
    return InkWell(
      onTap: () => openPraiseCard(context, ref, note),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            PixelIcon(power?.icon ?? 'praise_card', size: PixelSize.sm),
            const SizedBox(width: AppGap.cozy),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
                  ),
                  Text(
                    '${note.date.month}월 ${note.date.day}일 · ${note.author}',
                    style: lifeText(AppText.label, color: LifeColors.sub),
                  ),
                ],
              ),
            ),
            if (hearts > 0) HeartCount(hearts),
          ],
        ),
      ),
    );
  }
}

/// 여우 한 마리와 짧은 말(빈 화면)
class FoxNote extends StatelessWidget {
  const FoxNote(this.face, this.title, {super.key, this.body, this.action});
  final FoxFace face;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.all(AppGap.xl),
    child: Column(
      children: [
        Fox(face, size: 104),
        const SizedBox(height: AppGap.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: lifeText(AppText.titleLg, weight: FontWeight.w800),
        ),
        if (body != null) ...[
          const SizedBox(height: AppGap.xs),
          Text(
            body!,
            textAlign: TextAlign.center,
            style: lifeText(AppText.body, color: LifeColors.sub),
          ),
        ],
        if (action != null) ...[const SizedBox(height: AppGap.lg), action!],
      ],
    ),
  );
}

/// 하루의 할 일 전체. 아이는 고칠 수 있는 날만, 부모는 언제든 고친다.
class DaySheet extends ConsumerWidget {
  const DaySheet({super.key, required this.childId, required this.date, this.only});
  final String childId;
  final DateTime date;

  /// 한 가지 힘만 볼 때
  final HeartPower? only;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(heartDayViewProvider((childId: childId, date: date)));
    final isParent = !ref.watch(settingsProvider.select((s) => s.isChild));
    if (day == null) return const SizedBox(height: 120);
    final editable = !day.rest && (isParent || childCanEdit(date, DateTime.now()));
    final seen = ref.watch(seenProvider(childId))[HeartService.dayId(childId, date)];
    final groups = [
      if (only == null) ('기본 할 일', day.basics),
      for (final p in HeartPower.values)
        if (!p.byStory && (only == null || only == p)) (p.title, day.ofPower(p)),
    ].where((g) => g.$2.isNotEmpty).toList();
    final sub = lifeText(AppText.body, color: LifeColors.sub);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          only?.title ?? dayLabel(date),
          style: lifeText(AppText.heading, weight: FontWeight.w800),
        ),
        const SizedBox(height: AppGap.sm),
        if (isParent && only == null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('쉬는 날로 두기'),
            subtitle: const Text('아프거나 여행 간 날. 안 한 날로 세지 않아요.'),
            value: day.rest,
            onChanged: (v) => heartTry(
              context,
              () => ref.read(heartServiceProvider).setRest(childId, date, v, by: editorName(ref)),
            ),
          ),
        if (day.rest)
          Text('쉬는 날이에요.', style: sub)
        else if (!editable)
          Text('지난 기록은 엄마 아빠가 고칠 수 있어요.', style: sub),
        if (seen != null && only == null)
          Text('${seen.author}가 봤어요', style: lifeText(AppText.body, color: LifeColors.lav)),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('등록된 할 일이 없어요.', style: sub),
          ),
        for (final (title, tasks) in groups) ...[
          const SizedBox(height: AppGap.md),
          if (only == null)
            SectionTitle(
              title,
              trailing: Text('${day.doneIn(tasks)} / ${tasks.length}', style: sub),
            ),
          for (final t in tasks)
            InkWell(
              onTap: editable ? () => toggleTask(context, ref, childId, date, t, day) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    PixelIcon(taskIcon(t.title, power: t.power), size: PixelSize.sm),
                    const SizedBox(width: AppGap.cozy),
                    Expanded(child: Text(t.title, style: lifeText(AppText.title))),
                    TickMark(day.done.contains(t.id)),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// 체크/해제. 기본을 다 했을 때 그 주 첫날만 크게 축하하고 평소에는 짧게.
Future<void> toggleTask(
  BuildContext context,
  WidgetRef ref,
  String childId,
  DateTime date,
  DayTask task,
  DayView day,
) async {
  final service = ref.read(heartServiceProvider);
  final isChild = ref.read(settingsProvider).isChild;
  final on = !day.done.contains(task.id);
  final by = editorName(ref);
  final ok = await heartTry(
    context,
    () => on
        ? service.check(childId, date, task.id, by: by, isParent: !isChild)
        : service.uncheck(childId, date, task.id, by: by, isParent: !isChild),
  );
  if (!ok || !on || !isChild) return;
  HapticFeedback.lightImpact();
  if (task.group == 'power') return;
  if (await service.mark(childId, date) != DayMark.full) return;
  final week = await service.fullDaysInWeek(childId, date);
  if (!context.mounted) return;
  if (week == 1) {
    await showCheer(context, small: '이번 주 첫 번째!', big: '기본 할 일을\n모두 해냈어');
  } else {
    heartToast(context, '다 했다! 이번 주 해낸 날 $week일');
  }
}
