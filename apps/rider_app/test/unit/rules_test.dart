import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/format.dart';
import 'package:rider_app/features/account/domain/profile_models.dart';
import 'package:rider_app/features/stations/domain/station_models.dart';
import 'package:rider_app/features/wallet/domain/wallet_models.dart';

void main() {
  group('WalletRules', () {
    test('top-up limits', () {
      expect(WalletRules.validateTopUp(null), 'Enter an amount');
      expect(WalletRules.validateTopUp(0), 'Enter an amount');
      expect(WalletRules.validateTopUp(50), 'Minimum top-up is ₹100');
      expect(WalletRules.validateTopUp(20000), 'Maximum top-up is ₹10,000');
      expect(WalletRules.validateTopUp(500), isNull);
    });

    test('paying dues needs dues and enough balance', () {
      expect(WalletRules.validatePayDues(balance: 1240, dues: 0), 'You have no dues to pay.');
      expect(WalletRules.validatePayDues(balance: 1240, dues: 455), isNull);
      expect(WalletRules.validatePayDues(balance: 400, dues: 455), contains('Top up ₹55'));
    });

    test('summary unlocks swaps only without dues', () {
      final plan = RiderPlan(name: 'Monthly plan', renewsOn: DateTime(2026, 12));
      expect(WalletSummary(balanceInr: 1240, duesInr: 0, plan: plan, transactions: const []).swapsUnlocked, isTrue);
      expect(WalletSummary(balanceInr: 1240, duesInr: 455, plan: plan, transactions: const []).swapsUnlocked, isFalse);
    });
  });

  group('AlertLevelRules', () {
    test('toggle keeps levels sorted high → low', () {
      expect(AlertLevelRules.toggle([25, 15, 10], 15), [25, 10]);
      expect(AlertLevelRules.toggle([25, 10], 40), [40, 25, 10]);
    });

    test('at most four levels', () {
      expect(AlertLevelRules.canAdd([25, 15, 10]), isTrue);
      expect(AlertLevelRules.canAdd([40, 25, 15, 10]), isFalse);
      expect(AlertLevelRules.nextSuggestion([50, 40, 30]), 25);
    });
  });

  group('StationFilter', () {
    const base = RiderStation(
      id: 's',
      name: 'S',
      address: '',
      distanceKm: 1,
      etaMin: 3,
      batteryNeededPct: 2,
      reach: Reachability.reachable,
      packsReady: 0,
      chargersFree: 2,
      mapX: 0,
      mapY: 0,
      kind: StationKind.chargeOnly,
    );

    test('charge-only station shows under Charge, not Swap', () {
      expect(StationFilter.charge.matches(base), isTrue);
      expect(StationFilter.swap.matches(base), isFalse);
      expect(StationFilter.all.matches(base), isTrue);
    });
  });

  group('Reservation countdown', () {
    final held = DateTime(2026, 11, 25, 18);
    final r = Reservation(
      id: 'r',
      stationId: 'kaloor-hub',
      stationName: 'Kaloor Hub',
      cabinetId: 'C2',
      bayNumber: 7,
      packId: 'PK-103',
      packSoc: 98,
      packHealth: 98,
      heldAt: held,
      expiresAt: held.add(Reservation.holdLength),
    );

    test('copy matches the artifact', () {
      expect(r.title, 'Kaloor Hub · C2 · Bay 7');
      expect(r.packLine, 'Pack PK-103 · 98% · health 98%');
    });

    test('remaining time and expiry', () {
      expect(r.remaining(held.add(const Duration(seconds: 28))), const Duration(seconds: 872));
      expect(RiderFormat.countdown(r.remaining(held.add(const Duration(seconds: 28)))), '14:32');
      expect(r.isExpired(held.add(const Duration(minutes: 15))), isTrue);
      expect(r.remaining(held.add(const Duration(minutes: 20))), Duration.zero);
    });
  });

  group('RiderFormat', () {
    final now = DateTime(2026, 11, 25, 20);
    test('relative day labels', () {
      expect(RiderFormat.dayTime(DateTime(2026, 11, 25, 18, 12), now), 'Today, 6:12 PM');
      expect(RiderFormat.dayTime(DateTime(2026, 11, 24, 9), now), 'Yesterday');
      expect(RiderFormat.dayTime(DateTime(2026, 11, 21, 9), now), '21 Nov');
      expect(RiderFormat.dateLong(DateTime(2026, 11, 25, 18, 12)), '25 Nov 2026 · 6:12 PM');
    });

    test('signed amounts use the U+2212 minus', () {
      expect(RiderFormat.signedInr(500), '+₹500');
      expect(RiderFormat.signedInr(-64), '−₹64');
    });

    test('greeting by hour', () {
      expect(RiderFormat.greeting(DateTime(2026, 1, 1, 8)), 'Good morning');
      expect(RiderFormat.greeting(DateTime(2026, 1, 1, 19)), 'Good evening');
    });
  });
}
