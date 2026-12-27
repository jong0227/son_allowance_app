import 'dart:math' show max;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../data/heart_prompts.dart';
import '../../providers/heart_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/heart_calc.dart';
import '../../services/heart_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/character_pop.dart';
import '../../widgets/life_art.dart';
import '../../widgets/ticket_toast.dart';
import 'story_screen.dart';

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

/// 줄이 바뀔 때 낱말이 가운데서 잘리지 않게 한다("정리했구/나!").
/// 큰 글씨로 보여 주는 문장에만 쓴다.
String keepWords(String text) => text.replaceAll(RegExp(r'(?<=[가-힣])(?=[가-힣.,!?~])'), '\u2060');

/// 칭찬 카드의 색: 힘마다 (바탕, 글자). 분홍빨강은 하트 자리라 쓰지 않는다.
(Color, Color) powerColors(HeartPower? p) => switch (p) {
  null => (LifeColors.warm, warmInk),
  HeartPower.self => (const Color(0xFFFFF1C2), const Color(0xFF7A5600)),
  HeartPower.first => (const Color(0xFFDDE9FF), const Color(0xFF2B4F94)),
  HeartPower.others => (const Color(0xFFE8E2FF), const Color(0xFF57459F)),
  HeartPower.challenge => (const Color(0xFFFFE2D1), warmInk),
  HeartPower.health => (const Color(0xFFDBF3E2), const Color(0xFF1F6B45)),
  HeartPower.siblings => (const Color(0xFFD3F0F2), const Color(0xFF17636B)),
};

/// 첫마디 버튼을 누르면 글 끝에 이어 붙인다.
void insertText(TextEditingController c, String text, {bool newLine = true}) {
  final before = c.text;
  final glue = before.isEmpty || before.endsWith('\n') || before.endsWith(' ')
      ? ''
      : newLine
      ? '\n'
      : ' ';
  final next = '$before$glue$text';
  c.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: next.length),
  );
}

/// 첫마디 버튼 묶음. 한 버튼은 한 번만 들어간다(연달아 눌러 글을 채우는 장난을 막는다).
/// 그 말을 글에서 지우면 다시 누를 수 있다.
class StarterChips extends StatelessWidget {
  const StarterChips(this.starters, {super.key, required this.controller, this.color, this.leading});
  final List<String> starters;
  final TextEditingController controller;
  final Color? color;

  /// 첫마디 앞에 놓는 단추
  final Widget? leading;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (_, _) => Wrap(
      spacing: AppGap.snug,
      runSpacing: AppGap.snug,
      children: [
        ?leading,
        for (final s in starters)
          ActionChip(
            label: Text(s),
            backgroundColor: color ?? LifeColors.fog,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onPressed: controller.text.contains(starterText(s).trim())
                ? null
                : () => insertText(controller, starterText(s)),
          ),
      ],
    ),
  );
}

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

/// 아이만 하는 일. 부모가 '아이 기록'에서 누르면 하지 않고 알려만 준다.
VoidCallback asChild(BuildContext context, WidgetRef ref, VoidCallback work) => () {
  if (ref.read(settingsProvider).isChild) return work();
  heartToast(context, '보기만 할 수 있어요. 아이 폰에서 해요.');
};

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

/// 둘씩 나란히 놓는 작은 입구: 그림, 이름, 한 줄 설명
class MiniCard extends StatelessWidget {
  const MiniCard({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    required this.onTap,
  });
  final String icon, title, note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PixelIcon(icon, size: 20),
            const SizedBox(width: AppGap.snug),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lifeText(AppText.bodyLg, weight: FontWeight.w800),
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: LifeColors.sub),
          ],
        ),
        Text(
          note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: lifeText(AppText.label, color: LifeColors.sub),
        ),
      ],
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
  const SectionTitle(this.title, {super.key, this.trailing, this.action});
  final String title;

  /// 제목 바로 옆에 붙는 작은 버튼
  final Widget? action;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (action != null) ...[
        Text(title, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
        const SizedBox(width: AppGap.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(fit: BoxFit.scaleDown, child: action),
          ),
        ),
      ] else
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

