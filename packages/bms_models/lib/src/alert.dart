import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert.freezed.dart';
part 'alert.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum AlertSeverity { critical, warning, info }

@JsonEnum(fieldRename: FieldRename.snake)
enum AlertSource {
  controller('Controller'),
  heartbeat('Heartbeat'),

  /// Raised by a rider from the Rider app's Support screen
  /// (`POST /rider/support/tickets`), routed to the station's manager.
  rider('Rider report')
  ;

  const AlertSource(this.label);
  final String label;
}

/// Station alert: device-originated (e.g. `BMS_E12 Cell over-temperature`),
/// a missed heartbeat, or a rider's report ([AlertSource.rider]).
@freezed
abstract class Alert with _$Alert {
  const factory Alert({
    required String id,
    required String title,
    required String stationId,
    required String location,
    required AlertSource source,
    required AlertSeverity severity,
    required DateTime raisedAt,
    String? code,
    String? cabinetId,
    int? bayNumber,
    String? detail,

    /// Battery pack involved, when known (rider reports name their pack).
    String? packId,

    /// Who raised it, for rider reports, e.g. `Arjun Menon · +91 98470 12345`.
    String? reportedBy,
    String? issueId,
    String? workOrderId,
    @Default(false) bool resolved,
  }) = _Alert;

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);
}
