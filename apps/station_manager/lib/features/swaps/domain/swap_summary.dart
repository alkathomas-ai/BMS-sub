import 'package:bms_models/bms_models.dart';

/// Flat swap price from the designs (₹65). The backend has no daily swap
/// summary endpoint yet, so revenue is derived from it.
const kSwapTariff = 65;

/// Today's swap summary for one station.
class SwapSummary {
  const SwapSummary({required this.completed, required this.rejected, required this.interrupted});

  /// [swapsToday] is the station's completed-swap counter; the record list
  /// only carries the most recent swaps, so it supplies the failure counts.
  factory SwapSummary.of(List<SwapRecord> records, {required int swapsToday}) {
    int count(SwapStatus s) => records.where((r) => r.status == s).length;
    final completed = count(SwapStatus.completed);
    return SwapSummary(
      completed: swapsToday > completed ? swapsToday : completed,
      rejected: count(SwapStatus.rejected),
      interrupted: count(SwapStatus.interrupted),
    );
  }

  final int completed;
  final int rejected;
  final int interrupted;

  int get attempts => completed + rejected + interrupted;
  int get revenue => completed * kSwapTariff;
  int get completionPercent => attempts == 0 ? 0 : (completed * 100 / attempts).round();
}