/// 여섯 힘 가운데 어디에 드는지 알려 주는 작은 이름표
class PowerTag extends StatelessWidget {
  const PowerTag(this.power, {super.key, this.other = '기타'});
  final int? power;

  /// 힘이 없을 때의 이름
  final String other;

  @override
  Widget build(BuildContext context) {
    final p = HeartPower.of(power);
    final (tint, ink) = p == null ? (const Color(0xFFE6E7EF), LifeColors.sub) : powerColors(p);
    return DecoratedBox(
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(AppRadius.xs)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          p?.short ?? other,
          style: lifeText(AppText.caption, weight: FontWeight.w800, color: ink),
        ),
      ),
    );
  }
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
  const HeartBody({super.key, required this.children, this.gap = AppGap.lg, this.fillHeight});
  final List<Widget> children;
  final double gap;

  /// 주면 마지막 칸이 이 높이의 바닥까지 늘어난다(화면이 긴 폰에서 아래가 비지 않게).
  /// 내용이 더 길면 평소처럼 스크롤된다.
  final double? fillHeight;

  static const _padding = EdgeInsets.fromLTRB(16, 2, 16, 12);

  Widget _column() {
    final fill = fillHeight;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          if (fill != null && i == children.length - 1) Expanded(child: w) else w,
        ],
      ],
    );
    if (fill == null) return column;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: max(0, fill - _padding.vertical)),
      child: IntrinsicHeight(child: column),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: _padding,
    child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: _column()),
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
    this.gap = AppGap.lg,
  });
  final String title;
  final List<Widget> children;
  final String action;
  final VoidCallback? onAction;
  final bool dirty;
  final double gap;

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
              Expanded(
                child: HeartBody(gap: gap, children: children),
              ),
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

/// 하트 모드 바탕의 안쪽 화면(도감, 이야기 책, 추천 소원)
class HeartSubPage extends StatelessWidget {
  const HeartSubPage({super.key, required this.title, required this.child, this.titleView});
  final String title;

  /// 제목 글씨 대신 보여 줄 것
  final Widget? titleView;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: heartTheme,
    child: Container(
      decoration: const BoxDecoration(gradient: LifeColors.heartBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: titleView ?? Text(title),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: SafeArea(child: child),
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
        // 글을 쓰는 창에서는 키보드 위로 올라와야 한다.
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          20 + MediaQuery.paddingOf(c).bottom + MediaQuery.viewInsetsOf(c).bottom,
        ),
        child: child,
      ),
    ),
  ),
);

/// 카드가 펼쳐지는 움직임
class _Unfold extends StatelessWidget {
  const _Unfold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 500),
    curve: Curves.easeOutBack,
    builder: (_, v, child) => Transform(
      alignment: Alignment.topCenter,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0015)
        ..rotateX((1 - v) * -1.2),
      child: Opacity(opacity: v.clamp(0, 1).toDouble(), child: child),
    ),
    child: child,
  );
}

