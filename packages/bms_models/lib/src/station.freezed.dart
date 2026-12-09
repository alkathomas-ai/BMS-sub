// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Pack {

 String get id; String get make; int get soc; double get tempC; double get voltage; int get soh; int get cycles;
/// Create a copy of Pack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackCopyWith<Pack> get copyWith => _$PackCopyWithImpl<Pack>(this as Pack, _$identity);

  /// Serializes this Pack to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pack&&(identical(other.id, id) || other.id == id)&&(identical(other.make, make) || other.make == make)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.voltage, voltage) || other.voltage == voltage)&&(identical(other.soh, soh) || other.soh == soh)&&(identical(other.cycles, cycles) || other.cycles == cycles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,make,soc,tempC,voltage,soh,cycles);

@override
String toString() {
  return 'Pack(id: $id, make: $make, soc: $soc, tempC: $tempC, voltage: $voltage, soh: $soh, cycles: $cycles)';
}


}

/// @nodoc
abstract mixin class $PackCopyWith<$Res>  {
  factory $PackCopyWith(Pack value, $Res Function(Pack) _then) = _$PackCopyWithImpl;
@useResult
$Res call({
 String id, String make, int soc, double tempC, double voltage, int soh, int cycles
});




}
/// @nodoc
class _$PackCopyWithImpl<$Res>
    implements $PackCopyWith<$Res> {
  _$PackCopyWithImpl(this._self, this._then);

  final Pack _self;
  final $Res Function(Pack) _then;

/// Create a copy of Pack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? make = null,Object? soc = null,Object? tempC = null,Object? voltage = null,Object? soh = null,Object? cycles = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,make: null == make ? _self.make : make // ignore: cast_nullable_to_non_nullable
as String,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,tempC: null == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double,voltage: null == voltage ? _self.voltage : voltage // ignore: cast_nullable_to_non_nullable
as double,soh: null == soh ? _self.soh : soh // ignore: cast_nullable_to_non_nullable
as int,cycles: null == cycles ? _self.cycles : cycles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Pack].
extension PackPatterns on Pack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pack value)  $default,){
final _that = this;
switch (_that) {
case _Pack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pack value)?  $default,){
final _that = this;
switch (_that) {
case _Pack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String make,  int soc,  double tempC,  double voltage,  int soh,  int cycles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pack() when $default != null:
return $default(_that.id,_that.make,_that.soc,_that.tempC,_that.voltage,_that.soh,_that.cycles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String make,  int soc,  double tempC,  double voltage,  int soh,  int cycles)  $default,) {final _that = this;
switch (_that) {
case _Pack():
return $default(_that.id,_that.make,_that.soc,_that.tempC,_that.voltage,_that.soh,_that.cycles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String make,  int soc,  double tempC,  double voltage,  int soh,  int cycles)?  $default,) {final _that = this;
switch (_that) {
case _Pack() when $default != null:
return $default(_that.id,_that.make,_that.soc,_that.tempC,_that.voltage,_that.soh,_that.cycles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Pack implements Pack {
  const _Pack({required this.id, this.make = 'Exicom', required this.soc, required this.tempC, this.voltage = 51.8, this.soh = 100, this.cycles = 0});
  factory _Pack.fromJson(Map<String, dynamic> json) => _$PackFromJson(json);

@override final  String id;
@override@JsonKey() final  String make;
@override final  int soc;
@override final  double tempC;
@override@JsonKey() final  double voltage;
@override@JsonKey() final  int soh;
@override@JsonKey() final  int cycles;

/// Create a copy of Pack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackCopyWith<_Pack> get copyWith => __$PackCopyWithImpl<_Pack>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pack&&(identical(other.id, id) || other.id == id)&&(identical(other.make, make) || other.make == make)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.tempC, tempC) || other.tempC == tempC)&&(identical(other.voltage, voltage) || other.voltage == voltage)&&(identical(other.soh, soh) || other.soh == soh)&&(identical(other.cycles, cycles) || other.cycles == cycles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,make,soc,tempC,voltage,soh,cycles);

@override
String toString() {
  return 'Pack(id: $id, make: $make, soc: $soc, tempC: $tempC, voltage: $voltage, soh: $soh, cycles: $cycles)';
}


}

/// @nodoc
abstract mixin class _$PackCopyWith<$Res> implements $PackCopyWith<$Res> {
  factory _$PackCopyWith(_Pack value, $Res Function(_Pack) _then) = __$PackCopyWithImpl;
@override @useResult
$Res call({
 String id, String make, int soc, double tempC, double voltage, int soh, int cycles
});




}
/// @nodoc
class __$PackCopyWithImpl<$Res>
    implements _$PackCopyWith<$Res> {
  __$PackCopyWithImpl(this._self, this._then);

  final _Pack _self;
  final $Res Function(_Pack) _then;

/// Create a copy of Pack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? make = null,Object? soc = null,Object? tempC = null,Object? voltage = null,Object? soh = null,Object? cycles = null,}) {
  return _then(_Pack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,make: null == make ? _self.make : make // ignore: cast_nullable_to_non_nullable
as String,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,tempC: null == tempC ? _self.tempC : tempC // ignore: cast_nullable_to_non_nullable
as double,voltage: null == voltage ? _self.voltage : voltage // ignore: cast_nullable_to_non_nullable
as double,soh: null == soh ? _self.soh : soh // ignore: cast_nullable_to_non_nullable
as int,cycles: null == cycles ? _self.cycles : cycles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Bay {

 String get cabinetId; int get number; BayState get state; Pack? get pack; bool get lockedOut; bool get doorOpen; String? get workOrderId; String? get faultCode; DateTime? get faultSince; DateTime? get holdUntil;
/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BayCopyWith<Bay> get copyWith => _$BayCopyWithImpl<Bay>(this as Bay, _$identity);

  /// Serializes this Bay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Bay&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.number, number) || other.number == number)&&(identical(other.state, state) || other.state == state)&&(identical(other.pack, pack) || other.pack == pack)&&(identical(other.lockedOut, lockedOut) || other.lockedOut == lockedOut)&&(identical(other.doorOpen, doorOpen) || other.doorOpen == doorOpen)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode)&&(identical(other.faultSince, faultSince) || other.faultSince == faultSince)&&(identical(other.holdUntil, holdUntil) || other.holdUntil == holdUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cabinetId,number,state,pack,lockedOut,doorOpen,workOrderId,faultCode,faultSince,holdUntil);

@override
String toString() {
  return 'Bay(cabinetId: $cabinetId, number: $number, state: $state, pack: $pack, lockedOut: $lockedOut, doorOpen: $doorOpen, workOrderId: $workOrderId, faultCode: $faultCode, faultSince: $faultSince, holdUntil: $holdUntil)';
}


}

/// @nodoc
abstract mixin class $BayCopyWith<$Res>  {
  factory $BayCopyWith(Bay value, $Res Function(Bay) _then) = _$BayCopyWithImpl;
@useResult
$Res call({
 String cabinetId, int number, BayState state, Pack? pack, bool lockedOut, bool doorOpen, String? workOrderId, String? faultCode, DateTime? faultSince, DateTime? holdUntil
});


$PackCopyWith<$Res>? get pack;

}
/// @nodoc
class _$BayCopyWithImpl<$Res>
    implements $BayCopyWith<$Res> {
  _$BayCopyWithImpl(this._self, this._then);

  final Bay _self;
  final $Res Function(Bay) _then;

/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cabinetId = null,Object? number = null,Object? state = null,Object? pack = freezed,Object? lockedOut = null,Object? doorOpen = null,Object? workOrderId = freezed,Object? faultCode = freezed,Object? faultSince = freezed,Object? holdUntil = freezed,}) {
  return _then(_self.copyWith(
cabinetId: null == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BayState,pack: freezed == pack ? _self.pack : pack // ignore: cast_nullable_to_non_nullable
as Pack?,lockedOut: null == lockedOut ? _self.lockedOut : lockedOut // ignore: cast_nullable_to_non_nullable
as bool,doorOpen: null == doorOpen ? _self.doorOpen : doorOpen // ignore: cast_nullable_to_non_nullable
as bool,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,faultSince: freezed == faultSince ? _self.faultSince : faultSince // ignore: cast_nullable_to_non_nullable
as DateTime?,holdUntil: freezed == holdUntil ? _self.holdUntil : holdUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackCopyWith<$Res>? get pack {
    if (_self.pack == null) {
    return null;
  }

  return $PackCopyWith<$Res>(_self.pack!, (value) {
    return _then(_self.copyWith(pack: value));
  });
}
}


/// Adds pattern-matching-related methods to [Bay].
extension BayPatterns on Bay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Bay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Bay value)  $default,){
final _that = this;
switch (_that) {
case _Bay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Bay value)?  $default,){
final _that = this;
switch (_that) {
case _Bay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String cabinetId,  int number,  BayState state,  Pack? pack,  bool lockedOut,  bool doorOpen,  String? workOrderId,  String? faultCode,  DateTime? faultSince,  DateTime? holdUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bay() when $default != null:
return $default(_that.cabinetId,_that.number,_that.state,_that.pack,_that.lockedOut,_that.doorOpen,_that.workOrderId,_that.faultCode,_that.faultSince,_that.holdUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String cabinetId,  int number,  BayState state,  Pack? pack,  bool lockedOut,  bool doorOpen,  String? workOrderId,  String? faultCode,  DateTime? faultSince,  DateTime? holdUntil)  $default,) {final _that = this;
switch (_that) {
case _Bay():
return $default(_that.cabinetId,_that.number,_that.state,_that.pack,_that.lockedOut,_that.doorOpen,_that.workOrderId,_that.faultCode,_that.faultSince,_that.holdUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String cabinetId,  int number,  BayState state,  Pack? pack,  bool lockedOut,  bool doorOpen,  String? workOrderId,  String? faultCode,  DateTime? faultSince,  DateTime? holdUntil)?  $default,) {final _that = this;
switch (_that) {
case _Bay() when $default != null:
return $default(_that.cabinetId,_that.number,_that.state,_that.pack,_that.lockedOut,_that.doorOpen,_that.workOrderId,_that.faultCode,_that.faultSince,_that.holdUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Bay extends Bay {
  const _Bay({required this.cabinetId, required this.number, required this.state, this.pack, this.lockedOut = false, this.doorOpen = false, this.workOrderId, this.faultCode, this.faultSince, this.holdUntil}): super._();
  factory _Bay.fromJson(Map<String, dynamic> json) => _$BayFromJson(json);

@override final  String cabinetId;
@override final  int number;
@override final  BayState state;
@override final  Pack? pack;
@override@JsonKey() final  bool lockedOut;
@override@JsonKey() final  bool doorOpen;
@override final  String? workOrderId;
@override final  String? faultCode;
@override final  DateTime? faultSince;
@override final  DateTime? holdUntil;

/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BayCopyWith<_Bay> get copyWith => __$BayCopyWithImpl<_Bay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BayToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bay&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.number, number) || other.number == number)&&(identical(other.state, state) || other.state == state)&&(identical(other.pack, pack) || other.pack == pack)&&(identical(other.lockedOut, lockedOut) || other.lockedOut == lockedOut)&&(identical(other.doorOpen, doorOpen) || other.doorOpen == doorOpen)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode)&&(identical(other.faultSince, faultSince) || other.faultSince == faultSince)&&(identical(other.holdUntil, holdUntil) || other.holdUntil == holdUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cabinetId,number,state,pack,lockedOut,doorOpen,workOrderId,faultCode,faultSince,holdUntil);

@override
String toString() {
  return 'Bay(cabinetId: $cabinetId, number: $number, state: $state, pack: $pack, lockedOut: $lockedOut, doorOpen: $doorOpen, workOrderId: $workOrderId, faultCode: $faultCode, faultSince: $faultSince, holdUntil: $holdUntil)';
}


}

/// @nodoc
abstract mixin class _$BayCopyWith<$Res> implements $BayCopyWith<$Res> {
  factory _$BayCopyWith(_Bay value, $Res Function(_Bay) _then) = __$BayCopyWithImpl;
@override @useResult
$Res call({
 String cabinetId, int number, BayState state, Pack? pack, bool lockedOut, bool doorOpen, String? workOrderId, String? faultCode, DateTime? faultSince, DateTime? holdUntil
});


@override $PackCopyWith<$Res>? get pack;

}
/// @nodoc
class __$BayCopyWithImpl<$Res>
    implements _$BayCopyWith<$Res> {
  __$BayCopyWithImpl(this._self, this._then);

  final _Bay _self;
  final $Res Function(_Bay) _then;

/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cabinetId = null,Object? number = null,Object? state = null,Object? pack = freezed,Object? lockedOut = null,Object? doorOpen = null,Object? workOrderId = freezed,Object? faultCode = freezed,Object? faultSince = freezed,Object? holdUntil = freezed,}) {
  return _then(_Bay(
cabinetId: null == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BayState,pack: freezed == pack ? _self.pack : pack // ignore: cast_nullable_to_non_nullable
as Pack?,lockedOut: null == lockedOut ? _self.lockedOut : lockedOut // ignore: cast_nullable_to_non_nullable
as bool,doorOpen: null == doorOpen ? _self.doorOpen : doorOpen // ignore: cast_nullable_to_non_nullable
as bool,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,faultSince: freezed == faultSince ? _self.faultSince : faultSince // ignore: cast_nullable_to_non_nullable
as DateTime?,holdUntil: freezed == holdUntil ? _self.holdUntil : holdUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Bay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PackCopyWith<$Res>? get pack {
    if (_self.pack == null) {
    return null;
  }

  return $PackCopyWith<$Res>(_self.pack!, (value) {
    return _then(_self.copyWith(pack: value));
  });
}
}


/// @nodoc
mixin _$Cabinet {

 String get id; String get stationId; String? get locationHint; bool get online; List<Bay> get bays;
/// Create a copy of Cabinet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CabinetCopyWith<Cabinet> get copyWith => _$CabinetCopyWithImpl<Cabinet>(this as Cabinet, _$identity);

  /// Serializes this Cabinet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Cabinet&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.locationHint, locationHint) || other.locationHint == locationHint)&&(identical(other.online, online) || other.online == online)&&const DeepCollectionEquality().equals(other.bays, bays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,locationHint,online,const DeepCollectionEquality().hash(bays));

@override
String toString() {
  return 'Cabinet(id: $id, stationId: $stationId, locationHint: $locationHint, online: $online, bays: $bays)';
}


}

/// @nodoc
abstract mixin class $CabinetCopyWith<$Res>  {
  factory $CabinetCopyWith(Cabinet value, $Res Function(Cabinet) _then) = _$CabinetCopyWithImpl;
@useResult
$Res call({
 String id, String stationId, String? locationHint, bool online, List<Bay> bays
});




}
/// @nodoc
class _$CabinetCopyWithImpl<$Res>
    implements $CabinetCopyWith<$Res> {
  _$CabinetCopyWithImpl(this._self, this._then);

  final Cabinet _self;
  final $Res Function(Cabinet) _then;

/// Create a copy of Cabinet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stationId = null,Object? locationHint = freezed,Object? online = null,Object? bays = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,locationHint: freezed == locationHint ? _self.locationHint : locationHint // ignore: cast_nullable_to_non_nullable
as String?,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,bays: null == bays ? _self.bays : bays // ignore: cast_nullable_to_non_nullable
as List<Bay>,
  ));
}

}


/// Adds pattern-matching-related methods to [Cabinet].
extension CabinetPatterns on Cabinet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Cabinet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Cabinet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Cabinet value)  $default,){
final _that = this;
switch (_that) {
case _Cabinet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Cabinet value)?  $default,){
final _that = this;
switch (_that) {
case _Cabinet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String stationId,  String? locationHint,  bool online,  List<Bay> bays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Cabinet() when $default != null:
return $default(_that.id,_that.stationId,_that.locationHint,_that.online,_that.bays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String stationId,  String? locationHint,  bool online,  List<Bay> bays)  $default,) {final _that = this;
switch (_that) {
case _Cabinet():
return $default(_that.id,_that.stationId,_that.locationHint,_that.online,_that.bays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String stationId,  String? locationHint,  bool online,  List<Bay> bays)?  $default,) {final _that = this;
switch (_that) {
case _Cabinet() when $default != null:
return $default(_that.id,_that.stationId,_that.locationHint,_that.online,_that.bays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Cabinet implements Cabinet {
  const _Cabinet({required this.id, required this.stationId, this.locationHint, this.online = true, final  List<Bay> bays = const []}): _bays = bays;
  factory _Cabinet.fromJson(Map<String, dynamic> json) => _$CabinetFromJson(json);

@override final  String id;
@override final  String stationId;
@override final  String? locationHint;
@override@JsonKey() final  bool online;
 final  List<Bay> _bays;
@override@JsonKey() List<Bay> get bays {
  if (_bays is EqualUnmodifiableListView) return _bays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bays);
}


/// Create a copy of Cabinet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CabinetCopyWith<_Cabinet> get copyWith => __$CabinetCopyWithImpl<_Cabinet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CabinetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Cabinet&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.locationHint, locationHint) || other.locationHint == locationHint)&&(identical(other.online, online) || other.online == online)&&const DeepCollectionEquality().equals(other._bays, _bays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,locationHint,online,const DeepCollectionEquality().hash(_bays));

@override
String toString() {
  return 'Cabinet(id: $id, stationId: $stationId, locationHint: $locationHint, online: $online, bays: $bays)';
}


}

/// @nodoc
abstract mixin class _$CabinetCopyWith<$Res> implements $CabinetCopyWith<$Res> {
  factory _$CabinetCopyWith(_Cabinet value, $Res Function(_Cabinet) _then) = __$CabinetCopyWithImpl;
@override @useResult
$Res call({
 String id, String stationId, String? locationHint, bool online, List<Bay> bays
});




}
/// @nodoc
class __$CabinetCopyWithImpl<$Res>
    implements _$CabinetCopyWith<$Res> {
  __$CabinetCopyWithImpl(this._self, this._then);

  final _Cabinet _self;
  final $Res Function(_Cabinet) _then;

/// Create a copy of Cabinet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stationId = null,Object? locationHint = freezed,Object? online = null,Object? bays = null,}) {
  return _then(_Cabinet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,locationHint: freezed == locationHint ? _self.locationHint : locationHint // ignore: cast_nullable_to_non_nullable
as String?,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,bays: null == bays ? _self._bays : bays // ignore: cast_nullable_to_non_nullable
as List<Bay>,
  ));
}


}


/// @nodoc
mixin _$ChargingSessionInfo {

 String get vehicle; int get minutes; int get soc; double get powerKw;
/// Create a copy of ChargingSessionInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargingSessionInfoCopyWith<ChargingSessionInfo> get copyWith => _$ChargingSessionInfoCopyWithImpl<ChargingSessionInfo>(this as ChargingSessionInfo, _$identity);

  /// Serializes this ChargingSessionInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChargingSessionInfo&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.powerKw, powerKw) || other.powerKw == powerKw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicle,minutes,soc,powerKw);

@override
String toString() {
  return 'ChargingSessionInfo(vehicle: $vehicle, minutes: $minutes, soc: $soc, powerKw: $powerKw)';
}


}

/// @nodoc
abstract mixin class $ChargingSessionInfoCopyWith<$Res>  {
  factory $ChargingSessionInfoCopyWith(ChargingSessionInfo value, $Res Function(ChargingSessionInfo) _then) = _$ChargingSessionInfoCopyWithImpl;
@useResult
$Res call({
 String vehicle, int minutes, int soc, double powerKw
});




}
/// @nodoc
class _$ChargingSessionInfoCopyWithImpl<$Res>
    implements $ChargingSessionInfoCopyWith<$Res> {
  _$ChargingSessionInfoCopyWithImpl(this._self, this._then);

  final ChargingSessionInfo _self;
  final $Res Function(ChargingSessionInfo) _then;

/// Create a copy of ChargingSessionInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vehicle = null,Object? minutes = null,Object? soc = null,Object? powerKw = null,}) {
  return _then(_self.copyWith(
vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,powerKw: null == powerKw ? _self.powerKw : powerKw // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ChargingSessionInfo].
extension ChargingSessionInfoPatterns on ChargingSessionInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChargingSessionInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChargingSessionInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChargingSessionInfo value)  $default,){
final _that = this;
switch (_that) {
case _ChargingSessionInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChargingSessionInfo value)?  $default,){
final _that = this;
switch (_that) {
case _ChargingSessionInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vehicle,  int minutes,  int soc,  double powerKw)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChargingSessionInfo() when $default != null:
return $default(_that.vehicle,_that.minutes,_that.soc,_that.powerKw);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vehicle,  int minutes,  int soc,  double powerKw)  $default,) {final _that = this;
switch (_that) {
case _ChargingSessionInfo():
return $default(_that.vehicle,_that.minutes,_that.soc,_that.powerKw);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vehicle,  int minutes,  int soc,  double powerKw)?  $default,) {final _that = this;
switch (_that) {
case _ChargingSessionInfo() when $default != null:
return $default(_that.vehicle,_that.minutes,_that.soc,_that.powerKw);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChargingSessionInfo implements ChargingSessionInfo {
  const _ChargingSessionInfo({required this.vehicle, required this.minutes, required this.soc, required this.powerKw});
  factory _ChargingSessionInfo.fromJson(Map<String, dynamic> json) => _$ChargingSessionInfoFromJson(json);

@override final  String vehicle;
@override final  int minutes;
@override final  int soc;
@override final  double powerKw;

/// Create a copy of ChargingSessionInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargingSessionInfoCopyWith<_ChargingSessionInfo> get copyWith => __$ChargingSessionInfoCopyWithImpl<_ChargingSessionInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChargingSessionInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChargingSessionInfo&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.soc, soc) || other.soc == soc)&&(identical(other.powerKw, powerKw) || other.powerKw == powerKw));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicle,minutes,soc,powerKw);

@override
String toString() {
  return 'ChargingSessionInfo(vehicle: $vehicle, minutes: $minutes, soc: $soc, powerKw: $powerKw)';
}


}

/// @nodoc
abstract mixin class _$ChargingSessionInfoCopyWith<$Res> implements $ChargingSessionInfoCopyWith<$Res> {
  factory _$ChargingSessionInfoCopyWith(_ChargingSessionInfo value, $Res Function(_ChargingSessionInfo) _then) = __$ChargingSessionInfoCopyWithImpl;
@override @useResult
$Res call({
 String vehicle, int minutes, int soc, double powerKw
});




}
/// @nodoc
class __$ChargingSessionInfoCopyWithImpl<$Res>
    implements _$ChargingSessionInfoCopyWith<$Res> {
  __$ChargingSessionInfoCopyWithImpl(this._self, this._then);

  final _ChargingSessionInfo _self;
  final $Res Function(_ChargingSessionInfo) _then;

/// Create a copy of ChargingSessionInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vehicle = null,Object? minutes = null,Object? soc = null,Object? powerKw = null,}) {
  return _then(_ChargingSessionInfo(
vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,soc: null == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int,powerKw: null == powerKw ? _self.powerKw : powerKw // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$Charger {

 String get id; String get stationId; String get name; String get connector; double get powerKw; ChargerState get state; ChargingSessionInfo? get session;
/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargerCopyWith<Charger> get copyWith => _$ChargerCopyWithImpl<Charger>(this as Charger, _$identity);

  /// Serializes this Charger to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Charger&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.connector, connector) || other.connector == connector)&&(identical(other.powerKw, powerKw) || other.powerKw == powerKw)&&(identical(other.state, state) || other.state == state)&&(identical(other.session, session) || other.session == session));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,name,connector,powerKw,state,session);

@override
String toString() {
  return 'Charger(id: $id, stationId: $stationId, name: $name, connector: $connector, powerKw: $powerKw, state: $state, session: $session)';
}


}

/// @nodoc
abstract mixin class $ChargerCopyWith<$Res>  {
  factory $ChargerCopyWith(Charger value, $Res Function(Charger) _then) = _$ChargerCopyWithImpl;
@useResult
$Res call({
 String id, String stationId, String name, String connector, double powerKw, ChargerState state, ChargingSessionInfo? session
});


$ChargingSessionInfoCopyWith<$Res>? get session;

}
/// @nodoc
class _$ChargerCopyWithImpl<$Res>
    implements $ChargerCopyWith<$Res> {
  _$ChargerCopyWithImpl(this._self, this._then);

  final Charger _self;
  final $Res Function(Charger) _then;

/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stationId = null,Object? name = null,Object? connector = null,Object? powerKw = null,Object? state = null,Object? session = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,connector: null == connector ? _self.connector : connector // ignore: cast_nullable_to_non_nullable
as String,powerKw: null == powerKw ? _self.powerKw : powerKw // ignore: cast_nullable_to_non_nullable
as double,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ChargerState,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as ChargingSessionInfo?,
  ));
}
/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChargingSessionInfoCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $ChargingSessionInfoCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [Charger].
extension ChargerPatterns on Charger {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Charger value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Charger() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Charger value)  $default,){
final _that = this;
switch (_that) {
case _Charger():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Charger value)?  $default,){
final _that = this;
switch (_that) {
case _Charger() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String stationId,  String name,  String connector,  double powerKw,  ChargerState state,  ChargingSessionInfo? session)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Charger() when $default != null:
return $default(_that.id,_that.stationId,_that.name,_that.connector,_that.powerKw,_that.state,_that.session);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String stationId,  String name,  String connector,  double powerKw,  ChargerState state,  ChargingSessionInfo? session)  $default,) {final _that = this;
switch (_that) {
case _Charger():
return $default(_that.id,_that.stationId,_that.name,_that.connector,_that.powerKw,_that.state,_that.session);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String stationId,  String name,  String connector,  double powerKw,  ChargerState state,  ChargingSessionInfo? session)?  $default,) {final _that = this;
switch (_that) {
case _Charger() when $default != null:
return $default(_that.id,_that.stationId,_that.name,_that.connector,_that.powerKw,_that.state,_that.session);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Charger implements Charger {
  const _Charger({required this.id, required this.stationId, required this.name, required this.connector, required this.powerKw, required this.state, this.session});
  factory _Charger.fromJson(Map<String, dynamic> json) => _$ChargerFromJson(json);

@override final  String id;
@override final  String stationId;
@override final  String name;
@override final  String connector;
@override final  double powerKw;
@override final  ChargerState state;
@override final  ChargingSessionInfo? session;

/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargerCopyWith<_Charger> get copyWith => __$ChargerCopyWithImpl<_Charger>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChargerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Charger&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.name, name) || other.name == name)&&(identical(other.connector, connector) || other.connector == connector)&&(identical(other.powerKw, powerKw) || other.powerKw == powerKw)&&(identical(other.state, state) || other.state == state)&&(identical(other.session, session) || other.session == session));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,name,connector,powerKw,state,session);

@override
String toString() {
  return 'Charger(id: $id, stationId: $stationId, name: $name, connector: $connector, powerKw: $powerKw, state: $state, session: $session)';
}


}

/// @nodoc
abstract mixin class _$ChargerCopyWith<$Res> implements $ChargerCopyWith<$Res> {
  factory _$ChargerCopyWith(_Charger value, $Res Function(_Charger) _then) = __$ChargerCopyWithImpl;
@override @useResult
$Res call({
 String id, String stationId, String name, String connector, double powerKw, ChargerState state, ChargingSessionInfo? session
});


@override $ChargingSessionInfoCopyWith<$Res>? get session;

}
/// @nodoc
class __$ChargerCopyWithImpl<$Res>
    implements _$ChargerCopyWith<$Res> {
  __$ChargerCopyWithImpl(this._self, this._then);

  final _Charger _self;
  final $Res Function(_Charger) _then;

/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stationId = null,Object? name = null,Object? connector = null,Object? powerKw = null,Object? state = null,Object? session = freezed,}) {
  return _then(_Charger(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,connector: null == connector ? _self.connector : connector // ignore: cast_nullable_to_non_nullable
as String,powerKw: null == powerKw ? _self.powerKw : powerKw // ignore: cast_nullable_to_non_nullable
as double,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ChargerState,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as ChargingSessionInfo?,
  ));
}

/// Create a copy of Charger
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChargingSessionInfoCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $ChargingSessionInfoCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// @nodoc
mixin _$Station {

 String get id; String get name; String get area; StationMode get mode; DateTime? get lastHeartbeatAt; List<Cabinet> get cabinets; List<Charger> get chargers; int get swapsToday; double? get lat; double? get lng;
/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StationCopyWith<Station> get copyWith => _$StationCopyWithImpl<Station>(this as Station, _$identity);

  /// Serializes this Station to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Station&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.area, area) || other.area == area)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.lastHeartbeatAt, lastHeartbeatAt) || other.lastHeartbeatAt == lastHeartbeatAt)&&const DeepCollectionEquality().equals(other.cabinets, cabinets)&&const DeepCollectionEquality().equals(other.chargers, chargers)&&(identical(other.swapsToday, swapsToday) || other.swapsToday == swapsToday)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,area,mode,lastHeartbeatAt,const DeepCollectionEquality().hash(cabinets),const DeepCollectionEquality().hash(chargers),swapsToday,lat,lng);

@override
String toString() {
  return 'Station(id: $id, name: $name, area: $area, mode: $mode, lastHeartbeatAt: $lastHeartbeatAt, cabinets: $cabinets, chargers: $chargers, swapsToday: $swapsToday, lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class $StationCopyWith<$Res>  {
  factory $StationCopyWith(Station value, $Res Function(Station) _then) = _$StationCopyWithImpl;
@useResult
$Res call({
 String id, String name, String area, StationMode mode, DateTime? lastHeartbeatAt, List<Cabinet> cabinets, List<Charger> chargers, int swapsToday, double? lat, double? lng
});




}
/// @nodoc
class _$StationCopyWithImpl<$Res>
    implements $StationCopyWith<$Res> {
  _$StationCopyWithImpl(this._self, this._then);

  final Station _self;
  final $Res Function(Station) _then;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? area = null,Object? mode = null,Object? lastHeartbeatAt = freezed,Object? cabinets = null,Object? chargers = null,Object? swapsToday = null,Object? lat = freezed,Object? lng = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as StationMode,lastHeartbeatAt: freezed == lastHeartbeatAt ? _self.lastHeartbeatAt : lastHeartbeatAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cabinets: null == cabinets ? _self.cabinets : cabinets // ignore: cast_nullable_to_non_nullable
as List<Cabinet>,chargers: null == chargers ? _self.chargers : chargers // ignore: cast_nullable_to_non_nullable
as List<Charger>,swapsToday: null == swapsToday ? _self.swapsToday : swapsToday // ignore: cast_nullable_to_non_nullable
as int,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [Station].
extension StationPatterns on Station {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Station value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Station() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Station value)  $default,){
final _that = this;
switch (_that) {
case _Station():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Station value)?  $default,){
final _that = this;
switch (_that) {
case _Station() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String area,  StationMode mode,  DateTime? lastHeartbeatAt,  List<Cabinet> cabinets,  List<Charger> chargers,  int swapsToday,  double? lat,  double? lng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Station() when $default != null:
return $default(_that.id,_that.name,_that.area,_that.mode,_that.lastHeartbeatAt,_that.cabinets,_that.chargers,_that.swapsToday,_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String area,  StationMode mode,  DateTime? lastHeartbeatAt,  List<Cabinet> cabinets,  List<Charger> chargers,  int swapsToday,  double? lat,  double? lng)  $default,) {final _that = this;
switch (_that) {
case _Station():
return $default(_that.id,_that.name,_that.area,_that.mode,_that.lastHeartbeatAt,_that.cabinets,_that.chargers,_that.swapsToday,_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String area,  StationMode mode,  DateTime? lastHeartbeatAt,  List<Cabinet> cabinets,  List<Charger> chargers,  int swapsToday,  double? lat,  double? lng)?  $default,) {final _that = this;
switch (_that) {
case _Station() when $default != null:
return $default(_that.id,_that.name,_that.area,_that.mode,_that.lastHeartbeatAt,_that.cabinets,_that.chargers,_that.swapsToday,_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Station extends Station {
  const _Station({required this.id, required this.name, required this.area, this.mode = StationMode.online, this.lastHeartbeatAt, final  List<Cabinet> cabinets = const [], final  List<Charger> chargers = const [], this.swapsToday = 0, this.lat, this.lng}): _cabinets = cabinets,_chargers = chargers,super._();
  factory _Station.fromJson(Map<String, dynamic> json) => _$StationFromJson(json);

@override final  String id;
@override final  String name;
@override final  String area;
@override@JsonKey() final  StationMode mode;
@override final  DateTime? lastHeartbeatAt;
 final  List<Cabinet> _cabinets;
@override@JsonKey() List<Cabinet> get cabinets {
  if (_cabinets is EqualUnmodifiableListView) return _cabinets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cabinets);
}

 final  List<Charger> _chargers;
@override@JsonKey() List<Charger> get chargers {
  if (_chargers is EqualUnmodifiableListView) return _chargers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chargers);
}

@override@JsonKey() final  int swapsToday;
@override final  double? lat;
@override final  double? lng;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StationCopyWith<_Station> get copyWith => __$StationCopyWithImpl<_Station>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Station&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.area, area) || other.area == area)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.lastHeartbeatAt, lastHeartbeatAt) || other.lastHeartbeatAt == lastHeartbeatAt)&&const DeepCollectionEquality().equals(other._cabinets, _cabinets)&&const DeepCollectionEquality().equals(other._chargers, _chargers)&&(identical(other.swapsToday, swapsToday) || other.swapsToday == swapsToday)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,area,mode,lastHeartbeatAt,const DeepCollectionEquality().hash(_cabinets),const DeepCollectionEquality().hash(_chargers),swapsToday,lat,lng);

@override
String toString() {
  return 'Station(id: $id, name: $name, area: $area, mode: $mode, lastHeartbeatAt: $lastHeartbeatAt, cabinets: $cabinets, chargers: $chargers, swapsToday: $swapsToday, lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$StationCopyWith<$Res> implements $StationCopyWith<$Res> {
  factory _$StationCopyWith(_Station value, $Res Function(_Station) _then) = __$StationCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String area, StationMode mode, DateTime? lastHeartbeatAt, List<Cabinet> cabinets, List<Charger> chargers, int swapsToday, double? lat, double? lng
});




}
/// @nodoc
class __$StationCopyWithImpl<$Res>
    implements _$StationCopyWith<$Res> {
  __$StationCopyWithImpl(this._self, this._then);

  final _Station _self;
  final $Res Function(_Station) _then;

/// Create a copy of Station
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? area = null,Object? mode = null,Object? lastHeartbeatAt = freezed,Object? cabinets = null,Object? chargers = null,Object? swapsToday = null,Object? lat = freezed,Object? lng = freezed,}) {
  return _then(_Station(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as StationMode,lastHeartbeatAt: freezed == lastHeartbeatAt ? _self.lastHeartbeatAt : lastHeartbeatAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cabinets: null == cabinets ? _self._cabinets : cabinets // ignore: cast_nullable_to_non_nullable
as List<Cabinet>,chargers: null == chargers ? _self._chargers : chargers // ignore: cast_nullable_to_non_nullable
as List<Charger>,swapsToday: null == swapsToday ? _self.swapsToday : swapsToday // ignore: cast_nullable_to_non_nullable
as int,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
