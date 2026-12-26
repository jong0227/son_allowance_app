import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/playgrounds.dart';
import '../providers/settings_provider.dart';
import '../providers/ticket_provider.dart';
import '../services/heart_service.dart';
import '../theme/app_theme.dart';
import 'life_art.dart';

/// 놀이터와 퀴즈 맨 위의 한 줄: 지금 하면 뽑기권이 나오는지, 안 나오면 왜인지.
/// 아이 폰에서만 보이고, 닫으면 말이 바뀔 때까지 안 나온다.
class TicketStrip extends ConsumerStatefulWidget {
  const TicketStrip({super.key, required this.childId, this.subject});
  final String childId;

  /// 놀이터 과목(math·science·economy). 없으면 퀴즈 화면이다.
  final String? subject;

  @override
  ConsumerState<TicketStrip> createState() => _TicketStripState();
}

class _TicketStripState extends ConsumerState<TicketStrip> {
  String? _closed;

  String? _text(TicketGuide g) {
    if (widget.subject == null) {
      if (g.can(TicketWay.quiz)) return '이번 주 3문제를 다 풀면 뽑기권 1장!';
      return g.weekFull && !g.quizDone ? '이번 주 뽑기권은 다 받았어. 퀴즈를 풀어도 안 나와.' : null;
    }
    if (g.weekFull) return '이번 주 뽑기권은 다 받았어. 월요일에 또 나와!';
    if (g.today == TicketGain.dayFull) return '오늘 뽑기권은 받았어. 오늘은 놀아도 안 나와!';
    final subject = PlaySubject.values.where((s) => s.name == widget.subject).firstOrNull;
    if ((g.fresh[subject] ?? 0) > 0) return '새 놀이를 끝까지 하면 뽑기권 1장!';
    return subject == PlaySubject.economy
        ? '여기 놀이로는 다 받았어. 이제 뽑기권은 안 나와.'
        : '놀이는 다 받았어. 심화 문제를 풀면 1장!';
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(settingsProvider.select((s) => s.isChild))) return const SizedBox.shrink();
    final guide = ref.watch(ticketGuideProvider(widget.childId));
    final text = guide == null ? null : _text(guide);
    if (text == null || text == _closed) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: LifeColors.warm,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const PixelIcon('ticket', size: AppText.titleLg),
          const SizedBox(width: AppGap.sm),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: AppText.body,
                fontWeight: FontWeight.w800,
                color: LifeColors.ink,
              ),
            ),
          ),
          IconButton(
            tooltip: '알림 닫기',
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _closed = text),
            icon: const Icon(Icons.close, size: 18, color: LifeColors.sub),
          ),
        ],
      ),
    );
  }
}