/// 화면 가득 축하. 자주 나오지 않게 정해진 때만 쓴다(PLAN 1-1장).
Future<void> showCheer(
  BuildContext context, {
  required String small,
  required String big,
  Widget? extra,
  Widget? picture,
  String button = '좋아!',
}) => showDialog<void>(
  context: context,
  builder: (c) => Theme(
    data: heartTheme,
    child: Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(AppGap.xxl),
      child: _Unfold(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppGap.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              picture ?? const BlockBurst(child: BigFox(size: 190)),
              const SizedBox(height: AppGap.md),
              Text(
                small,
                textAlign: TextAlign.center,
                style: lifeText(AppText.titleLg, weight: FontWeight.w800, color: warmInk),
              ),
              const SizedBox(height: AppGap.sm),
              Text(
                keepWords(big),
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

/// 하나를 해냈을 때 친구가 튀어나온다. 아래에서 올라온 창에서는 목록과 단추를 가려서 나오지 않는다.
void popDone(BuildContext context, String title) {
  if (ModalRoute.of(context) is PopupRoute) return;
  popFox(context, doneLines(title));
}

/// 대화 상자 안의 큰 친구. 누르면 움직인다.
class BigFox extends StatefulWidget {
  const BigFox({super.key, required this.size, this.onTurn});
  final double size;
  final ValueChanged<int>? onTurn;

  @override
  State<BigFox> createState() => _BigFoxState();
}

class _BigFoxState extends State<BigFox> {
  final _cast = FoxCast();

  @override
  Widget build(BuildContext context) => ActingFigure(
    (turn, size) => foxFigure(_cast, turn, size),
    size: widget.size,
    onTap: widget.onTurn,
  );
}

/// 칭찬 카드 펼치기. 아이가 처음 여는 카드는 봉투부터 보여 준다.
Future<void> openPraiseCard(BuildContext context, WidgetRef ref, HeartNote note) =>
    showDialog<void>(
      context: context,
      builder: (_) => Theme(
        data: heartTheme,
        child: _PraiseCard(
          note,
          sealed:
              ref.read(settingsProvider).isChild &&
              !ref.read(openedCardsProvider).contains(note.id),
        ),
      ),
    );

class _PraiseCard extends ConsumerStatefulWidget {
  const _PraiseCard(this.note, {required this.sealed});
  final HeartNote note;
  final bool sealed;

  @override
  ConsumerState<_PraiseCard> createState() => _PraiseCardState();
}

class _PraiseCardState extends ConsumerState<_PraiseCard> {
  late bool _sealed = widget.sealed;
  int _turn = 0;

  /// 친구를 누를 때마다 하는 말. 칭찬은 부모의 글이 주인공이라 짧게 거든다.
  static const _says = ['짜잔! 너한테 온 거야', '와, 진짜 멋지다!', '나도 봤어!', '한 번 더 읽어 볼까?'];

  void _open() {
    HapticFeedback.mediumImpact();
    // 봉투만 보고 닫으면 아직 새 카드로 남는다.
    ref.read(openedCardsProvider.notifier).open(widget.note.id);
    setState(() => _sealed = false);
  }

  @override
  Widget build(BuildContext context) {
    final power = HeartPower.of(widget.note.power);
    final (tint, _) = powerColors(power);
    return Dialog(
      backgroundColor: tint,
      insetPadding: const EdgeInsets.all(AppGap.xxl),
      child: _Unfold(
        key: ValueKey(_sealed),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppGap.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _sealed ? _envelope() : _card(power),
          ),
        ),
      ),
    );
  }

  List<Widget> _envelope() => [
    const SizedBox(height: AppGap.lg),
    GestureDetector(
      onTap: _open,
      child: const Center(child: PixelIcon('praise_card', size: 128)),
    ),
    const SizedBox(height: AppGap.lg),
    Text(
      '${widget.note.author}가 보낸 칭찬 카드',
      textAlign: TextAlign.center,
      style: lifeText(AppText.numSm, weight: FontWeight.w800),
    ),
    const SizedBox(height: AppGap.xl),
    PillButton('열어 보기', onPressed: _open),
  ];

  /// 아이: 이번 주와 지난주 카드는 가족회의에서 보여 줄 것으로 바로 골라 둔다.
  List<Widget> _talk(HeartNote note) {
    final now = mondayOf(ref.watch(todayProvider));
    final monday = mondayOf(note.date);
    if (monday.isBefore(DateTime(now.year, now.month, now.day - 7))) return const [];
    final pitch =
        ref.watch(pitchProvider((childId: note.childId, monday: monday))) ?? const WeekPitch();
    final on = pitch.cards.contains(note.id);
    return [
      PillButton(
        on ? '가족회의에서 보여 줄 카드 ✓' : '가족회의에서 보여 주기',
        dark: false,
        onPressed: () async {
          final next = pitch.toggleCard(note.id);
          if (next == null) return heartToast(context, cardsFull);
          await ref
              .read(heartServiceProvider)
              .savePitch(note.childId, monday, next, by: editorName(ref));
        },
      ),
      const SizedBox(height: AppGap.sm),
    ];
  }

  List<Widget> _card(HeartPower? power) {
    // 하트를 고치면 카드의 ledgerId도 바뀌므로, 열 때 받은 것이 아니라 지금 것을 본다.
    final note = ref
        .watch(praiseCardsProvider(widget.note.childId))
        .firstWhere((n) => n.id == widget.note.id, orElse: () => widget.note);
    final (_, ink) = powerColors(power);
    // 하트 수는 늦게 읽힐 수 있어 지켜본다(한 번만 읽으면 0으로 보여 하트가 사라진다).
    final amounts = ref.watch(heartAmountsProvider(note.childId)).valueOrNull;
    final hearts = amounts?[note.ledgerId] ?? 0;
    final isChild = ref.watch(settingsProvider.select((s) => s.isChild));
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PixelIcon(power?.icon ?? 'praise_card', size: PixelSize.md),
          const SizedBox(width: AppGap.sm),
          Flexible(
            child: Text(
              power?.label ?? '칭찬 카드',
              style: lifeText(AppText.heading, weight: FontWeight.w900, color: ink),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppGap.md),
      Text(
        _says[_turn % _says.length],
        textAlign: TextAlign.center,
        style: lifeText(AppText.titleLg, weight: FontWeight.w800, color: ink),
      ),
      Center(
        child: BlockBurst(
          child: BigFox(size: 200, onTurn: (turn) => setState(() => _turn = turn)),
        ),
      ),
      LifeCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          children: [
            Text(
              keepWords(note.message),
              semanticsLabel: note.message,
              textAlign: TextAlign.center,
              style: lifeText(AppText.numSm, weight: FontWeight.w800, height: 1.4),
            ),
            if (hearts != 0) ...[
              const SizedBox(height: AppGap.md),
              HeartCount(hearts, size: AppText.numMd, icon: PixelSize.md),
            ],
          ],
        ),
      ),
      const SizedBox(height: AppGap.md),
      Text(
        '${note.date.month}월 ${note.date.day}일 · ${note.author}',
        textAlign: TextAlign.center,
        style: lifeText(AppText.body, weight: FontWeight.w700, color: ink),
      ),
      const SizedBox(height: AppGap.md),
      if (isChild)
        ..._talk(note)
      else if (amounts != null) ...[
        PillButton(
          hearts == 0 ? '하트 주기' : '하트 고치기',
          dark: false,
          onPressed: () => showHeartSheet(context, _HeartFixSheet(note, hearts)),
        ),
        const SizedBox(height: AppGap.sm),
      ],
      PillButton('닫기', onPressed: () => Navigator.pop(context)),
    ];
  }
}

