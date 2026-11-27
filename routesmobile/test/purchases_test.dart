import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;
import 'package:routesmobile/features/paywall/data/purchases.dart';

rc.StoreProduct product({rc.SubscriptionOption? option}) => rc.StoreProduct(
  'pro_monthly:mensal',
  'Pro',
  'Pro mensal',
  29.9,
  r'R$ 29,90',
  'BRL',
  defaultOption: option,
);

rc.SubscriptionOption withFreePhase(rc.Period? free) => rc.SubscriptionOption(
  'mensal',
  'pro_monthly:mensal',
  'pro_monthly',
  const [],
  const [],
  false,
  const rc.Period(rc.PeriodUnit.month, 1, 'P1M'),
  false,
  null,
  free == null
      ? null
      : rc.PricingPhase(
          free,
          null,
          1,
          const rc.Price('Grátis', 0, 'BRL'),
          null,
        ),
  null,
  null,
  null,
);

void main() {
  test('dias de teste grátis vêm da fase grátis da Google Play', () {
    const week = rc.Period(rc.PeriodUnit.week, 1, 'P1W');
    const days = rc.Period(rc.PeriodUnit.day, 7, 'P7D');
    expect(trialDays(product(option: withFreePhase(week))), 7);
    expect(trialDays(product(option: withFreePhase(days))), 7);
    expect(trialDays(product(option: withFreePhase(null))), 0);
    expect(trialDays(product()), 0);
  });
}
