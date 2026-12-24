import 'package:flutter/material.dart';
import '../services/heart_service.dart';

/// 뽑기권을 받았는지 아래에 잠깐 알린다. 못 받은 까닭도 말해 준다.
void showTicket(BuildContext context, TicketGain? gain) {
  final text = switch (gain) {
    TicketGain.got => '🎟️ 뽑기권 1장을 받았어! Heart의 하트 게임에서 쓸 수 있어.',
    TicketGain.dayFull => '끝까지 했네! 오늘 뽑기권은 이미 받았어. 다른 날 또 해 봐.',
    TicketGain.weekFull => '끝까지 했네! 이번 주 뽑기권은 다 모았어.',
    null => null,
  };
  if (text != null) ticketToast(context, text);
}

void ticketToast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..clearSnackBars()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
    ),
  );