/// 가족회의에서 말할 것이 꽉 찼을 때
const pitchFull = '${WeekPitch.most}개까지 고를 수 있어. 하나를 빼고 골라 줘.';
const cardsFull = '칭찬 카드는 ${WeekPitch.mostCards}장까지야. 하나를 빼고 골라 줘.';

/// 칭찬 카드를 [주별 | 월별 | 전체]로 골라 본다. 처음에는 이번 주.
class PraiseByPeriod extends ConsumerStatefulWidget {
  const PraiseByPeriod({super.key, required this.cards, required this.builder});
  final List<HeartNote> cards;

  /// 고른 기간의 이름('이번 주')과 그 기간의 카드
  final Widget Function(BuildContext context, String label, List<HeartNote> cards) builder;

  @override
  ConsumerState<PraiseByPeriod> createState() => _PraiseByPeriodState();
}

class _PraiseByPeriodState extends ConsumerState<PraiseByPeriod> {
  PraisePeriod _period = PraisePeriod.week;

  /// 이번 주(달)에서 몇 번 뒤로 갔는지
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final span = praiseSpan(_period, ref.watch(todayProvider), _back);
    final from = span.from;
    final shown = widget.cards.where((n) => span.has(n.date)).toList();
    final older = from != null && widget.cards.any((n) => n.date.isBefore(from));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, p) in PraisePeriod.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppGap.snug),
              Expanded(child: _tab(p)),
            ],
          ],
        ),
        if (_period == PraisePeriod.all)
          const SizedBox(height: AppGap.cozy)
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: _period == PraisePeriod.week ? '앞의 주' : '앞의 달',
                onPressed: older ? () => setState(() => _back++) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(span.label, style: lifeText(AppText.title, weight: FontWeight.w800)),
              IconButton(
                tooltip: _period == PraisePeriod.week ? '다음 주' : '다음 달 카드',
                onPressed: _back == 0 ? null : () => setState(() => _back--),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        widget.builder(context, span.label, shown),
      ],
    );
  }

  Widget _tab(PraisePeriod p) {
    final on = p == _period;
    return Semantics(
      selected: on,
      button: true,
      child: LifeCard(
        radius: AppRadius.md,
        color: on ? LifeColors.ink : LifeColors.fog,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        onTap: () => setState(() {
          _period = p;
          _back = 0;
        }),
        child: Text(
          p.label,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: lifeText(
            AppText.body,
            weight: FontWeight.w800,
            color: on ? Colors.white : LifeColors.ink,
          ),
        ),
      ),
    );
  }
}

