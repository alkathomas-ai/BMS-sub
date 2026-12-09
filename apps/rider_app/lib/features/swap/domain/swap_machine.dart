import 'swap_models.dart';

/// Pure rules of the swap flow (07a → 07i). Both the mock backend and the
/// cubit consult this so illegal jumps (e.g. opening the cabinet while
/// locked by dues) are rejected consistently.
abstract final class SwapMachine {
  static const Map<SwapStatus, Set<SwapStatus>> transitions = {
    SwapStatus.intro: {SwapStatus.scanning, SwapStatus.cancelled},
    SwapStatus.scanning: {SwapStatus.checking, SwapStatus.intro, SwapStatus.cancelled},
    SwapStatus.checking: {SwapStatus.verified, SwapStatus.locked, SwapStatus.intro, SwapStatus.cancelled},
    // Paying dues re-runs the checks.
    SwapStatus.locked: {SwapStatus.checking, SwapStatus.intro, SwapStatus.cancelled},
    SwapStatus.verified: {SwapStatus.returning, SwapStatus.intro, SwapStatus.cancelled},
    SwapStatus.returning: {SwapStatus.verifyingPack, SwapStatus.cancelled},
    SwapStatus.verifyingPack: {SwapStatus.pickingUp, SwapStatus.packRejected},
    SwapStatus.packRejected: {SwapStatus.returning, SwapStatus.cancelled},
    SwapStatus.pickingUp: {SwapStatus.fitting},
    SwapStatus.fitting: {SwapStatus.completed},
    SwapStatus.completed: {},
    SwapStatus.cancelled: {},
  };

  static bool canTransition(SwapStatus from, SwapStatus to) => transitions[from]?.contains(to) ?? false;

  /// The swap can still be abandoned without leaving a pack behind / taking one.
  static bool canCancel(SwapStatus s) => canTransition(s, SwapStatus.cancelled);

  /// Header "Step N of 5" (spec §2.3).
  static int stepOf(SwapStatus s) => switch (s) {
    SwapStatus.intro || SwapStatus.scanning => 1,
    SwapStatus.checking || SwapStatus.locked || SwapStatus.verified => 2,
    SwapStatus.returning || SwapStatus.verifyingPack || SwapStatus.packRejected => 3,
    SwapStatus.pickingUp => 4,
    SwapStatus.fitting || SwapStatus.completed || SwapStatus.cancelled => 5,
  };

  /// The cabinet door is open (header shows the "Cabinet open" chip).
  static bool cabinetOpen(SwapStatus s) => switch (s) {
    SwapStatus.returning ||
    SwapStatus.verifyingPack ||
    SwapStatus.packRejected ||
    SwapStatus.pickingUp ||
    SwapStatus.fitting => true,
    _ => false,
  };

  static List<EligibilityCheck> initialChecks() => [
    for (final t in CheckType.values) EligibilityCheck(t, CheckStatus.pending),
  ];

  /// Outcome once every check has resolved: any failure locks the cabinet.
  static SwapStatus outcome(List<EligibilityCheck> checks) {
    if (checks.any((c) => c.status == CheckStatus.failed)) return SwapStatus.locked;
    if (checks.every((c) => c.status == CheckStatus.passed)) return SwapStatus.verified;
    return SwapStatus.checking;
  }

  /// Evaluates the dues check from the rider's outstanding dues.
  static EligibilityCheck duesCheck(double duesInr, String Function(double) inr) => duesInr > 0
      ? EligibilityCheck(CheckType.noUnpaidDues, CheckStatus.failed, detail: '${inr(duesInr)} unpaid dues')
      : const EligibilityCheck(CheckType.noUnpaidDues, CheckStatus.passed);

  /// Rejects a returned pack the cabinet cannot accept (wrong id, overheating).
  static String? packRejection(PackInfo returned, {required String expectedId, double maxTempC = 55}) {
    if (returned.id != expectedId) return 'This isn’t the pack registered to your scooter (${returned.id}).';
    if ((returned.tempC ?? 0) > maxTempC) return 'The pack is too hot to accept. Let it cool and try again.';
    return null;
  }
}
