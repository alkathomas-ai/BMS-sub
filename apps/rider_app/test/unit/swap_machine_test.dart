import 'package:bms_core/bms_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/swap/domain/swap_machine.dart';
import 'package:rider_app/features/swap/domain/swap_models.dart';

void main() {
  group('SwapMachine.canTransition', () {
    test('happy path 07a → 07i is allowed step by step', () {
      const path = [
        SwapStatus.intro,
        SwapStatus.scanning,
        SwapStatus.checking,
        SwapStatus.verified,
        SwapStatus.returning,
        SwapStatus.verifyingPack,
        SwapStatus.pickingUp,
        SwapStatus.fitting,
        SwapStatus.completed,
      ];
      for (var i = 0; i < path.length - 1; i++) {
        expect(SwapMachine.canTransition(path[i], path[i + 1]), isTrue, reason: '${path[i]} → ${path[i + 1]}');
      }
    });

    test('locked by dues cannot open the cabinet; it must re-check', () {
      expect(SwapMachine.canTransition(SwapStatus.checking, SwapStatus.locked), isTrue);
      expect(SwapMachine.canTransition(SwapStatus.locked, SwapStatus.returning), isFalse);
      expect(SwapMachine.canTransition(SwapStatus.locked, SwapStatus.verified), isFalse);
      expect(SwapMachine.canTransition(SwapStatus.locked, SwapStatus.checking), isTrue);
    });

    test('cannot skip steps or leave terminal states', () {
      expect(SwapMachine.canTransition(SwapStatus.scanning, SwapStatus.returning), isFalse);
      expect(SwapMachine.canTransition(SwapStatus.returning, SwapStatus.pickingUp), isFalse);
      expect(SwapMachine.canTransition(SwapStatus.completed, SwapStatus.intro), isFalse);
      expect(SwapMachine.canTransition(SwapStatus.cancelled, SwapStatus.scanning), isFalse);
    });

    test('cancel is possible until a new pack is being taken', () {
      expect(SwapMachine.canCancel(SwapStatus.verified), isTrue);
      expect(SwapMachine.canCancel(SwapStatus.returning), isTrue);
      expect(SwapMachine.canCancel(SwapStatus.verifyingPack), isFalse);
      expect(SwapMachine.canCancel(SwapStatus.pickingUp), isFalse);
      expect(SwapMachine.canCancel(SwapStatus.fitting), isFalse);
    });

    test('a rejected pack can be returned again', () {
      expect(SwapMachine.canTransition(SwapStatus.verifyingPack, SwapStatus.packRejected), isTrue);
      expect(SwapMachine.canTransition(SwapStatus.packRejected, SwapStatus.returning), isTrue);
    });
  });

  test('stepOf maps screens to "Step N of 5" (spec §2.3)', () {
    expect(SwapMachine.stepOf(SwapStatus.intro), 1);
    expect(SwapMachine.stepOf(SwapStatus.scanning), 1);
    expect(SwapMachine.stepOf(SwapStatus.checking), 2);
    expect(SwapMachine.stepOf(SwapStatus.locked), 2);
    expect(SwapMachine.stepOf(SwapStatus.verified), 2);
    expect(SwapMachine.stepOf(SwapStatus.returning), 3);
    expect(SwapMachine.stepOf(SwapStatus.verifyingPack), 3);
    expect(SwapMachine.stepOf(SwapStatus.pickingUp), 4);
    expect(SwapMachine.stepOf(SwapStatus.fitting), 5);
  });

  test('cabinetOpen covers 07e–07h only', () {
    expect(SwapMachine.cabinetOpen(SwapStatus.verified), isFalse);
    expect(SwapMachine.cabinetOpen(SwapStatus.returning), isTrue);
    expect(SwapMachine.cabinetOpen(SwapStatus.fitting), isTrue);
    expect(SwapMachine.cabinetOpen(SwapStatus.completed), isFalse);
  });

  group('eligibility outcome', () {
    List<EligibilityCheck> all(CheckStatus s) => [for (final t in CheckType.values) EligibilityCheck(t, s)];

    test('all passed → verified', () => expect(SwapMachine.outcome(all(CheckStatus.passed)), SwapStatus.verified));

    test('any failure → locked', () {
      final checks = all(CheckStatus.passed)..[3] = const EligibilityCheck(CheckType.noUnpaidDues, CheckStatus.failed);
      expect(SwapMachine.outcome(checks), SwapStatus.locked);
    });

    test('still running → checking', () {
      final checks = all(CheckStatus.passed)
        ..[4] = const EligibilityCheck(CheckType.vehicleActive, CheckStatus.pending);
      expect(SwapMachine.outcome(checks), SwapStatus.checking);
    });

    test('initial checks are the five artifact checks, all pending', () {
      final c = SwapMachine.initialChecks();
      expect(c.map((e) => e.type.label), [
        'Account active',
        'KYC verified',
        'Plan active',
        'No unpaid dues',
        'Vehicle active',
      ]);
      expect(c.every((e) => e.status == CheckStatus.pending), isTrue);
    });
  });

  group('dues check', () {
    test('₹455 dues fail with the artifact copy', () {
      final c = SwapMachine.duesCheck(455, BmsFormat.inr);
      expect(c.status, CheckStatus.failed);
      expect(c.detail, '₹455 unpaid dues');
    });

    test('no dues pass', () => expect(SwapMachine.duesCheck(0, BmsFormat.inr).status, CheckStatus.passed));
  });

  group('returned pack check', () {
    test('accepts the registered pack at a normal temperature', () {
      expect(
        SwapMachine.packRejection(const PackInfo(id: 'PK-2041', soc: 18, tempC: 31), expectedId: 'PK-2041'),
        isNull,
      );
    });

    test('rejects a different pack', () {
      expect(
        SwapMachine.packRejection(const PackInfo(id: 'PK-9999', soc: 40), expectedId: 'PK-2041'),
        contains('PK-9999'),
      );
    });

    test('rejects an overheating pack', () {
      expect(
        SwapMachine.packRejection(const PackInfo(id: 'PK-2041', soc: 40, tempC: 61), expectedId: 'PK-2041'),
        contains('too hot'),
      );
    });
  });

  test('BayRef label matches "C1 · Bay 4"', () => expect(const BayRef('C1', 4).label, 'C1 · Bay 4'));
}
