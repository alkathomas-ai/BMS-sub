import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// Every BMS role. Only the first three (plus rider) sign in to the mobile
/// apps; Inventory Manager and Super Admin are web-console roles.
@JsonEnum(fieldRename: FieldRename.snake)
enum UserRole {
  stationManager('Station Manager'),
  serviceManager('Service Manager'),
  serviceEngineer('Service Engineer'),
  rider('Rider'),
  inventoryManager('Inventory Manager'),
  superAdmin('Super Admin')
  ;

  const UserRole(this.label);
  final String label;

  bool get isWebConsoleRole => this == inventoryManager || this == superAdmin;
}

@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String name,
    required String phone,
    required UserRole role,
    String? organisation,
    String? region,
  }) = _AppUser;

  const AppUser._();

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
