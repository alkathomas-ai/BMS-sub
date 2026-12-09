import 'package:bloc_test/bloc_test.dart';
import 'package:bms_core/bms_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/mock/mock_control.dart';
import 'package:rider_app/core/mock/rider_mock_store.dart';
import 'package:rider_app/core/ui_state.dart';
import 'package:rider_app/features/account/data/mock_rider_profile_repository.dart';
import 'package:rider_app/features/activity/data/mock_activity_repository.dart';
import 'package:rider_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:rider_app/features/reservation/presentation/cubit/reservation_cubit.dart';
import 'package:rider_app/features/stations/data/mock_rider_station_repository.dart';
import 'package:rider_app/features/stations/domain/station_models.dart';
import 'package:rider_app/features/stations/presentation/cubit/stations_cubit.dart';
import 'package:rider_app/features/swap/data/mock_swap_repository.dart';
import 'package:rider_app/features/swap/domain/swap_models.dart';
import 'package:rider_app/features/swap/presentation/cubit/swap_cubit.dart';
import 'package:rider_app/features/wallet/data/mock_wallet_repository.dart';
import 'package:rider_app/features/wallet/domain/wallet_models.dart';
import 'package:rider_app/features/wallet/presentation/cubit/wallet_cubit.dart';

/// Waits until [cubit] reaches a state matching [test] (or fails after 2 s).
Future<S> until<S>(BlocBase<S> cubit, bool Function(S s) test) async {
  if (test(cubit.state)) return cubit.state;
  return cubit.stream.firstWhere(test).timeout(const Duration(seconds: 2));
}

