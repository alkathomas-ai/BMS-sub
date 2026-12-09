import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert.freezed.dart';
part 'alert.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum AlertSeverity { critical, warning, info }

@JsonEnum(fieldRename: FieldRename.snake)
enum AlertSource {
  controller('Controller'),
  heartbeat('Heartbeat');

  const AlertSource(this.label);
  final String label;
}

/// Device-originated alert (e.g. `BMS_E12 Cell over-temperature`).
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
    String? issueId,
    String? workOrderId,
    @Default(false) bool resolved,
  }) = _Alert;

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);
}
