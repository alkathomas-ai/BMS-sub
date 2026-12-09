// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inventory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StationStock {

 String get stationId; String get stationName; int get ready; int get charging; int get empty; int get fault; bool get online;
/// Create a copy of StationStock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StationStockCopyWith<StationStock> get copyWith => _$StationStockCopyWithImpl<StationStock>(this as StationStock, _$identity);

  /// Serializes this StationStock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StationStock&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.empty, empty) || other.empty == empty)&&(identical(other.fault, fault) || other.fault == fault)&&(identical(other.online, online) || other.online == online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,stationName,ready,charging,empty,fault,online);

@override
String toString() {
  return 'StationStock(stationId: $stationId, stationName: $stationName, ready: $ready, charging: $charging, empty: $empty, fault: $fault, online: $online)';
}


}

/// @nodoc
abstract mixin class $StationStockCopyWith<$Res>  {
  factory $StationStockCopyWith(StationStock value, $Res Function(StationStock) _then) = _$StationStockCopyWithImpl;
@useResult
$Res call({
 String stationId, String stationName, int ready, int charging, int empty, int fault, bool online
});




}
/// @nodoc
class _$StationStockCopyWithImpl<$Res>
    implements $StationStockCopyWith<$Res> {
  _$StationStockCopyWithImpl(this._self, this._then);

  final StationStock _self;
  final $Res Function(StationStock) _then;

/// Create a copy of StationStock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stationId = null,Object? stationName = null,Object? ready = null,Object? charging = null,Object? empty = null,Object? fault = null,Object? online = null,}) {
  return _then(_self.copyWith(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as int,charging: null == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as int,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as int,fault: null == fault ? _self.fault : fault // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StationStock].
extension StationStockPatterns on StationStock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StationStock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StationStock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StationStock value)  $default,){
final _that = this;
switch (_that) {
case _StationStock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StationStock value)?  $default,){
final _that = this;
switch (_that) {
case _StationStock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stationId,  String stationName,  int ready,  int charging,  int empty,  int fault,  bool online)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StationStock() when $default != null:
return $default(_that.stationId,_that.stationName,_that.ready,_that.charging,_that.empty,_that.fault,_that.online);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stationId,  String stationName,  int ready,  int charging,  int empty,  int fault,  bool online)  $default,) {final _that = this;
switch (_that) {
case _StationStock():
return $default(_that.stationId,_that.stationName,_that.ready,_that.charging,_that.empty,_that.fault,_that.online);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stationId,  String stationName,  int ready,  int charging,  int empty,  int fault,  bool online)?  $default,) {final _that = this;
switch (_that) {
case _StationStock() when $default != null:
return $default(_that.stationId,_that.stationName,_that.ready,_that.charging,_that.empty,_that.fault,_that.online);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StationStock extends StationStock {
  const _StationStock({required this.stationId, required this.stationName, required this.ready, required this.charging, required this.empty, required this.fault, this.online = true}): super._();
  factory _StationStock.fromJson(Map<String, dynamic> json) => _$StationStockFromJson(json);

@override final  String stationId;
@override final  String stationName;
@override final  int ready;
@override final  int charging;
@override final  int empty;
@override final  int fault;
@override@JsonKey() final  bool online;

/// Create a copy of StationStock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StationStockCopyWith<_StationStock> get copyWith => __$StationStockCopyWithImpl<_StationStock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StationStockToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StationStock&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.empty, empty) || other.empty == empty)&&(identical(other.fault, fault) || other.fault == fault)&&(identical(other.online, online) || other.online == online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,stationName,ready,charging,empty,fault,online);

@override
String toString() {
  return 'StationStock(stationId: $stationId, stationName: $stationName, ready: $ready, charging: $charging, empty: $empty, fault: $fault, online: $online)';
}


}

/// @nodoc
abstract mixin class _$StationStockCopyWith<$Res> implements $StationStockCopyWith<$Res> {
  factory _$StationStockCopyWith(_StationStock value, $Res Function(_StationStock) _then) = __$StationStockCopyWithImpl;
@override @useResult
$Res call({
 String stationId, String stationName, int ready, int charging, int empty, int fault, bool online
});




}
/// @nodoc
class __$StationStockCopyWithImpl<$Res>
    implements _$StationStockCopyWith<$Res> {
  __$StationStockCopyWithImpl(this._self, this._then);

  final _StationStock _self;
  final $Res Function(_StationStock) _then;

/// Create a copy of StationStock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stationId = null,Object? stationName = null,Object? ready = null,Object? charging = null,Object? empty = null,Object? fault = null,Object? online = null,}) {
  return _then(_StationStock(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as int,charging: null == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as int,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as int,fault: null == fault ? _self.fault : fault // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TransferPack {

 String get packId; bool get received;
/// Create a copy of TransferPack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferPackCopyWith<TransferPack> get copyWith => _$TransferPackCopyWithImpl<TransferPack>(this as TransferPack, _$identity);

  /// Serializes this TransferPack to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferPack&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.received, received) || other.received == received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packId,received);

@override
String toString() {
  return 'TransferPack(packId: $packId, received: $received)';
}


}

/// @nodoc
abstract mixin class $TransferPackCopyWith<$Res>  {
  factory $TransferPackCopyWith(TransferPack value, $Res Function(TransferPack) _then) = _$TransferPackCopyWithImpl;
@useResult
$Res call({
 String packId, bool received
});




}
/// @nodoc
class _$TransferPackCopyWithImpl<$Res>
    implements $TransferPackCopyWith<$Res> {
  _$TransferPackCopyWithImpl(this._self, this._then);

  final TransferPack _self;
  final $Res Function(TransferPack) _then;

/// Create a copy of TransferPack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packId = null,Object? received = null,}) {
  return _then(_self.copyWith(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferPack].
extension TransferPackPatterns on TransferPack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferPack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferPack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferPack value)  $default,){
final _that = this;
switch (_that) {
case _TransferPack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferPack value)?  $default,){
final _that = this;
switch (_that) {
case _TransferPack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String packId,  bool received)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferPack() when $default != null:
return $default(_that.packId,_that.received);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String packId,  bool received)  $default,) {final _that = this;
switch (_that) {
case _TransferPack():
return $default(_that.packId,_that.received);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String packId,  bool received)?  $default,) {final _that = this;
switch (_that) {
case _TransferPack() when $default != null:
return $default(_that.packId,_that.received);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransferPack implements TransferPack {
  const _TransferPack({required this.packId, this.received = false});
  factory _TransferPack.fromJson(Map<String, dynamic> json) => _$TransferPackFromJson(json);

@override final  String packId;
@override@JsonKey() final  bool received;

/// Create a copy of TransferPack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferPackCopyWith<_TransferPack> get copyWith => __$TransferPackCopyWithImpl<_TransferPack>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransferPackToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferPack&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.received, received) || other.received == received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,packId,received);

@override
String toString() {
  return 'TransferPack(packId: $packId, received: $received)';
}


}

/// @nodoc
abstract mixin class _$TransferPackCopyWith<$Res> implements $TransferPackCopyWith<$Res> {
  factory _$TransferPackCopyWith(_TransferPack value, $Res Function(_TransferPack) _then) = __$TransferPackCopyWithImpl;
@override @useResult
$Res call({
 String packId, bool received
});




}
/// @nodoc
class __$TransferPackCopyWithImpl<$Res>
    implements _$TransferPackCopyWith<$Res> {
  __$TransferPackCopyWithImpl(this._self, this._then);

  final _TransferPack _self;
  final $Res Function(_TransferPack) _then;

/// Create a copy of TransferPack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packId = null,Object? received = null,}) {
  return _then(_TransferPack(
packId: null == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String,received: null == received ? _self.received : received // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PackRequest {

 String get id; String get stationId; String get stationName; int get quantity; String get requestedById; DateTime get requestedAt; TransferStage get stage; String get note; String? get transferId; DateTime? get approvedAt; String? get vehicle; DateTime? get eta; DateTime? get receivedAt; List<TransferPack> get packs;
/// Create a copy of PackRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackRequestCopyWith<PackRequest> get copyWith => _$PackRequestCopyWithImpl<PackRequest>(this as PackRequest, _$identity);

  /// Serializes this PackRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.requestedById, requestedById) || other.requestedById == requestedById)&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.note, note) || other.note == note)&&(identical(other.transferId, transferId) || other.transferId == transferId)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&const DeepCollectionEquality().equals(other.packs, packs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,stationName,quantity,requestedById,requestedAt,stage,note,transferId,approvedAt,vehicle,eta,receivedAt,const DeepCollectionEquality().hash(packs));

@override
String toString() {
  return 'PackRequest(id: $id, stationId: $stationId, stationName: $stationName, quantity: $quantity, requestedById: $requestedById, requestedAt: $requestedAt, stage: $stage, note: $note, transferId: $transferId, approvedAt: $approvedAt, vehicle: $vehicle, eta: $eta, receivedAt: $receivedAt, packs: $packs)';
}


}

/// @nodoc
abstract mixin class $PackRequestCopyWith<$Res>  {
  factory $PackRequestCopyWith(PackRequest value, $Res Function(PackRequest) _then) = _$PackRequestCopyWithImpl;
@useResult
$Res call({
 String id, String stationId, String stationName, int quantity, String requestedById, DateTime requestedAt, TransferStage stage, String note, String? transferId, DateTime? approvedAt, String? vehicle, DateTime? eta, DateTime? receivedAt, List<TransferPack> packs
});




}
/// @nodoc
class _$PackRequestCopyWithImpl<$Res>
    implements $PackRequestCopyWith<$Res> {
  _$PackRequestCopyWithImpl(this._self, this._then);

  final PackRequest _self;
  final $Res Function(PackRequest) _then;

/// Create a copy of PackRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stationId = null,Object? stationName = null,Object? quantity = null,Object? requestedById = null,Object? requestedAt = null,Object? stage = null,Object? note = null,Object? transferId = freezed,Object? approvedAt = freezed,Object? vehicle = freezed,Object? eta = freezed,Object? receivedAt = freezed,Object? packs = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,requestedById: null == requestedById ? _self.requestedById : requestedById // ignore: cast_nullable_to_non_nullable
as String,requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as TransferStage,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,transferId: freezed == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vehicle: freezed == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,packs: null == packs ? _self.packs : packs // ignore: cast_nullable_to_non_nullable
as List<TransferPack>,
  ));
}

}


/// Adds pattern-matching-related methods to [PackRequest].
extension PackRequestPatterns on PackRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackRequest value)  $default,){
final _that = this;
switch (_that) {
case _PackRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PackRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String stationId,  String stationName,  int quantity,  String requestedById,  DateTime requestedAt,  TransferStage stage,  String note,  String? transferId,  DateTime? approvedAt,  String? vehicle,  DateTime? eta,  DateTime? receivedAt,  List<TransferPack> packs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackRequest() when $default != null:
return $default(_that.id,_that.stationId,_that.stationName,_that.quantity,_that.requestedById,_that.requestedAt,_that.stage,_that.note,_that.transferId,_that.approvedAt,_that.vehicle,_that.eta,_that.receivedAt,_that.packs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String stationId,  String stationName,  int quantity,  String requestedById,  DateTime requestedAt,  TransferStage stage,  String note,  String? transferId,  DateTime? approvedAt,  String? vehicle,  DateTime? eta,  DateTime? receivedAt,  List<TransferPack> packs)  $default,) {final _that = this;
switch (_that) {
case _PackRequest():
return $default(_that.id,_that.stationId,_that.stationName,_that.quantity,_that.requestedById,_that.requestedAt,_that.stage,_that.note,_that.transferId,_that.approvedAt,_that.vehicle,_that.eta,_that.receivedAt,_that.packs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String stationId,  String stationName,  int quantity,  String requestedById,  DateTime requestedAt,  TransferStage stage,  String note,  String? transferId,  DateTime? approvedAt,  String? vehicle,  DateTime? eta,  DateTime? receivedAt,  List<TransferPack> packs)?  $default,) {final _that = this;
switch (_that) {
case _PackRequest() when $default != null:
return $default(_that.id,_that.stationId,_that.stationName,_that.quantity,_that.requestedById,_that.requestedAt,_that.stage,_that.note,_that.transferId,_that.approvedAt,_that.vehicle,_that.eta,_that.receivedAt,_that.packs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackRequest extends PackRequest {
  const _PackRequest({required this.id, required this.stationId, required this.stationName, required this.quantity, required this.requestedById, required this.requestedAt, required this.stage, this.note = '', this.transferId, this.approvedAt, this.vehicle, this.eta, this.receivedAt, final  List<TransferPack> packs = const []}): _packs = packs,super._();
  factory _PackRequest.fromJson(Map<String, dynamic> json) => _$PackRequestFromJson(json);

@override final  String id;
@override final  String stationId;
@override final  String stationName;
@override final  int quantity;
@override final  String requestedById;
@override final  DateTime requestedAt;
@override final  TransferStage stage;
@override@JsonKey() final  String note;
@override final  String? transferId;
@override final  DateTime? approvedAt;
@override final  String? vehicle;
@override final  DateTime? eta;
@override final  DateTime? receivedAt;
 final  List<TransferPack> _packs;
@override@JsonKey() List<TransferPack> get packs {
  if (_packs is EqualUnmodifiableListView) return _packs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_packs);
}


/// Create a copy of PackRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackRequestCopyWith<_PackRequest> get copyWith => __$PackRequestCopyWithImpl<_PackRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.requestedById, requestedById) || other.requestedById == requestedById)&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.note, note) || other.note == note)&&(identical(other.transferId, transferId) || other.transferId == transferId)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&const DeepCollectionEquality().equals(other._packs, _packs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,stationId,stationName,quantity,requestedById,requestedAt,stage,note,transferId,approvedAt,vehicle,eta,receivedAt,const DeepCollectionEquality().hash(_packs));

@override
String toString() {
  return 'PackRequest(id: $id, stationId: $stationId, stationName: $stationName, quantity: $quantity, requestedById: $requestedById, requestedAt: $requestedAt, stage: $stage, note: $note, transferId: $transferId, approvedAt: $approvedAt, vehicle: $vehicle, eta: $eta, receivedAt: $receivedAt, packs: $packs)';
}


}

/// @nodoc
abstract mixin class _$PackRequestCopyWith<$Res> implements $PackRequestCopyWith<$Res> {
  factory _$PackRequestCopyWith(_PackRequest value, $Res Function(_PackRequest) _then) = __$PackRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String stationId, String stationName, int quantity, String requestedById, DateTime requestedAt, TransferStage stage, String note, String? transferId, DateTime? approvedAt, String? vehicle, DateTime? eta, DateTime? receivedAt, List<TransferPack> packs
});




}
/// @nodoc
class __$PackRequestCopyWithImpl<$Res>
    implements _$PackRequestCopyWith<$Res> {
  __$PackRequestCopyWithImpl(this._self, this._then);

  final _PackRequest _self;
  final $Res Function(_PackRequest) _then;

/// Create a copy of PackRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stationId = null,Object? stationName = null,Object? quantity = null,Object? requestedById = null,Object? requestedAt = null,Object? stage = null,Object? note = null,Object? transferId = freezed,Object? approvedAt = freezed,Object? vehicle = freezed,Object? eta = freezed,Object? receivedAt = freezed,Object? packs = null,}) {
  return _then(_PackRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,requestedById: null == requestedById ? _self.requestedById : requestedById // ignore: cast_nullable_to_non_nullable
as String,requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as TransferStage,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,transferId: freezed == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String?,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,vehicle: freezed == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as String?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,packs: null == packs ? _self._packs : packs // ignore: cast_nullable_to_non_nullable
as List<TransferPack>,
  ));
}


}

// dart format on
