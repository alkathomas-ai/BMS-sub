// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'telemetry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PackTelemetry {

 String get packId; DateTime get at; int get soc; double get voltage; double get currentA; double get tempC; int get soh; bool get charging; String? get stationId; String? get cabinetId; int? get bayNumber; String? get faultCode;
/// Create a copy of PackTelemetry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackTelemetryCopyWith<PackTelemetry> get copyWith => _$PackTelemetryCopyWithImpl<PackTelemetry>(this as PackTelemetry, _$identity);

  /// Serializes this PackTelemetry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackTelemetry&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.at, at) || other.at == at)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.voltage, voltage) || other.voltage == voltage)&&(identical(other.currentA, currentA) || other.currentA == currentA)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.soh, soh) || other.soh == soh)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packId,at,soc,voltage,currentA,tempC,soh,charging,stationId,cabinetId,bayNumber,faultCode);

@override
String toString() {
  return 'PackTelemetry(packId: $packId, at: $at, soc: $soc, voltage: $voltage, currentA: $currentA, tempC: $tempC, soh: $soh, charging: $charging, stationId: $stationId, cabinetId: $cabinetId, bayNumber: $bayNumber, faultCode: $faultCode)';
}


}

/// @nodoc
abstract mixin class $PackTelemetryCopyWith<$Res>  {
  factory $PackTelemetryCopyWith(PackTelemetry value, $Res Function(PackTelemetry) _then) = _$PackTelemetryCopyWithImpl;
@useResult
$Res call({
 String packId, DateTime at, int soc, double voltage, double currentA, double tempC, int soh, bool charging, String? stationId, String? cabinetId, int? bayNumber, String? faultCode
});




}
/// @nodoc
class _$PackTelemetryCopyWithImpl<$Res>
    implements $PackTelemetryCopyWith<$Res> {
  _$PackTelemetryCopyWithImpl(this._self, this._then);

  final PackTelemetry _self;
  final $Res Function(PackTelemetry) _then;

/// Create a copy of PackTelemetry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packId = null,Object? at = null,Object? soc = null,Object? voltage = null,Object? currentA = null,Object? tempC = null,Object? soh = null,Object? charging = null,Object? stationId = freezed,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? faultCode = freezed,}) {
  return _then(_self.copyWith(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,voltage: null == voltage ? _self.voltage : voltage // ignore: cast_nullable_to_non_nullable
as double,currentA: null == currentA ? _self.currentA : currentA // ignore: cast_nullable_to_non_nullable
as double,tempC: null == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double,soh: null == soh ? _self.soh : soh // ignore: cast_nullable_to_non_nullable
as int,charging: null == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as bool,stationId: freezed == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String?,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackTelemetry].
extension PackTelemetryPatterns on PackTelemetry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackTelemetry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackTelemetry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackTelemetry value)  $default,){
final _that = this;
switch (_that) {
case _PackTelemetry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackTelemetry value)?  $default,){
final _that = this;
switch (_that) {
case _PackTelemetry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packId,  DateTime at,  int soc,  double voltage,  double currentA,  double tempC,  int soh,  bool charging,  String? stationId,  String? cabinetId,  int? bayNumber,  String? faultCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackTelemetry() when $default != null:
return $default(_that.packId,_that.at,_that.soc,_that.voltage,_that.currentA,_that.tempC,_that.soh,_that.charging,_that.stationId,_that.cabinetId,_that.bayNumber,_that.faultCode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packId,  DateTime at,  int soc,  double voltage,  double currentA,  double tempC,  int soh,  bool charging,  String? stationId,  String? cabinetId,  int? bayNumber,  String? faultCode)  $default,) {final _that = this;
switch (_that) {
case _PackTelemetry():
return $default(_that.packId,_that.at,_that.soc,_that.voltage,_that.currentA,_that.tempC,_that.soh,_that.charging,_that.stationId,_that.cabinetId,_that.bayNumber,_that.faultCode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packId,  DateTime at,  int soc,  double voltage,  double currentA,  double tempC,  int soh,  bool charging,  String? stationId,  String? cabinetId,  int? bayNumber,  String? faultCode)?  $default,) {final _that = this;
switch (_that) {
case _PackTelemetry() when $default != null:
return $default(_that.packId,_that.at,_that.soc,_that.voltage,_that.currentA,_that.tempC,_that.soh,_that.charging,_that.stationId,_that.cabinetId,_that.bayNumber,_that.faultCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackTelemetry implements PackTelemetry {
  const _PackTelemetry({required this.packId, required this.at, required this.soc, required this.voltage, required this.currentA, required this.tempC, required this.soh, this.charging = false, this.stationId, this.cabinetId, this.bayNumber, this.faultCode});
  factory _PackTelemetry.fromJson(Map<String, dynamic> json) => _$PackTelemetryFromJson(json);

@override final  String packId;
@override final  DateTime at;
@override final  int soc;
@override final  double voltage;
@override final  double currentA;
@override final  double tempC;
@override final  int soh;
@override@JsonKey() final  bool charging;
@override final  String? stationId;
@override final  String? cabinetId;
@override final  int? bayNumber;
@override final  String? faultCode;

/// Create a copy of PackTelemetry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackTelemetryCopyWith<_PackTelemetry> get copyWith => __$PackTelemetryCopyWithImpl<_PackTelemetry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackTelemetryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackTelemetry&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.at, at) || other.at == at)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.voltage, voltage) || other.voltage == voltage)&&(identical(other.currentA, currentA) || other.currentA == currentA)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.soh, soh) || other.soh == soh)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packId,at,soc,voltage,currentA,tempC,soh,charging,stationId,cabinetId,bayNumber,faultCode);

@override
String toString() {
  return 'PackTelemetry(packId: $packId, at: $at, soc: $soc, voltage: $voltage, currentA: $currentA, tempC: $tempC, soh: $soh, charging: $charging, stationId: $stationId, cabinetId: $cabinetId, bayNumber: $bayNumber, faultCode: $faultCode)';
}


}

/// @nodoc
abstract mixin class _$PackTelemetryCopyWith<$Res> implements $PackTelemetryCopyWith<$Res> {
  factory _$PackTelemetryCopyWith(_PackTelemetry value, $Res Function(_PackTelemetry) _then) = __$PackTelemetryCopyWithImpl;
@override @useResult
$Res call({
 String packId, DateTime at, int soc, double voltage, double currentA, double tempC, int soh, bool charging, String? stationId, String? cabinetId, int? bayNumber, String? faultCode
});




}
/// @nodoc
class __$PackTelemetryCopyWithImpl<$Res>
    implements _$PackTelemetryCopyWith<$Res> {
  __$PackTelemetryCopyWithImpl(this._self, this._then);

  final _PackTelemetry _self;
  final $Res Function(_PackTelemetry) _then;

/// Create a copy of PackTelemetry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packId = null,Object? at = null,Object? soc = null,Object? voltage = null,Object? currentA = null,Object? tempC = null,Object? soh = null,Object? charging = null,Object? stationId = freezed,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? faultCode = freezed,}) {
  return _then(_PackTelemetry(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,voltage: null == voltage ? _self.voltage : voltage // ignore: cast_nullable_to_non_nullable
as double,currentA: null == currentA ? _self.currentA : currentA // ignore: cast_nullable_to_non_nullable
as double,tempC: null == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double,soh: null == soh ? _self.soh : soh // ignore: cast_nullable_to_non_nullable
as int,charging: null == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as bool,stationId: freezed == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String?,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DeviceHeartbeat {

 String get stationId; DateTime get at; DeviceLinkState get state;
/// Create a copy of DeviceHeartbeat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceHeartbeatCopyWith<DeviceHeartbeat> get copyWith => _$DeviceHeartbeatCopyWithImpl<DeviceHeartbeat>(this as DeviceHeartbeat, _$identity);

  /// Serializes this DeviceHeartbeat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceHeartbeat&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.at, at) || other.at == at)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,at,state);

@override
String toString() {
  return 'DeviceHeartbeat(stationId: $stationId, at: $at, state: $state)';
}


}

/// @nodoc
abstract mixin class $DeviceHeartbeatCopyWith<$Res>  {
  factory $DeviceHeartbeatCopyWith(DeviceHeartbeat value, $Res Function(DeviceHeartbeat) _then) = _$DeviceHeartbeatCopyWithImpl;
@useResult
$Res call({
 String stationId, DateTime at, DeviceLinkState state
});




}
/// @nodoc
class _$DeviceHeartbeatCopyWithImpl<$Res>
    implements $DeviceHeartbeatCopyWith<$Res> {
  _$DeviceHeartbeatCopyWithImpl(this._self, this._then);

  final DeviceHeartbeat _self;
  final $Res Function(DeviceHeartbeat) _then;

/// Create a copy of DeviceHeartbeat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stationId = null,Object? at = null,Object? state = null,}) {
  return _then(_self.copyWith(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as DeviceLinkState,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceHeartbeat].
extension DeviceHeartbeatPatterns on DeviceHeartbeat {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceHeartbeat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceHeartbeat() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceHeartbeat value)  $default,){
final _that = this;
switch (_that) {
case _DeviceHeartbeat():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceHeartbeat value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceHeartbeat() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stationId,  DateTime at,  DeviceLinkState state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceHeartbeat() when $default != null:
return $default(_that.stationId,_that.at,_that.state);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stationId,  DateTime at,  DeviceLinkState state)  $default,) {final _that = this;
switch (_that) {
case _DeviceHeartbeat():
return $default(_that.stationId,_that.at,_that.state);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stationId,  DateTime at,  DeviceLinkState state)?  $default,) {final _that = this;
switch (_that) {
case _DeviceHeartbeat() when $default != null:
return $default(_that.stationId,_that.at,_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceHeartbeat implements DeviceHeartbeat {
  const _DeviceHeartbeat({required this.stationId, required this.at, required this.state});
  factory _DeviceHeartbeat.fromJson(Map<String, dynamic> json) => _$DeviceHeartbeatFromJson(json);

@override final  String stationId;
@override final  DateTime at;
@override final  DeviceLinkState state;

/// Create a copy of DeviceHeartbeat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceHeartbeatCopyWith<_DeviceHeartbeat> get copyWith => __$DeviceHeartbeatCopyWithImpl<_DeviceHeartbeat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceHeartbeatToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceHeartbeat&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.at, at) || other.at == at)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,at,state);

@override
String toString() {
  return 'DeviceHeartbeat(stationId: $stationId, at: $at, state: $state)';
}


}

/// @nodoc
abstract mixin class _$DeviceHeartbeatCopyWith<$Res> implements $DeviceHeartbeatCopyWith<$Res> {
  factory _$DeviceHeartbeatCopyWith(_DeviceHeartbeat value, $Res Function(_DeviceHeartbeat) _then) = __$DeviceHeartbeatCopyWithImpl;
@override @useResult
$Res call({
 String stationId, DateTime at, DeviceLinkState state
});




}
/// @nodoc
class __$DeviceHeartbeatCopyWithImpl<$Res>
    implements _$DeviceHeartbeatCopyWith<$Res> {
  __$DeviceHeartbeatCopyWithImpl(this._self, this._then);

  final _DeviceHeartbeat _self;
  final $Res Function(_DeviceHeartbeat) _then;

/// Create a copy of DeviceHeartbeat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stationId = null,Object? at = null,Object? state = null,}) {
  return _then(_DeviceHeartbeat(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as DeviceLinkState,
  ));
}


}

// dart format on
