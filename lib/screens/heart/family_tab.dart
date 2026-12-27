import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_database.dart';
import '../../providers/buddy_provider.dart';
import '../../providers/heart_provider.dart';
import '../../services/heart_calc.dart';
import '../../theme/app_theme.dart';
import '../../widgets/life_art.dart';
import 'heart_widgets.dart';
import 'week_pitch.dart';
import 'week_report.dart';

/// 아이의 '가족회의' 탭: 이번 주를 돌아보고, 보여 줄 것을 고르고, 내 말로 써서 발표한다.
/// 어디까지 했는지와 다음에 할 일을 한눈에 보여 준다. 고르고 쓰는 일은 앱이나 AI가 대신하지 않는다.
class FamilyTab extends ConsumerWidget {
  const FamilyTab({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = child.id;
    final monday = mondayOf(ref.watch(todayProvider));
    final key = (childId: id, monday: monday);
    final facts = WeekFacts.watch(ref, id, monday);
    final pitch = (ref.watch(pitchProvider(key)) ?? const WeekPitch()).renew(
      facts?.texts ?? const {},
    );
    final written = pitch.picks.where(pitch.why.containsKey).length, n = pitch.picks.length;
    void open(int step) => openHeartPage(context, PitchPage(childId: id, step: step));
    // 지금 할 차례만 진하게 보인다.
    final now = n == 0
        ? 0
        : written < n
        ? 1
        : 2;
    return HeartBody(
      gap: AppGap.md,
      children: [
        Text('가족회의', style: lifeText(AppText.numMd, weight: FontWeight.w900)),
        LifeCard(
          color: LifeColors.warm,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              const Fox(FoxFace.encourage, size: 64),
              const SizedBox(width: AppGap.md),
              Expanded(
                child: Text(
                  keepWords(
                    pitch.ready ? '준비가 잘 되고 있어. 가족 앞에서 말하는 연습도 해 봐!' : '이번 주의 나는 어땠어? 천천히 떠올려 봐.',
                  ),
                  style: lifeText(AppText.titleLg, weight: FontWeight.w800, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        if (facts != null) PitchNumbers(facts),
        if (ref.watch(buddyOnProvider))
          ReportEntry(
            childId: id,
            monday: monday,
            onOpen: () => openHeartPage(context, WeekReportPage(childId: id, monday: monday)),
          ),
        _Step(
          no: 1,
          title: '보여 주고 싶은 일 고르기',
          note: n == 0 ? '한 일을 보면서 네가 골라 봐' : '$n개를 골랐어',
          now: now == 0,
          done: n > 0,
          onTap: () => open(0),
        ),
        _Step(
          no: 2,
          title: '내 말로 쓰기',
          note: n == 0 ? '고른 일마다 한 줄씩 써 봐' : '$n개 중 $written개를 썼어',
          now: now == 1,
          done: n > 0 && written == n,
          onTap: () => open(1),
        ),
        _Step(
          no: 3,
          title: '발표하기',
          note: pitch.say.isEmpty ? '마지막에 하고 싶은 말도 정해 봐' : '“${pitch.say}”',
          now: now == 2,
          done: pitch.say.isNotEmpty,
          onTap: () => open(2),
        ),
        FamilyAnswer(childId: id, monday: monday),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.no,
    required this.title,
    required this.note,
    required this.now,
    required this.done,
    required this.onTap,
  });
  final int no;
  final String title, note;
  final bool now, done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LifeCard(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: now ? LifeColors.lav : LifeColors.fog,
          ),
          child: Text(
            '$no',
            style: lifeText(
              AppText.titleLg,
              weight: FontWeight.w900,
              color: now ? Colors.white : LifeColors.ink,
            ),
          ),
        ),
        const SizedBox(width: AppGap.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: lifeText(AppText.titleLg, weight: FontWeight.w800)),
              Text(
                note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: lifeText(AppText.body, color: LifeColors.sub),
              ),
            ],
          ),
        ),
        if (done) const TickMark(true) else const Icon(Icons.chevron_right, color: LifeColors.sub),
      ],
    ),
  );
}
