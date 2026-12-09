// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'operations.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SwapRecord {

 String get id; String get stationId; String get riderName; String get vehicle; DateTime get at; SwapStatus get status; String get packInId; int get packInSoc; String? get packOutId; int? get packOutSoc; int get amount; String? get reason; String? get bayLabel;
/// Create a copy of SwapRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SwapRecordCopyWith<SwapRecord> get copyWith => _$SwapRecordCopyWithImpl<SwapRecord>(this as SwapRecord, _$identity);

  /// Serializes this SwapRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SwapRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.riderName, riderName) || other.riderName == riderName)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.at, at) || other.at == at)&&(identical(other.status, status) || other.status == status)&&(identical(other.packInId, packInId) || other.packInId == packInId)&&(identical(other.packInSoc, packInSoc) || other.packInSoc == packInSoc)&&(identical(other.packOutId, packOutId) || other.packOutId == packOutId)&&(identical(other.packOutSoc, packOutSoc) || other.packOutSoc == packOutSoc)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.bayLabel, bayLabel) || other.bayLabel == bayLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,riderName,vehicle,at,status,packInId,packInSoc,packOutId,packOutSoc,amount,reason,bayLabel);

@override
String toString() {
  return 'SwapRecord(id: $id, stationId: $stationId, riderName: $riderName, vehicle: $vehicle, at: $at, status: $status, packInId: $packInId, packInSoc: $packInSoc, packOutId: $packOutId, packOutSoc: $packOutSoc, amount: $amount, reason: $reason, bayLabel: $bayLabel)';
}


}

