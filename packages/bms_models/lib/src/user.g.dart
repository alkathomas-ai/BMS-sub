// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  organisation: json['organisation'] as String?,
  region: json['region'] as String?,
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'role': _$UserRoleEnumMap[instance.role]!,
  'organisation': ?instance.organisation,
  'region': ?instance.region,
};

const _$UserRoleEnumMap = {
  UserRole.stationManager: 'station_manager',
  UserRole.serviceManager: 'service_manager',
  UserRole.serviceEngineer: 'service_engineer',
  UserRole.rider: 'rider',
  UserRole.inventoryManager: 'inventory_manager',
  UserRole.superAdmin: 'super_admin',
};
