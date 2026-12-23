import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers/heart_provider.dart' show todayProvider;
import '../providers/settings_provider.dart';
import '../providers/skin_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'character_pop.dart';
import 'life_art.dart';
import 'ui_kit.dart';

/// 머니크래프트 마스코트(블록 탐험가). 자세 이름은 assets/mascot/과 스킨 money 폴더의 파일 이름과 같다.
/// 인사·축하·빈 화면에만, 한 화면에 많아야 하나.
enum MascotPose {
  normal,
  hello,
  cheer,
  think,
  point,
  save,
  bill,
  study,
  oops,
  sleep,
}

class MoneyMascot extends ConsumerWidget {
  const MoneyMascot(this.pose, {super.key, this.height = 96});
  final MascotPose pose;
  final double height;

  static String path(MascotPose pose) => 'assets/mascot/${pose.name}.svg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawn = SvgPicture.asset(
      path(pose),
      width: height,
      height: height,
      excludeFromSemantics: true,
    );
    final skin = ref.watch(activeSkinProvider);
    final file = skin?.info.moneyFile(pose.name);
    return file == null
        ? drawn
        : SkinImage(skin!.file(file), size: height, fallback: drawn);
  }
}

/// 용돈 캐릭터가 크게 튀어나온다. 누를 때마다 자세와 말이 바뀐다.
void popMascot(
  BuildContext context,
  List<String> lines, {
  MascotPose pose = MascotPose.cheer,
  bool burst = true,
}) => popCharacter(
  context,
  lines: lines,
  burst: burst,
  figure: (turn, size) => mascotFigure(turn, size, pose),
);

Widget mascotFigure(int turn, double size, MascotPose first) => MoneyMascot(
  turn == 0
      ? first
      : const [MascotPose.hello, MascotPose.cheer, MascotPose.save, MascotPose.point][turn % 4],
  height: size,
);

typedef MascotLine = ({MascotPose pose, String text});

/// 홈에서 건네는 한마디. 목표가 있으면 목표 이야기를, 없으면 날마다 다른 말을 한다.
MascotLine mascotLine({
  required bool isChild,
  required DateTime today,
  required int balance,
  Goal? goal,
}) {
  if (!isChild) {
    const lines = [
      (pose: MascotPose.point, text: '오늘은 아이와 ‘왜 사고 싶은지’를 이야기해 보세요.'),
      (pose: MascotPose.think, text: '아이가 고른 소비라면 아쉬워도 한 번 지켜봐 주세요.'),
      (pose: MascotPose.save, text: '모은 돈이 늘었을 때 얼마나 기다렸는지 칭찬해 주세요.'),
    ];
    return lines[_dayNumber(today) % lines.length];
  }
  if (goal != null) {
    final left = goal.targetAmount - balance;
    return left <= 0
        ? (
            pose: MascotPose.cheer,
            text: '‘${goal.title}’ 살 돈을 다 모았어! 엄마 아빠와 이야기해 봐.',
          )
        : (
            pose: MascotPose.save,
            text: '‘${goal.title}’까지 ${formatWon(left)} 남았어!',
          );
  }
  const lines = [
    (pose: MascotPose.hello, text: '안녕! 오늘 쓴 돈이 있으면 바로 적어 두자.'),
    (pose: MascotPose.think, text: '사기 전에 하루만 기다려 볼까? 그래도 갖고 싶으면 진짜야.'),
    (pose: MascotPose.save, text: '갖고 싶은 게 있으면 목표로 정해 봐. 얼마 남았는지 알려 줄게.'),
    (pose: MascotPose.bill, text: '필요한 것과 갖고 싶은 것, 오늘은 어느 쪽이야?'),
    (pose: MascotPose.study, text: '경제왕 탭에서 오늘의 경제상식을 하나 읽어 봐!'),
  ];
  return lines[_dayNumber(today) % lines.length];
}

int _dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

/// 홈 맨 위 인사
class MascotHello extends ConsumerWidget {
  const MascotHello({super.key, required this.balance, this.goals = const []});
  final int balance;
  final List<Goal> goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 가장 가까운 목표 하나
    final open = goals.where((g) => g.achievedAt == null).toList()
      ..sort((a, b) => a.targetAmount.compareTo(b.targetAmount));
    final isChild = ref.watch(settingsProvider).isChild;
    final line = mascotLine(
      isChild: isChild,
      today: ref.watch(todayProvider),
      balance: balance,
      goal: open.firstOrNull,
    );
    final pair = appPalette(context).allowance;
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? pair.bg
            : LifeColors.warm,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          const SizedBox(width: 64, height: AppEmoji.lg),
          const SizedBox(width: AppGap.md),
          Expanded(
            child: Text(
              line.text,
              style: TextStyle(
                fontSize: AppText.bodyLg,
                fontWeight: FontWeight.w800,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => popMascot(
          context,
          pose: line.pose,
          burst: false,
          isChild
              ? [line.text, '나랑 같이 모아 보자!', '또 불러 줘!', '오늘도 한 칸 전진!']
              : [line.text, '오늘도 같이 응원할게요!'],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            card,
            Positioned(left: 8, bottom: 4, child: MoneyMascot(line.pose, height: 72)),
          ],
        ),
      ),
    );
  }
}