/// @nodoc
abstract mixin class $SwapRecordCopyWith<$Res>  {
  factory $SwapRecordCopyWith(SwapRecord value, $Res Function(SwapRecord) _then) = _$SwapRecordCopyWithImpl;
@useResult
$Res call({
 String id, String stationId, String riderName, String vehicle, DateTime at, SwapStatus status, String packInId, int packInSoc, String? packOutId, int? packOutSoc, int amount, String? reason, String? bayLabel
});




}
/// @nodoc
class _$SwapRecordCopyWithImpl<$Res>
    implements $SwapRecordCopyWith<$Res> {
  _$SwapRecordCopyWithImpl(this._self, this._then);

  final SwapRecord _self;
  final $Res Function(SwapRecord) _then;

/// Create a copy of SwapRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stationId = null,Object? riderName = null,Object? vehicle = null,Object? at = null,Object? status = null,Object? packInId = null,Object? packInSoc = null,Object? packOutId = freezed,Object? packOutSoc = freezed,Object? amount = null,Object? reason = freezed,Object? bayLabel = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,riderName: null == riderName ? _self.riderName : riderName // ignore: cast_nullable_to_non_nullable
as String,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SwapStatus,packInId: null == packInId ? _self.packInId : packInId // ignore: cast_nullable_to_non_nullable
as String,packInSoc: null == packInSoc ? _self.packInSoc : packInSoc // ignore: cast_nullable_to_non_nullable
as int,packOutId: freezed == packOutId ? _self.packOutId : packOutId // ignore: cast_nullable_to_non_nullable
as String?,packOutSoc: freezed == packOutSoc ? _self.packOutSoc : packOutSoc // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,bayLabel: freezed == bayLabel ? _self.bayLabel : bayLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SwapRecord].
extension SwapRecordPatterns on SwapRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SwapRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SwapRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SwapRecord value)  $default,){
final _that = this;
switch (_that) {
case _SwapRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SwapRecord value)?  $default,){
final _that = this;
switch (_that) {
case _SwapRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String stationId,  String riderName,  String vehicle,  DateTime at,  SwapStatus status,  String packInId,  int packInSoc,  String? packOutId,  int? packOutSoc,  int amount,  String? reason,  String? bayLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SwapRecord() when $default != null:
return $default(_that.id,_that.stationId,_that.riderName,_that.vehicle,_that.at,_that.status,_that.packInId,_that.packInSoc,_that.packOutId,_that.packOutSoc,_that.amount,_that.reason,_that.bayLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String stationId,  String riderName,  String vehicle,  DateTime at,  SwapStatus status,  String packInId,  int packInSoc,  String? packOutId,  int? packOutSoc,  int amount,  String? reason,  String? bayLabel)  $default,) {final _that = this;
switch (_that) {
case _SwapRecord():
return $default(_that.id,_that.stationId,_that.riderName,_that.vehicle,_that.at,_that.status,_that.packInId,_that.packInSoc,_that.packOutId,_that.packOutSoc,_that.amount,_that.reason,_that.bayLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String stationId,  String riderName,  String vehicle,  DateTime at,  SwapStatus status,  String packInId,  int packInSoc,  String? packOutId,  int? packOutSoc,  int amount,  String? reason,  String? bayLabel)?  $default,) {final _that = this;
switch (_that) {
case _SwapRecord() when $default != null:
return $default(_that.id,_that.stationId,_that.riderName,_that.vehicle,_that.at,_that.status,_that.packInId,_that.packInSoc,_that.packOutId,_that.packOutSoc,_that.amount,_that.reason,_that.bayLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SwapRecord implements SwapRecord {
  const _SwapRecord({required this.id, required this.stationId, required this.riderName, required this.vehicle, required this.at, required this.status, required this.packInId, required this.packInSoc, this.packOutId, this.packOutSoc, this.amount = 0, this.reason, this.bayLabel});
  factory _SwapRecord.fromJson(Map<String, dynamic> json) => _$SwapRecordFromJson(json);

@override final  String id;
@override final  String stationId;
@override final  String riderName;
@override final  String vehicle;
@override final  DateTime at;
@override final  SwapStatus status;
@override final  String packInId;
@override final  int packInSoc;
@override final  String? packOutId;
@override final  int? packOutSoc;
@override@JsonKey() final  int amount;
@override final  String? reason;
@override final  String? bayLabel;

/// Create a copy of SwapRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SwapRecordCopyWith<_SwapRecord> get copyWith => __$SwapRecordCopyWithImpl<_SwapRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SwapRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SwapRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.riderName, riderName) || other.riderName == riderName)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.at, at) || other.at == at)&&(identical(other.status, status) || other.status == status)&&(identical(other.packInId, packInId) || other.packInId == packInId)&&(identical(other.packInSoc, packInSoc) || other.packInSoc == packInSoc)&&(identical(other.packOutId, packOutId) || other.packOutId == packOutId)&&(identical(other.packOutSoc, packOutSoc) || other.packOutSoc == packOutSoc)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.bayLabel, bayLabel) || other.bayLabel == bayLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,riderName,vehicle,at,status,packInId,packInSoc,packOutId,packOutSoc,amount,reason,bayLabel);

@override
String toString() {
  return 'SwapRecord(id: $id, stationId: $stationId, riderName: $riderName, vehicle: $vehicle, at: $at, status: $status, packInId: $packInId, packInSoc: $packInSoc, packOutId: $packOutId, packOutSoc: $packOutSoc, amount: $amount, reason: $reason, bayLabel: $bayLabel)';
}


}

/// @nodoc
abstract mixin class _$SwapRecordCopyWith<$Res> implements $SwapRecordCopyWith<$Res> {
  factory _$SwapRecordCopyWith(_SwapRecord value, $Res Function(_SwapRecord) _then) = __$SwapRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String stationId, String riderName, String vehicle, DateTime at, SwapStatus status, String packInId, int packInSoc, String? packOutId, int? packOutSoc, int amount, String? reason, String? bayLabel
});




}
/// @nodoc
class __$SwapRecordCopyWithImpl<$Res>
    implements _$SwapRecordCopyWith<$Res> {
  __$SwapRecordCopyWithImpl(this._self, this._then);

  final _SwapRecord _self;
  final $Res Function(_SwapRecord) _then;

/// Create a copy of SwapRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stationId = null,Object? riderName = null,Object? vehicle = null,Object? at = null,Object? status = null,Object? packInId = null,Object? packInSoc = null,Object? packOutId = freezed,Object? packOutSoc = freezed,Object? amount = null,Object? reason = freezed,Object? bayLabel = freezed,}) {
  return _then(_SwapRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,riderName: null == riderName ? _self.riderName : riderName // ignore: cast_nullable_to_non_nullable
as String,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SwapStatus,packInId: null == packInId ? _self.packInId : packInId // ignore: cast_nullable_to_non_nullable
as String,packInSoc: null == packInSoc ? _self.packInSoc : packInSoc // ignore: cast_nullable_to_non_nullable
as int,packOutId: freezed == packOutId ? _self.packOutId : packOutId // ignore: cast_nullable_to_non_nullable
as String?,packOutSoc: freezed == packOutSoc ? _self.packOutSoc : packOutSoc // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,bayLabel: freezed == bayLabel ? _self.bayLabel : bayLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DeviceCommand {

 String get id; CommandType get type; String get stationId; String? get cabinetId; int? get bayNumber; CommandStatus get status; DateTime get issuedAt; DateTime? get completedAt; String? get error;
/// Create a copy of DeviceCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceCommandCopyWith<DeviceCommand> get copyWith => _$DeviceCommandCopyWithImpl<DeviceCommand>(this as DeviceCommand, _$identity);

  /// Serializes this DeviceCommand to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceCommand&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,stationId,cabinetId,bayNumber,status,issuedAt,completedAt,error);

@override
String toString() {
  return 'DeviceCommand(id: $id, type: $type, stationId: $stationId, cabinetId: $cabinetId, bayNumber: $bayNumber, status: $status, issuedAt: $issuedAt, completedAt: $completedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class $DeviceCommandCopyWith<$Res>  {
  factory $DeviceCommandCopyWith(DeviceCommand value, $Res Function(DeviceCommand) _then) = _$DeviceCommandCopyWithImpl;
@useResult
$Res call({
 String id, CommandType type, String stationId, String? cabinetId, int? bayNumber, CommandStatus status, DateTime issuedAt, DateTime? completedAt, String? error
});




}
/// @nodoc
class _$DeviceCommandCopyWithImpl<$Res>
    implements $DeviceCommandCopyWith<$Res> {
  _$DeviceCommandCopyWithImpl(this._self, this._then);

  final DeviceCommand _self;
  final $Res Function(DeviceCommand) _then;

/// Create a copy of DeviceCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? stationId = null,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? status = null,Object? issuedAt = null,Object? completedAt = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CommandType,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CommandStatus,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceCommand].
extension DeviceCommandPatterns on DeviceCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceCommand value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceCommand() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceCommand value)  $default,){
final _that = this;
switch (_that) {
case _DeviceCommand():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceCommand value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceCommand() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CommandType type,  String stationId,  String? cabinetId,  int? bayNumber,  CommandStatus status,  DateTime issuedAt,  DateTime? completedAt,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceCommand() when $default != null:
return $default(_that.id,_that.type,_that.stationId,_that.cabinetId,_that.bayNumber,_that.status,_that.issuedAt,_that.completedAt,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CommandType type,  String stationId,  String? cabinetId,  int? bayNumber,  CommandStatus status,  DateTime issuedAt,  DateTime? completedAt,  String? error)  $default,) {final _that = this;
switch (_that) {
case _DeviceCommand():
return $default(_that.id,_that.type,_that.stationId,_that.cabinetId,_that.bayNumber,_that.status,_that.issuedAt,_that.completedAt,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CommandType type,  String stationId,  String? cabinetId,  int? bayNumber,  CommandStatus status,  DateTime issuedAt,  DateTime? completedAt,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _DeviceCommand() when $default != null:
return $default(_that.id,_that.type,_that.stationId,_that.cabinetId,_that.bayNumber,_that.status,_that.issuedAt,_that.completedAt,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceCommand implements DeviceCommand {
  const _DeviceCommand({required this.id, required this.type, required this.stationId, this.cabinetId, this.bayNumber, required this.status, required this.issuedAt, this.completedAt, this.error});
  factory _DeviceCommand.fromJson(Map<String, dynamic> json) => _$DeviceCommandFromJson(json);

@override final  String id;
@override final  CommandType type;
@override final  String stationId;
@override final  String? cabinetId;
@override final  int? bayNumber;
@override final  CommandStatus status;
@override final  DateTime issuedAt;
@override final  DateTime? completedAt;
@override final  String? error;

/// Create a copy of DeviceCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceCommandCopyWith<_DeviceCommand> get copyWith => __$DeviceCommandCopyWithImpl<_DeviceCommand>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceCommandToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceCommand&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,stationId,cabinetId,bayNumber,status,issuedAt,completedAt,error);

@override
String toString() {
  return 'DeviceCommand(id: $id, type: $type, stationId: $stationId, cabinetId: $cabinetId, bayNumber: $bayNumber, status: $status, issuedAt: $issuedAt, completedAt: $completedAt, error: $error)';
}


}

/// @nodoc
abstract mixin class _$DeviceCommandCopyWith<$Res> implements $DeviceCommandCopyWith<$Res> {
  factory _$DeviceCommandCopyWith(_DeviceCommand value, $Res Function(_DeviceCommand) _then) = __$DeviceCommandCopyWithImpl;
@override @useResult
$Res call({
 String id, CommandType type, String stationId, String? cabinetId, int? bayNumber, CommandStatus status, DateTime issuedAt, DateTime? completedAt, String? error
});




}
/// @nodoc
class __$DeviceCommandCopyWithImpl<$Res>
    implements _$DeviceCommandCopyWith<$Res> {
  __$DeviceCommandCopyWithImpl(this._self, this._then);

  final _DeviceCommand _self;
  final $Res Function(_DeviceCommand) _then;

/// Create a copy of DeviceCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? stationId = null,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? status = null,Object? issuedAt = null,Object? completedAt = freezed,Object? error = freezed,}) {
  return _then(_DeviceCommand(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CommandType,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CommandStatus,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppNotification {

 String get id; NotificationKind get kind; String get title; String get body; DateTime get createdAt; bool get read; String? get deepLink; String get tone;
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationCopyWith<AppNotification> get copyWith => _$AppNotificationCopyWithImpl<AppNotification>(this as AppNotification, _$identity);

  /// Serializes this AppNotification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.read, read) || other.read == read)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.tone, tone) || other.tone == tone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,title,body,createdAt,read,deepLink,tone);

@override
String toString() {
  return 'AppNotification(id: $id, kind: $kind, title: $title, body: $body, createdAt: $createdAt, read: $read, deepLink: $deepLink, tone: $tone)';
}


}

/// @nodoc
abstract mixin class $AppNotificationCopyWith<$Res>  {
  factory $AppNotificationCopyWith(AppNotification value, $Res Function(AppNotification) _then) = _$AppNotificationCopyWithImpl;
@useResult
$Res call({
 String id, NotificationKind kind, String title, String body, DateTime createdAt, bool read, String? deepLink, String tone
});




}
/// @nodoc
class _$AppNotificationCopyWithImpl<$Res>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._self, this._then);

  final AppNotification _self;
  final $Res Function(AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? read = null,Object? deepLink = freezed,Object? tone = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppNotification].
extension AppNotificationPatterns on AppNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotification value)  $default,){
final _that = this;
switch (_that) {
case _AppNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotification value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  NotificationKind kind,  String title,  String body,  DateTime createdAt,  bool read,  String? deepLink,  String tone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.createdAt,_that.read,_that.deepLink,_that.tone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  NotificationKind kind,  String title,  String body,  DateTime createdAt,  bool read,  String? deepLink,  String tone)  $default,) {final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that.id,_that.kind,_that.title,_that.body,_that.createdAt,_that.read,_that.deepLink,_that.tone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  NotificationKind kind,  String title,  String body,  DateTime createdAt,  bool read,  String? deepLink,  String tone)?  $default,) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.body,_that.createdAt,_that.read,_that.deepLink,_that.tone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppNotification implements AppNotification {
  const _AppNotification({required this.id, required this.kind, required this.title, required this.body, required this.createdAt, this.read = false, this.deepLink, this.tone = 'info'});
  factory _AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);

@override final  String id;
@override final  NotificationKind kind;
@override final  String title;
@override final  String body;
@override final  DateTime createdAt;
@override@JsonKey() final  bool read;
@override final  String? deepLink;
@override@JsonKey() final  String tone;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationCopyWith<_AppNotification> get copyWith => __$AppNotificationCopyWithImpl<_AppNotification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppNotificationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.read, read) || other.read == read)&&(identical(other.deepLink, deepLink) || other.deepLink == deepLink)&&(identical(other.tone, tone) || other.tone == tone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,title,body,createdAt,read,deepLink,tone);

@override
String toString() {
  return 'AppNotification(id: $id, kind: $kind, title: $title, body: $body, createdAt: $createdAt, read: $read, deepLink: $deepLink, tone: $tone)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationCopyWith<$Res> implements $AppNotificationCopyWith<$Res> {
  factory _$AppNotificationCopyWith(_AppNotification value, $Res Function(_AppNotification) _then) = __$AppNotificationCopyWithImpl;
@override @useResult
$Res call({
 String id, NotificationKind kind, String title, String body, DateTime createdAt, bool read, String? deepLink, String tone
});




}
/// @nodoc
class __$AppNotificationCopyWithImpl<$Res>
    implements _$AppNotificationCopyWith<$Res> {
  __$AppNotificationCopyWithImpl(this._self, this._then);

  final _AppNotification _self;
  final $Res Function(_AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? body = null,Object? createdAt = null,Object? read = null,Object? deepLink = freezed,Object? tone = null,}) {
  return _then(_AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NotificationKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,deepLink: freezed == deepLink ? _self.deepLink : deepLink // ignore: cast_nullable_to_non_nullable
as String?,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