/// 칭찬 카드 앨범. 힘마다 색이 달라 어떤 칭찬을 받았는지 색으로도 보인다.
class PraiseAlbum extends ConsumerWidget {
  const PraiseAlbum(this.cards, {super.key});
  final List<HeartNote> cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
    builder: (context, box) {
      final n = box.maxWidth > 460 ? 3 : 2;
      return Column(
        children: [
          for (var r = 0; r < cards.length; r += n)
            Padding(
              padding: EdgeInsets.only(top: r == 0 ? 0 : AppGap.sm),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = r; i < r + n; i++) ...[
                      if (i > r) const SizedBox(width: AppGap.sm),
                      Expanded(
                        child: i < cards.length
                            ? _mini(context, ref, cards[i])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _mini(BuildContext context, WidgetRef ref, HeartNote note) {
    final hearts = ref.watch(heartAmountsProvider(note.childId)).valueOrNull?[note.ledgerId] ?? 0;
    final power = HeartPower.of(note.power);
    final (tint, ink) = powerColors(power);
    return LifeCard(
      color: tint,
      radius: AppRadius.md,
      padding: const EdgeInsets.all(AppGap.cozy),
      onTap: () => openPraiseCard(context, ref, note),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PixelIcon(power?.icon ?? 'praise_card', size: PixelSize.sm),
              const Spacer(),
              if (hearts > 0) HeartCount(hearts),
            ],
          ),
          const SizedBox(height: AppGap.snug),
          Text(
            note.message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: lifeText(AppText.bodyLg, weight: FontWeight.w700),
          ),
          const Spacer(),
          const SizedBox(height: AppGap.xs),
          Text(
            '${note.date.month}월 ${note.date.day}일 · ${note.author}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: lifeText(AppText.label, color: ink),
          ),
        ],
      ),
    );
  }
}

/// 칭찬 카드 한 줄
class PraiseLine extends ConsumerWidget {
  const PraiseLine(this.note, {super.key, this.picked = false});
  final HeartNote note;

  /// 아이가 가족회의에서 말하려고 골라 둔 카드
  final bool picked;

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
                  if (picked)
                    Text(
                      '아이가 골라 둔 카드',
                      style: lifeText(
                        AppText.caption,
                        weight: FontWeight.w800,
                        color: LifeColors.lav,
                      ),
                    ),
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
            if (hearts > 0)
              HeartCount(hearts)
            else if (!ref.watch(settingsProvider.select((s) => s.isChild)))
              Text('하트 없음', style: lifeText(AppText.label, color: LifeColors.sub)),
          ],
        ),
      ),
    );
  }
}

