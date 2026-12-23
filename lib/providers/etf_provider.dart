import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/etf_themes.dart';
import '../services/etf_market.dart';
import '../services/invest_calc.dart';
import 'database_provider.dart';
import 'heart_provider.dart';
import 'market_provider.dart';
import 'settings_provider.dart';

final etfMarketProvider = Provider((ref) => const EtfMarket());

/// 모든 ETF의 1년 치 값. 홈과 주식 탭이 함께 쓴다.
final etfPricesProvider = FutureProvider<EtfPrices>(
  (ref) => ref.watch(etfMarketProvider).prices(ref.watch(sharedPreferencesProvider)),
);

final etfCompaniesProvider = FutureProvider.autoDispose.family<Map<String, PriceLine>, String>(
  (ref, id) => ref.watch(etfMarketProvider).companies(etfThemes.firstWhere((t) => t.id == id)),
);

final etfNewsProvider = FutureProvider.autoDispose.family<List<EtfNews>, String>(
  (ref, id) => ref.watch(etfMarketProvider).news(etfThemes.firstWhere((t) => t.id == id)),
);

/// 가진 것 하나와 지금 값. 값을 못 받았으면 null이고, 손익을 지어내지 않는다.
typedef HoldingNow = ({Holding holding, int? value});

int? _value(Holding h, double? now) => now == null || now <= 0 ? null : h.valueAt(now);

final openHoldingsProvider = Provider.family<List<HoldingNow>, String>((ref, childId) {
  final open = ref.watch(holdingsProvider(childId)).where((h) => !h.isEmpty).toList();
  final etf = open.any((h) => isEtfKey(h.indexKey))
      ? ref.watch(etfPricesProvider).valueOrNull?.lines
      : null;
  final index = open.any((h) => !isEtfKey(h.indexKey))
      ? ref.watch(investIndicesProvider).valueOrNull
      : null;
  double? now(Holding h) {
    if (isEtfKey(h.indexKey)) return (etf ?? const {})[h.symbol]?.price;
    return index?.where((i) => i.symbol == h.symbol).firstOrNull?.value;
  }

  return [for (final h in open) (holding: h, value: _value(h, now(h)))];
});

/// 살 때 고른 까닭. 거래 id로 찾는다.
final buyReasonsProvider = Provider.family<Map<String, String>, String>(
  (ref, childId) => {
    for (final n in ref.watch(heartNotesProvider(childId)).valueOrNull ?? const [])
      if (n.kind == 'invest' && n.deletedAt == null) n.id.substring(3): n.message,
  },
);
