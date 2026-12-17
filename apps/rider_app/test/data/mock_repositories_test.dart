import 'package:bms_core/bms_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/mock/mock_control.dart';
import 'package:rider_app/core/mock/rider_mock_store.dart';
import 'package:rider_app/features/account/data/mock_rider_profile_repository.dart';
import 'package:rider_app/features/activity/data/mock_activity_repository.dart';
import 'package:rider_app/features/activity/domain/activity_models.dart';
import 'package:rider_app/features/charging/data/mock_charging_repository.dart';
import 'package:rider_app/features/charging/domain/charging_models.dart';
import 'package:rider_app/features/stations/data/mock_rider_station_repository.dart';
import 'package:rider_app/features/stations/domain/station_models.dart';
import 'package:rider_app/features/support/data/mock_support_repository.dart';
import 'package:rider_app/features/support/domain/support_models.dart';
import 'package:rider_app/features/swap/data/mock_swap_repository.dart';
import 'package:rider_app/features/swap/domain/swap_models.dart';
import 'package:rider_app/features/wallet/data/mock_wallet_repository.dart';
import 'package:rider_app/features/wallet/domain/wallet_models.dart';

void main() {
  late FixedClock clock;
  late RiderMockStore store;
  late MockControl ctl;

  RiderMockStore makeStore({double dues = 0}) => RiderMockStore(
    clock: clock,
    options: RiderMockOptions(duesInr: dues, chargingTick: Duration.zero),
  );

  setUp(() {
    clock = FixedClock(DateTime(2026, 11, 25, 18, 12));
    store = makeStore();
    ctl = MockControl(latency: Duration.zero);
  });

  tearDown(() => store.dispose());

  group('MockRiderStationRepository', () {
    late MockRiderStationRepository repo;
    setUp(() => repo = MockRiderStationRepository(store, ctl));

    test('nearby stations are sorted by distance with Kaloor Hub best', () async {
      final list = (await repo.nearbyStations()).valueOrNull!;
      expect(list.first.name, 'Kaloor Hub');
      expect(list.first.isBest, isTrue);
      expect(list.map((s) => s.distanceKm), orderedEquals([...list.map((s) => s.distanceKm)]..sort()));
      expect(list.length, 8);
    });

    test('Kaloor Hub bay totals match the artifact legend', () async {
      final s = (await repo.station('kaloor-hub')).valueOrNull!;
      expect(s.bayCount, 16);
      expect(s.countBays(BayState.ready), 8);
      expect(s.countBays(BayState.charging), 3);
      expect(s.countBays(BayState.reserved), 1);
      expect(s.countBays(BayState.empty), 2);
      expect(s.countBays(BayState.fault), 2);
      expect(s.cabinets[1].bays[6].semantics, 'Bay 7, reserved, 100 percent');
    });

    test('unknown station → NotFoundFailure', () async {
      expect((await repo.station('nope')).failureOrNull, isA<NotFoundFailure>());
    });

    test('reserve holds C2 · Bay 7 for 15 minutes and is idempotent', () async {
      final r = (await repo.reserve('kaloor-hub')).valueOrNull!;
      expect(r.title, 'Kaloor Hub · C2 · Bay 7');
      expect(r.packId, 'PK-103');
      expect(r.remaining(clock.now()), const Duration(minutes: 15));
      expect((await repo.reserve('kaloor-hub')).valueOrNull, r);
      expect((await repo.activeReservation()).valueOrNull, r);
    });

    test('a second hold elsewhere conflicts; charge-only stations cannot be reserved', () async {
      await repo.reserve('kaloor-hub');
      expect((await repo.reserve('edappally-jn')).failureOrNull, isA<ConflictFailure>());
      await repo.cancelReservation(store.reservation!.id);
      expect((await repo.reserve('vyttila-hub')).failureOrNull, isA<ConflictFailure>());
    });

    test('expired hold becomes a no-show', () async {
      await repo.reserve('kaloor-hub');
      clock.advance(const Duration(minutes: 16));
      expect((await repo.activeReservation()).valueOrNull, isNull);
      expect(store.reservation!.status, ReservationStatus.noShow);
    });

    test('cancel releases the hold', () async {
      final r = (await repo.reserve('kaloor-hub')).valueOrNull!;
      expect((await repo.cancelReservation(r.id)).isOk, isTrue);
      expect((await repo.activeReservation()).valueOrNull, isNull);
    });

    test('failure injection', () async {
      ctl.failNext('stations.nearby');
      expect((await repo.nearbyStations()).failureOrNull, isA<NetworkFailure>());
      expect((await repo.nearbyStations()).isOk, isTrue);
      ctl.failAlways(const ServerFailure());
      expect((await repo.station('kaloor-hub')).failureOrNull, isA<ServerFailure>());
    });
  });

  group('MockWalletRepository', () {
    test('top-up credits balance and logs a transaction', () async {
      final repo = MockWalletRepository(store, ctl);
      final w = (await repo.topUp(500, TopUpMethod.upi)).valueOrNull!;
      expect(w.balanceInr, 1740);
      expect(w.transactions.first.title, 'Wallet top-up');
      expect(w.transactions.first.amountInr, 500);
    });

    test('top-up below the minimum is rejected', () async {
      final repo = MockWalletRepository(store, ctl);
      expect((await repo.topUp(20, TopUpMethod.upi)).failureOrNull, isA<ValidationFailure>());
    });

    test('paying ₹455 dues debits the balance and unlocks swaps', () async {
      store = makeStore(dues: 455);
      final repo = MockWalletRepository(store, ctl);
      expect((await repo.wallet()).valueOrNull!.swapsUnlocked, isFalse);
      final w = (await repo.payDues()).valueOrNull!;
      expect(w.duesInr, 0);
      expect(w.balanceInr, 785);
      expect(w.swapsUnlocked, isTrue);
      expect(w.transactions.first.kind, TxnKind.duesPayment);
    });

    test('paying with no dues conflicts', () async {
      final repo = MockWalletRepository(store, ctl);
      expect((await repo.payDues()).failureOrNull, isA<ConflictFailure>());
    });

    test('watch emits after changes', () async {
      final repo = MockWalletRepository(store, ctl);
      final next = repo.watch().first;
      await repo.topUp(200, TopUpMethod.card);
      expect((await next).balanceInr, 1440);
    });
  });

  group('MockSwapRepository', () {
    late MockSwapRepository swaps;
    setUp(() => swaps = MockSwapRepository(store, ctl));

    Future<SwapSession> toVerified() async {
      final s = (await swaps.start(stationId: 'kaloor-hub')).valueOrNull!;
      await swaps.unlock(s.id, UnlockMethod.qr);
      return swaps.runChecks(s.id).last;
    }

    test('happy path completes with a receipt and updates the rider', () async {
      final verified = await toVerified();
      expect(verified.status, SwapStatus.verified);
      expect(verified.checks.every((c) => c.status == CheckStatus.passed), isTrue);
      expect(verified.returnBay.label, 'C1 · Bay 4');
      expect(verified.pickupBay.label, 'C2 · Bay 7');

      expect((await swaps.openCabinet(verified.id)).valueOrNull!.status, SwapStatus.returning);
      expect((await swaps.confirmReturn(verified.id)).valueOrNull!.status, SwapStatus.verifyingPack);
      expect((await swaps.awaitPackCheck(verified.id)).valueOrNull!.status, SwapStatus.pickingUp);
      expect((await swaps.confirmPickup(verified.id)).valueOrNull!.status, SwapStatus.fitting);
      final done = (await swaps.complete(verified.id)).valueOrNull!;
      expect(done.status, SwapStatus.completed);
      final r = done.receipt!;
      expect(r.taken.id, 'PK-103');
      expect(r.returned.id, 'PK-2041');
      expect(r.amountInr, 0);
      expect(r.swapsThisMonth, 15);
      expect(r.cabinetRoute, 'C1 → C2');
      expect(store.pack.id, 'PK-103');
      expect(store.transactions.first.coveredByPlan, isTrue);
      expect(store.activity.first.kind, ActivityKind.swap);
    });

    test('dues lock the cabinet with ₹455 detail; paying then re-checking verifies', () async {
      store = makeStore(dues: 455);
      swaps = MockSwapRepository(store, ctl);
      final locked = await toVerified();
      expect(locked.status, SwapStatus.locked);
      expect(locked.check(CheckType.noUnpaidDues)!.detail, '₹455 unpaid dues');
      expect(locked.duesInr, 455);
      expect((await swaps.openCabinet(locked.id)).failureOrNull, isA<ConflictFailure>());

      await MockWalletRepository(store, ctl).payDues();
      final after = await swaps.runChecks(locked.id).last;
      expect(after.status, SwapStatus.verified);
    });

    test('checks resolve one at a time (07b shows progress)', () async {
      final s = (await swaps.start(stationId: 'kaloor-hub')).valueOrNull!;
      await swaps.unlock(s.id, UnlockMethod.qr);
      final states = await swaps.runChecks(s.id).toList();
      expect(states.first.checks.first.status, CheckStatus.checking);
      expect(states.any((x) => x.checks[3].status == CheckStatus.checking), isTrue);
      expect(states.last.status, SwapStatus.verified);
    });

    test('OTP unlock needs 6 digits', () async {
      final s = (await swaps.start(stationId: 'kaloor-hub')).valueOrNull!;
      expect((await swaps.unlock(s.id, UnlockMethod.otp, code: '12')).failureOrNull, isA<ValidationFailure>());
      expect((await swaps.unlock(s.id, UnlockMethod.otp, code: '123456')).valueOrNull!.status, SwapStatus.checking);
    });

    test('a wrong pack is rejected and can be returned again', () async {
      final v = await toVerified();
      await swaps.openCabinet(v.id);
      await swaps.confirmReturn(v.id);
      swaps.nextReturnedPackReading = const PackInfo(id: 'PK-0001', soc: 40, tempC: 30);
      final rejected = (await swaps.awaitPackCheck(v.id)).valueOrNull!;
      expect(rejected.status, SwapStatus.packRejected);
      expect(rejected.rejectionReason, contains('PK-0001'));
      expect((await swaps.openCabinet(v.id)).valueOrNull!.status, SwapStatus.returning);
    });

    test('cannot cancel once the cabinet is reading the pack', () async {
      final v = await toVerified();
      await swaps.openCabinet(v.id);
      await swaps.confirmReturn(v.id);
      expect((await swaps.cancel(v.id)).failureOrNull, isA<ConflictFailure>());
    });

    test('charge-only station cannot start a swap', () async {
      expect((await swaps.start(stationId: 'vyttila-hub')).failureOrNull, isA<ConflictFailure>());
    });

    test('injected check failure surfaces as a stream error', () async {
      final s = (await swaps.start(stationId: 'kaloor-hub')).valueOrNull!;
      await swaps.unlock(s.id, UnlockMethod.qr);
      ctl.failNext('swap.checks');
      expect(swaps.runChecks(s.id).last, throwsA(isA<NetworkFailure>()));
    });
  });

  group('MockChargingRepository', () {
    late MockChargingRepository repo;
    setUp(() => repo = MockChargingRepository(store, ctl));

    test('unlock → plug in → charge → stop → pay from the wallet', () async {
      final s = (await repo.unlock('kaloor-hub', 'kh-ch2')).valueOrNull!;
      expect(s.chargerName, 'Charger 2');
      expect(s.status, ChargingStatus.unlocked);
      expect(s.soc, 68);
      expect((await repo.startCharging(s.id)).failureOrNull, isA<ConflictFailure>());

      await repo.plugIn(s.id);
      final started = (await repo.startCharging(s.id)).valueOrNull!;
      expect(started.status, ChargingStatus.charging);

      repo.advance(s.id, minutes: 20);
      final live = store.charging[s.id]!;
      expect(live.elapsed, const Duration(minutes: 20));
      expect(live.costInr, 50); // 20 min × ₹2.5
      expect(live.soc, greaterThan(68));
      expect(live.timeToFull, lessThan(started.timeToFull));

      final stopped = (await repo.stop(s.id)).valueOrNull!;
      expect(stopped.status, ChargingStatus.stopped);
      expect(stopped.costInr, 50);

      final paid = (await repo.pay(s.id, ChargePayMethod.wallet)).valueOrNull!;
      expect(paid.status, ChargingStatus.paid);
      expect(paid.receiptNo, isNotNull);
      expect(store.balanceInr, 1240 - 50);
      expect(store.transactions.first.kind, TxnKind.chargingSession);
      expect((await repo.active()).valueOrNull, isNull);
    });

    test('DC chargers bill per kWh', () async {
      final s = (await repo.unlock('kaloor-hub', 'kh-ch3')).valueOrNull!;
      await repo.plugIn(s.id);
      await repo.startCharging(s.id);
      repo.advance(s.id, minutes: 12); // 15 kW → 3 kWh
      expect(store.charging[s.id]!.costInr, 48); // 3 kWh × ₹16
    });

    test('busy chargers, wrong codes, other stations and dues are refused', () async {
      expect((await repo.unlock('kaloor-hub', 'kh-ch1')).failureOrNull, isA<ConflictFailure>());
      expect((await repo.unlock('kaloor-hub', 'kh-ch2', code: '000000')).failureOrNull, isA<ValidationFailure>());
      expect((await repo.unlock('kaloor-hub', 'vy-ch1')).failureOrNull, isA<ValidationFailure>());
      store.duesInr = 455;
      expect((await repo.unlock('kaloor-hub', 'kh-ch2')).failureOrNull, isA<ConflictFailure>());
    });

    test('the printed code unlocks; releasing frees the rider for another charger', () async {
      final s = (await repo.unlock('kaloor-hub', 'kh-ch2', code: MockChargingRepository.demoCode)).valueOrNull!;
      expect((await repo.unlock('kaloor-hub', 'kh-ch3')).failureOrNull, isA<ConflictFailure>());
      await repo.release(s.id);
      expect((await repo.active()).valueOrNull, isNull);
      expect((await repo.unlock('kaloor-hub', 'kh-ch3')).isOk, isTrue);
    });

    test('cash adds the bill to dues', () async {
      final s = (await repo.unlock('kaloor-hub', 'kh-ch2')).valueOrNull!;
      await repo.plugIn(s.id);
      await repo.startCharging(s.id);
      repo.advance(s.id, minutes: 10);
      await repo.stop(s.id);
      final paid = (await repo.pay(s.id, ChargePayMethod.cash)).valueOrNull!;
      expect(paid.paidWith, ChargePayMethod.cash);
      expect(store.duesInr, 25);
      expect(store.balanceInr, 1240);
    });
  });

  group('MockActivityRepository', () {
    test('weekly impact matches the artifact', () async {
      final s = (await MockActivityRepository(store, ctl).impact(ImpactPeriod.week)).valueOrNull!;
      expect(s.co2TotalKg, 42.6);
      expect(s.highlightIndex, 5);
      expect(s.toMilestoneKg, closeTo(7.4, 0.001));
      expect(s.totalSwaps, 86);
    });

    test('history filters by tab, newest first', () async {
      final list = (await MockActivityRepository(store, ctl).history(ActivityKind.swap)).valueOrNull!;
      expect(list.map((e) => e.stationName), ['Kaloor Hub', 'Edappally Junction', 'M.G. Road']);
    });
  });

  group('MockSupportRepository', () {
    test('reporting an issue opens a ticket', () async {
      final repo = MockSupportRepository(store, ctl);
      final t = (await repo.reportIssue(
        const IssueReport(
          category: IssueCategory.doorDidNotOpen,
          stationId: 'kaloor-hub',
          stationName: 'Kaloor Hub',
          cabinetId: 'C1',
          bayNumber: 4,
          packId: 'PK-2041',
        ),
      )).valueOrNull!;
      expect(t.status, TicketStatus.received);
      expect(t.whereLabel, 'Kaloor Hub · C1 · Bay 4 · PK-2041');
      expect((await repo.tickets()).valueOrNull!.first, t);
    });

    test('a door report without its cabinet is refused', () async {
      final repo = MockSupportRepository(store, ctl);
      final r = await repo.reportIssue(
        const IssueReport(category: IssueCategory.doorDidNotOpen, stationId: 'kaloor-hub', stationName: 'Kaloor Hub'),
      );
      expect(r.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('MockRiderProfileRepository', () {
    test('profile fixtures and alert levels', () async {
      final repo = MockRiderProfileRepository(store, ctl);
      final p = (await repo.profile()).valueOrNull!;
      expect(p.rider.initials, 'AK');
      expect(p.vehicle.registration, 'KL-07 EV 2041');
      expect(p.pack.id, 'PK-2041');
      expect((await repo.setAlertLevels([10, 25])).valueOrNull!.rider.alertLevels, [25, 10]);
      expect((await repo.setAlertLevels([50, 40, 30, 20, 10])).failureOrNull, isA<ValidationFailure>());
    });
  });
}