/// 이미 보낸 칭찬 카드의 하트를 고치는 창(부모만)
class _HeartFixSheet extends ConsumerStatefulWidget {
  const _HeartFixSheet(this.note, this.hearts);
  final HeartNote note;
  final int hearts;

  @override
  ConsumerState<_HeartFixSheet> createState() => _HeartFixSheetState();
}

class _HeartFixSheetState extends ConsumerState<_HeartFixSheet> {
  late int _n = widget.hearts;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await heartTry(
      context,
      () => ref
          .read(heartServiceProvider)
          .setPraiseHearts(widget.note.id, _n, by: editorName(ref)),
    );
    if (!mounted) return;
    if (!ok) return setState(() => _busy = false);
    heartToast(context, '하트를 $_n개로 고쳤어요');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('이 카드의 하트', style: lifeText(AppText.heading, weight: FontWeight.w800)),
      const SizedBox(height: AppGap.xs),
      Text(
        '지금 ${widget.hearts}개예요. 고치면 아이의 하트 수도 같이 바뀌어요.',
        style: lifeText(AppText.body, color: LifeColors.sub),
      ),
      const SizedBox(height: AppGap.md),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filledTonal(
            tooltip: '하트 하나 빼기',
            onPressed: _n == 0 ? null : () => setState(() => _n--),
            icon: const Icon(Icons.remove),
          ),
          const SizedBox(width: AppGap.lg),
          HeartCount(_n, size: AppText.numLg, icon: PixelSize.md),
          const SizedBox(width: AppGap.lg),
          IconButton.filledTonal(
            tooltip: '하트 하나 더하기',
            onPressed: () => setState(() => _n++),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      const SizedBox(height: AppGap.lg),
      PillButton('이대로 고치기', onPressed: _busy || _n == widget.hearts ? null : _save),
    ],
  );
}

/// 하트 친구 한 명과 짧은 말(빈 화면)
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

/// 하루의 할 일 전체. 아이는 고칠 수 있는 날만 고친다.
/// 부모는 보기만 하다가, 잘못된 기록이 있을 때만 '기록 고치기'를 눌러 바로잡는다.
class DaySheet extends ConsumerStatefulWidget {
  const DaySheet({super.key, required this.childId, required this.date, this.only});
  final String childId;
  final DateTime date;

  /// 한 가지 힘만 볼 때
  final HeartPower? only;

  @override
  ConsumerState<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<DaySheet> {
  bool _fixing = false;

  @override
  Widget build(BuildContext context) {
    final DaySheet(:childId, :date, :only) = widget;
    final day = ref.watch(heartDayViewProvider((childId: childId, date: date)));
    final isParent = !ref.watch(settingsProvider.select((s) => s.isChild));
    if (day == null) return const SizedBox(height: 120);
    final editable = !day.rest && (isParent ? _fixing : childCanEdit(date, DateTime.now()));
    final seen = ref.watch(seenProvider(childId))[HeartService.dayId(childId, date)];
    final dids = [
      for (final n in ref.watch(didsProvider(childId)))
        if (dayOf(n.date) == dayOf(date) && (only == null || only.no == n.power)) n,
    ];
    final groups = [
      if (only == null) ('기본 할 일', day.basics),
      for (final p in HeartPower.values)
        if (only == null || only == p) (p.title, day.ofPower(p)),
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
        else if (!isParent && !editable)
          Text('지난 기록은 엄마 아빠가 고칠 수 있어요.', style: sub),
        if (seen != null && only == null)
          Text('${seen.author}가 봤어요', style: lifeText(AppText.body, color: LifeColors.lav)),
        if (groups.isEmpty && dids.isEmpty)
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
        for (final (t, off) in [
          for (final t in day.none) (t, true),
          if (editable)
            for (final t in day.tasks)
              if (canBeNone(t.title) && !day.done.contains(t.id)) (t, false),
        ])
          if (only == null || only.no == t.power)
            NoneLine(off, onTap: editable ? () => toggleNone(context, ref, childId, date, t, !off) : null),
        if (dids.isNotEmpty) ...[
          const SizedBox(height: AppGap.md),
          SectionTitle('또 한 일', trailing: Text('${dids.length}', style: sub)),
          for (final n in dids)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  PixelIcon(HeartPower.of(n.power)?.icon ?? 'day_record', size: PixelSize.sm),
                  const SizedBox(width: AppGap.cozy),
                  Expanded(child: Text(n.message, style: lifeText(AppText.title))),
                  const SizedBox(width: AppGap.sm),
                  PowerTag(n.power),
                ],
              ),
            ),
        ],
        if (isParent && !day.rest && groups.isNotEmpty) ...[
          const SizedBox(height: AppGap.md),
          if (_fixing)
            Text('잘못된 체크를 눌러 바로잡아 주세요.', textAlign: TextAlign.center, style: sub)
          else
            PillButton(
              '기록 고치기',
              small: true,
              dark: false,
              onPressed: () => setState(() => _fixing = true),
            ),
        ],
      ],
    );
  }
}