void main() {
  late FixedClock clock;
  late RiderMockStore store;
  late MockControl ctl;
  final stores = <RiderMockStore>[];

  void makeStore({double dues = 0}) {
    store = RiderMockStore(
      clock: clock,
      options: RiderMockOptions(duesInr: dues, chargingTick: Duration.zero),
    );
    stores.add(store);
  }

  setUp(() {
    clock = FixedClock(DateTime(2026, 11, 25, 18, 12));
    makeStore();
    ctl = MockControl(latency: Duration.zero);
  });

  tearDown(() async {
    for (final s in stores) {
      await s.dispose();
    }
    stores.clear();
  });

  group('SwapCubit', () {
    late MockSwapRepository swaps;
    late MockWalletRepository wallet;
    SwapCubit build() => SwapCubit(swaps: swaps, wallet: wallet, stationId: 'kaloor-hub');

    setUp(() {
      swaps = MockSwapRepository(store, ctl);
      wallet = MockWalletRepository(store, ctl);
    });

    blocTest<SwapCubit, SwapState>(
      'start opens a session on the intro screen',
      build: build,
      act: (c) => c.start(),
      expect: () => [
        const SwapState(),
        isA<SwapState>()
            .having((s) => s.status, 'status', LoadStatus.ready)
            .having((s) => s.swapStatus, 'swapStatus', SwapStatus.intro),
      ],
    );

    blocTest<SwapCubit, SwapState>(
      'start failure surfaces the error',
      setUp: () => ctl.failNext('swap.start'),
      build: build,
      act: (c) => c.start(),
      expect: () => [
        const SwapState(),
        isA<SwapState>()
            .having((s) => s.status, 'status', LoadStatus.failure)
            .having((s) => s.error, 'error', isNotNull),
      ],
    );

    test('happy path: intro → scan → verified → … → completed with a receipt', () async {
      final c = build();
      addTearDown(c.close);
      await c.start();
      c.beginScan();
      expect(c.state.swapStatus, SwapStatus.scanning);
      await c.scan();
      await until(c, (s) => s.swapStatus == SwapStatus.verified);
      expect(c.state.session!.checks.every((k) => k.status == CheckStatus.passed), isTrue);

      await c.openCabinet();
      expect(c.state.swapStatus, SwapStatus.returning);
      await c.confirmReturn();
      expect(c.state.swapStatus, SwapStatus.pickingUp);
      await c.confirmPickup();
      expect(c.state.swapStatus, SwapStatus.fitting);
      await c.complete();
      expect(c.state.swapStatus, SwapStatus.completed);
      expect(c.state.session!.receipt, isNotNull);
      expect(c.state.session!.receipt!.taken.soc, greaterThan(90));
    });

    test('dues lock the swap; paying from the wallet re-runs the checks', () async {
      makeStore(dues: 455);
      swaps = MockSwapRepository(store, ctl);
      wallet = MockWalletRepository(store, ctl);
      final c = build();
      addTearDown(c.close);
      await c.start();
      c.beginScan();
      await c.scan();
      final locked = await until(c, (s) => s.swapStatus == SwapStatus.locked);
      expect(locked.session!.duesInr, 455);
      expect(locked.session!.check(CheckType.noUnpaidDues)!.status, CheckStatus.failed);

      final before = (await wallet.wallet()).valueOrNull!.balanceInr;
      await c.payDuesAndRetry();
      expect(c.state.message?.text, contains('Dues paid'));
      await until(c, (s) => s.swapStatus == SwapStatus.verified);
      final after = (await wallet.wallet()).valueOrNull!;
      expect(after.duesInr, 0);
      expect(after.balanceInr, before - 455);
    });

    test('a failed unlock keeps the rider on the scanner with an error', () async {
      final c = build();
      addTearDown(c.close);
      await c.start();
      c.beginScan();
      ctl.failNext('swap.unlock');
      await c.scan();
      expect(c.state.swapStatus, SwapStatus.scanning);
      expect(c.state.message?.error, isTrue);
      expect(c.state.busy, isFalse);
    });

    test('a rejected pack returns to the open cabinet', () async {
      final c = build();
      addTearDown(c.close);
      await c.start();
      c.beginScan();
      await c.scan();
      await until(c, (s) => s.swapStatus == SwapStatus.verified);
      await c.openCabinet();
      swaps.nextReturnedPackReading = const PackInfo(id: 'PK-0000', soc: 40, tempC: 60);
      await c.confirmReturn();
      expect(c.state.swapStatus, SwapStatus.packRejected);
      expect(c.state.session!.rejectionReason, isNotNull);
    });

    test('cancel is allowed before the cabinet opens but not after a return', () async {
      final c = build();
      addTearDown(c.close);
      await c.start();
      expect(await c.cancel(), isTrue);
      expect(c.state.swapStatus, SwapStatus.cancelled);

      final c2 = build();
      addTearDown(c2.close);
      await c2.start();
      c2.beginScan();
      await c2.scan();
      await until(c2, (s) => s.swapStatus == SwapStatus.verified);
      await c2.openCabinet();
      await c2.confirmReturn();
      expect(await c2.cancel(), isFalse);
      expect(c2.state.swapStatus, SwapStatus.pickingUp);
    });
  });

  group('WalletCubit', () {
    late MockWalletRepository repo;
    setUp(() {
      makeStore(dues: 455);
      repo = MockWalletRepository(store, ctl);
    });

    blocTest<WalletCubit, WalletState>(
      'load emits the wallet summary',
      build: () => WalletCubit(repo),
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, LoadStatus.ready);
        expect(c.state.wallet!.balanceInr, 1240);
        expect(c.state.wallet!.duesInr, 455);
        expect(c.state.wallet!.swapsUnlocked, isFalse);
      },
    );

    blocTest<WalletCubit, WalletState>(
      'top-up below the minimum is rejected without calling the repository',
      build: () => WalletCubit(repo),
      act: (c) => c.topUp(50, TopUpMethod.upi),
      expect: () => [isA<WalletState>().having((s) => s.message?.error, 'error', isTrue)],
    );

    test('top-up credits the balance', () async {
      final c = WalletCubit(repo);
      addTearDown(c.close);
      await c.load();
      expect(await c.topUp(500, TopUpMethod.upi), isTrue);
      expect(c.state.wallet!.balanceInr, 1740);
      expect(c.state.message!.text, contains('Added'));
    });

    test('paying dues unlocks swaps', () async {
      final c = WalletCubit(repo);
      addTearDown(c.close);
      await c.load();
      expect(await c.payDues(), isTrue);
      expect(c.state.wallet!.duesInr, 0);
      expect(c.state.wallet!.balanceInr, 785);
      expect(c.state.wallet!.swapsUnlocked, isTrue);
    });

    test('a failed payment keeps the dues and reports an error', () async {
      final c = WalletCubit(repo);
      addTearDown(c.close);
      await c.load();
      ctl.failNext('wallet.payDues');
      expect(await c.payDues(), isFalse);
      expect(c.state.wallet!.duesInr, 455);
      expect(c.state.message!.error, isTrue);
      expect(c.state.busy, isFalse);
    });
  });

  group('ReservationCubit', () {
    late MockRiderStationRepository repo;
    setUp(() => repo = MockRiderStationRepository(store, ctl));

    test('counts down with the clock and expires to a no-show', () async {
      final c = ReservationCubit(repo, stationId: 'kaloor-hub', clock: clock);
      addTearDown(c.close);
      await c.load();
      expect(c.state.phase, HoldPhase.active);
      final start = c.state.remaining;
      expect(start, greaterThan(Duration.zero));

      clock.advance(const Duration(minutes: 1));
      c.tick();
      expect(c.state.remaining, start - const Duration(minutes: 1));
      expect(c.state.fraction, lessThan(1));

      clock.advance(const Duration(minutes: 20));
      c.tick();
      expect(c.state.phase, HoldPhase.expired);
      expect(c.state.remaining, Duration.zero);
      expect(c.state.reservation!.status, ReservationStatus.noShow);
    });

    test('cancel releases the hold', () async {
      final c = ReservationCubit(repo, stationId: 'kaloor-hub', clock: clock);
      addTearDown(c.close);
      await c.load();
      expect(await c.cancel(), isTrue);
      expect(c.state.phase, HoldPhase.cancelled);
      expect((await repo.activeReservation()).valueOrNull, isNull);
    });

    test('load failure shows the error phase', () async {
      ctl
        ..failNext('reservations.active')
        ..failAlways(const NetworkFailure());
      final c = ReservationCubit(repo, stationId: 'kaloor-hub', clock: clock);
      addTearDown(c.close);
      await c.load();
      expect(c.state.phase, HoldPhase.failure);
      expect(c.state.error, isNotNull);
    });
  });

  group('StationsCubit', () {
    late MockRiderStationRepository repo;
    setUp(() => repo = MockRiderStationRepository(store, ctl));

    blocTest<StationsCubit, StationsState>(
      'filters and searches the loaded stations',
      build: () => StationsCubit(repo),
      act: (c) async {
        await c.load();
        c.setFilter(StationFilter.swap);
      },
      verify: (c) {
        expect(c.state.stations, hasLength(8));
        expect(c.state.visible.every((s) => s.hasSwap && s.packsReady > 0), isTrue);
        expect(c.state.visible.any((s) => s.id == 'vyttila-hub'), isFalse);
      },
    );

    test('search matches name or address, case-insensitively', () async {
      final c = StationsCubit(repo);
      addTearDown(c.close);
      await c.load();
      c.search('KALOOR');
      expect(c.state.visible.map((s) => s.id), contains('kaloor-hub'));
      c.search('zzz');
      expect(c.state.visible, isEmpty);
    });

    test('select picks the highlighted station, defaulting to the best match', () async {
      final c = StationsCubit(repo);
      addTearDown(c.close);
      await c.load();
      expect(c.state.selected, isNotNull);
      c.select('mg-road');
      expect(c.state.selected!.id, 'mg-road');
    });
  });

  group('HomeCubit', () {
    HomeCubit build() => HomeCubit(
      profile: MockRiderProfileRepository(store, ctl),
      stations: MockRiderStationRepository(store, ctl),
      wallet: MockWalletRepository(store, ctl),
      activity: MockActivityRepository(store, ctl),
    );

    blocTest<HomeCubit, HomeState>(
      'loads profile, stations, wallet and impact together',
      build: build,
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, LoadStatus.ready);
        expect(c.state.profile!.rider.firstName, 'Arjun');
        expect(c.state.stations, isNotEmpty);
        expect(c.state.wallet, isNotNull);
        expect(c.state.swapsThisMonth, 14);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'swiping to another vehicle shows that vehicle and its own pack',
      build: build,
      act: (c) async {
        await c.load();
        expect(c.state.profile!.vehicles, hasLength(2));
        expect(c.state.selectedPack!.id, c.state.profile!.pack.id);
        c.selectVehicle(9);
        expect(c.state.vehicleIndex, 1, reason: 'index is clamped');
        c.selectVehicle(1);
      },
      verify: (c) {
        expect(c.state.selectedVehicle!.registration, 'KL-07 EV 3318');
        expect(c.state.selectedPack!.id, 'PK-3318');
      },
    );

    blocTest<HomeCubit, HomeState>(
      'any failing source puts the page in the failure state',
      setUp: () => ctl.failNext('wallet.get'),
      build: build,
      act: (c) => c.load(),
      verify: (c) {
        expect(c.state.status, LoadStatus.failure);
        expect(c.state.error, isNotNull);
      },
    );
  });
}