/// 체크/해제. 기본을 다 했을 때 그 주 첫날만 크게 축하하고 평소에는 짧게.
Future<void> toggleNone(
  BuildContext context,
  WidgetRef ref,
  String childId,
  DateTime date,
  DayTask task,
  bool on,
) => heartTry(
  context,
  () => ref
      .read(heartServiceProvider)
      .setNone(
        childId,
        date,
        task.id,
        on,
        by: editorName(ref),
        isParent: !ref.read(settingsProvider).isChild,
      ),
);

/// '숙제가 없었어요' 한 줄
class NoneLine extends StatelessWidget {
  const NoneLine(this.on, {super.key, this.onTap});
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: on,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.event_available, size: PixelSize.sm, color: LifeColors.sub),
            const SizedBox(width: AppGap.cozy),
            Expanded(child: Text('숙제가 없었어요', style: lifeText(AppText.title))),
            TickMark(on),
          ],
        ),
      ),
    ),
  );
}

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
  TicketGain? gain;
  final ok = await heartTry(context, () async {
    if (on) {
      gain = await service.check(childId, date, task.id, by: by, isParent: !isChild);
    } else {
      await service.uncheck(childId, date, task.id, by: by, isParent: !isChild);
    }
  });
  if (!ok || !on || !isChild) return;
  if (gain == TicketGain.got && context.mounted) showTicket(context, gain);
  HapticFeedback.lightImpact();
  if (task.group == 'power') {
    if ((HeartPower.of(task.power)?.byStory ?? false) &&
        date == ref.read(todayProvider) &&
        context.mounted) {
      await askStory(context, childId, power: task.power!, what: task.title);
    }
    return;
  }
  if (await service.mark(childId, date) != DayMark.full) {
    if (context.mounted) popDone(context, task.title);
    return;
  }
  final week = await service.fullDaysInWeek(childId, date);
  if (!context.mounted) return;
  if (week == 1) {
    hideCharacter();
    await showCheer(context, small: '이번 주 첫 번째!', big: '기본 할 일을\n모두 해냈어');
  } else {
    popFox(context, ['다 했다! 이번 주 해낸 날 $week일', '끝까지 해냈네!', '이제 신나게 놀자!']);
  }
}

/// 할 일을 체크하면 친구가 하는 말. 하트를 약속하지 않고, 해낸 일을 말한다.
List<String> doneLines(String title) {
  const lines = ['해냈다!', '직접 해냈구나!', '하나 끝!', '와, 했네 했어!', '네가 하는 거 봤어!'];
  final from = title.length % lines.length;
  return [for (var i = 0; i < lines.length; i++) lines[(from + i) % lines.length]];
}
