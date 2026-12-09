// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssetRef {

 String get stationId; String get stationName; AssetKind get kind; String? get cabinetId; int? get bayNumber; String? get chargerId; String? get packId;
/// Create a copy of AssetRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssetRefCopyWith<AssetRef> get copyWith => _$AssetRefCopyWithImpl<AssetRef>(this as AssetRef, _$identity);

  /// Serializes this AssetRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssetRef&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.chargerId, chargerId) || other.chargerId == chargerId)&&(identical(other.packId, packId) || other.packId == packId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,stationName,kind,cabinetId,bayNumber,chargerId,packId);

@override
String toString() {
  return 'AssetRef(stationId: $stationId, stationName: $stationName, kind: $kind, cabinetId: $cabinetId, bayNumber: $bayNumber, chargerId: $chargerId, packId: $packId)';
}


}

/// @nodoc
abstract mixin class $AssetRefCopyWith<$Res>  {
  factory $AssetRefCopyWith(AssetRef value, $Res Function(AssetRef) _then) = _$AssetRefCopyWithImpl;
@useResult
$Res call({
 String stationId, String stationName, AssetKind kind, String? cabinetId, int? bayNumber, String? chargerId, String? packId
});




}
/// @nodoc
class _$AssetRefCopyWithImpl<$Res>
    implements $AssetRefCopyWith<$Res> {
  _$AssetRefCopyWithImpl(this._self, this._then);

  final AssetRef _self;
  final $Res Function(AssetRef) _then;

/// Create a copy of AssetRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stationId = null,Object? stationName = null,Object? kind = null,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? chargerId = freezed,Object? packId = freezed,}) {
  return _then(_self.copyWith(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AssetKind,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,chargerId: freezed == chargerId ? _self.chargerId : chargerId // ignore: cast_nullable_to_non_nullable
as String?,packId: freezed == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AssetRef].
extension AssetRefPatterns on AssetRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssetRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssetRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssetRef value)  $default,){
final _that = this;
switch (_that) {
case _AssetRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssetRef value)?  $default,){
final _that = this;
switch (_that) {
case _AssetRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stationId,  String stationName,  AssetKind kind,  String? cabinetId,  int? bayNumber,  String? chargerId,  String? packId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssetRef() when $default != null:
return $default(_that.stationId,_that.stationName,_that.kind,_that.cabinetId,_that.bayNumber,_that.chargerId,_that.packId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stationId,  String stationName,  AssetKind kind,  String? cabinetId,  int? bayNumber,  String? chargerId,  String? packId)  $default,) {final _that = this;
switch (_that) {
case _AssetRef():
return $default(_that.stationId,_that.stationName,_that.kind,_that.cabinetId,_that.bayNumber,_that.chargerId,_that.packId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stationId,  String stationName,  AssetKind kind,  String? cabinetId,  int? bayNumber,  String? chargerId,  String? packId)?  $default,) {final _that = this;
switch (_that) {
case _AssetRef() when $default != null:
return $default(_that.stationId,_that.stationName,_that.kind,_that.cabinetId,_that.bayNumber,_that.chargerId,_that.packId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssetRef extends AssetRef {
  const _AssetRef({required this.stationId, required this.stationName, required this.kind, this.cabinetId, this.bayNumber, this.chargerId, this.packId}): super._();
  factory _AssetRef.fromJson(Map<String, dynamic> json) => _$AssetRefFromJson(json);

@override final  String stationId;
@override final  String stationName;
@override final  AssetKind kind;
@override final  String? cabinetId;
@override final  int? bayNumber;
@override final  String? chargerId;
@override final  String? packId;

/// Create a copy of AssetRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssetRefCopyWith<_AssetRef> get copyWith => __$AssetRefCopyWithImpl<_AssetRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssetRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssetRef&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.stationName, stationName) || other.stationName == stationName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.chargerId, chargerId) || other.chargerId == chargerId)&&(identical(other.packId, packId) || other.packId == packId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stationId,stationName,kind,cabinetId,bayNumber,chargerId,packId);

@override
String toString() {
  return 'AssetRef(stationId: $stationId, stationName: $stationName, kind: $kind, cabinetId: $cabinetId, bayNumber: $bayNumber, chargerId: $chargerId, packId: $packId)';
}


}

/// @nodoc
abstract mixin class _$AssetRefCopyWith<$Res> implements $AssetRefCopyWith<$Res> {
  factory _$AssetRefCopyWith(_AssetRef value, $Res Function(_AssetRef) _then) = __$AssetRefCopyWithImpl;
@override @useResult
$Res call({
 String stationId, String stationName, AssetKind kind, String? cabinetId, int? bayNumber, String? chargerId, String? packId
});




}
/// @nodoc
class __$AssetRefCopyWithImpl<$Res>
    implements _$AssetRefCopyWith<$Res> {
  __$AssetRefCopyWithImpl(this._self, this._then);

  final _AssetRef _self;
  final $Res Function(_AssetRef) _then;

/// Create a copy of AssetRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stationId = null,Object? stationName = null,Object? kind = null,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? chargerId = freezed,Object? packId = freezed,}) {
  return _then(_AssetRef(
stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,stationName: null == stationName ? _self.stationName : stationName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AssetKind,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,chargerId: freezed == chargerId ? _self.chargerId : chargerId // ignore: cast_nullable_to_non_nullable
as String?,packId: freezed == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Issue {

 String get id; AssetRef get asset; String get faultType; Priority get priority; String get reportedById; String get reportedByName; DateTime get createdAt; IssueStatus get status; String get note; List<String> get photos; String? get alertId; String? get workOrderId; String? get threadId; String? get returnReason;/// Readings captured at report time (e.g. max cell temp, fault code, SoC).
 double? get maxCellTempC; String? get faultCode; int? get soc;
/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IssueCopyWith<Issue> get copyWith => _$IssueCopyWithImpl<Issue>(this as Issue, _$identity);

  /// Serializes this Issue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Issue&&(identical(other.id, id) || other.id == id)&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.faultType, faultType) || other.faultType == faultType)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.reportedById, reportedById) || other.reportedById == reportedById)&&(identical(other.reportedByName, reportedByName) || other.reportedByName == reportedByName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.photos, photos)&&(identical(other.alertId, alertId) || other.alertId == alertId)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.returnReason, returnReason) || other.returnReason == returnReason)&&(identical(other.maxCellTempC, maxCellTempC) || other.maxCellTempC == maxCellTempC)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode)&&(identical(other.soc, soc) || other.soc == soc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,asset,faultType,priority,reportedById,reportedByName,createdAt,status,note,const DeepCollectionEquality().hash(photos),alertId,workOrderId,threadId,returnReason,maxCellTempC,faultCode,soc);

@override
String toString() {
  return 'Issue(id: $id, asset: $asset, faultType: $faultType, priority: $priority, reportedById: $reportedById, reportedByName: $reportedByName, createdAt: $createdAt, status: $status, note: $note, photos: $photos, alertId: $alertId, workOrderId: $workOrderId, threadId: $threadId, returnReason: $returnReason, maxCellTempC: $maxCellTempC, faultCode: $faultCode, soc: $soc)';
}


}

/// @nodoc
abstract mixin class $IssueCopyWith<$Res>  {
  factory $IssueCopyWith(Issue value, $Res Function(Issue) _then) = _$IssueCopyWithImpl;
@useResult
$Res call({
 String id, AssetRef asset, String faultType, Priority priority, String reportedById, String reportedByName, DateTime createdAt, IssueStatus status, String note, List<String> photos, String? alertId, String? workOrderId, String? threadId, String? returnReason, double? maxCellTempC, String? faultCode, int? soc
});


$AssetRefCopyWith<$Res> get asset;

}
/// @nodoc
class _$IssueCopyWithImpl<$Res>
    implements $IssueCopyWith<$Res> {
  _$IssueCopyWithImpl(this._self, this._then);

  final Issue _self;
  final $Res Function(Issue) _then;

/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? asset = null,Object? faultType = null,Object? priority = null,Object? reportedById = null,Object? reportedByName = null,Object? createdAt = null,Object? status = null,Object? note = null,Object? photos = null,Object? alertId = freezed,Object? workOrderId = freezed,Object? threadId = freezed,Object? returnReason = freezed,Object? maxCellTempC = freezed,Object? faultCode = freezed,Object? soc = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as AssetRef,faultType: null == faultType ? _self.faultType : faultType // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,reportedById: null == reportedById ? _self.reportedById : reportedById // ignore: cast_nullable_to_non_nullable
as String,reportedByName: null == reportedByName ? _self.reportedByName : reportedByName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IssueStatus,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,alertId: freezed == alertId ? _self.alertId : alertId // ignore: cast_nullable_to_non_nullable
as String?,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,returnReason: freezed == returnReason ? _self.returnReason : returnReason // ignore: cast_nullable_to_non_nullable
as String?,maxCellTempC: freezed == maxCellTempC ? _self.maxCellTempC : maxCellTempC // ignore: cast_nullable_to_non_nullable
as double?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,soc: freezed == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetRefCopyWith<$Res> get asset {
  
  return $AssetRefCopyWith<$Res>(_self.asset, (value) {
    return _then(_self.copyWith(asset: value));
  });
}
}


/// Adds pattern-matching-related methods to [Issue].
extension IssuePatterns on Issue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Issue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Issue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Issue value)  $default,){
final _that = this;
switch (_that) {
case _Issue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Issue value)?  $default,){
final _that = this;
switch (_that) {
case _Issue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AssetRef asset,  String faultType,  Priority priority,  String reportedById,  String reportedByName,  DateTime createdAt,  IssueStatus status,  String note,  List<String> photos,  String? alertId,  String? workOrderId,  String? threadId,  String? returnReason,  double? maxCellTempC,  String? faultCode,  int? soc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Issue() when $default != null:
return $default(_that.id,_that.asset,_that.faultType,_that.priority,_that.reportedById,_that.reportedByName,_that.createdAt,_that.status,_that.note,_that.photos,_that.alertId,_that.workOrderId,_that.threadId,_that.returnReason,_that.maxCellTempC,_that.faultCode,_that.soc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AssetRef asset,  String faultType,  Priority priority,  String reportedById,  String reportedByName,  DateTime createdAt,  IssueStatus status,  String note,  List<String> photos,  String? alertId,  String? workOrderId,  String? threadId,  String? returnReason,  double? maxCellTempC,  String? faultCode,  int? soc)  $default,) {final _that = this;
switch (_that) {
case _Issue():
return $default(_that.id,_that.asset,_that.faultType,_that.priority,_that.reportedById,_that.reportedByName,_that.createdAt,_that.status,_that.note,_that.photos,_that.alertId,_that.workOrderId,_that.threadId,_that.returnReason,_that.maxCellTempC,_that.faultCode,_that.soc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AssetRef asset,  String faultType,  Priority priority,  String reportedById,  String reportedByName,  DateTime createdAt,  IssueStatus status,  String note,  List<String> photos,  String? alertId,  String? workOrderId,  String? threadId,  String? returnReason,  double? maxCellTempC,  String? faultCode,  int? soc)?  $default,) {final _that = this;
switch (_that) {
case _Issue() when $default != null:
return $default(_that.id,_that.asset,_that.faultType,_that.priority,_that.reportedById,_that.reportedByName,_that.createdAt,_that.status,_that.note,_that.photos,_that.alertId,_that.workOrderId,_that.threadId,_that.returnReason,_that.maxCellTempC,_that.faultCode,_that.soc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Issue implements Issue {
  const _Issue({required this.id, required this.asset, required this.faultType, required this.priority, required this.reportedById, required this.reportedByName, required this.createdAt, required this.status, this.note = '', final  List<String> photos = const [], this.alertId, this.workOrderId, this.threadId, this.returnReason, this.maxCellTempC, this.faultCode, this.soc}): _photos = photos;
  factory _Issue.fromJson(Map<String, dynamic> json) => _$IssueFromJson(json);

@override final  String id;
@override final  AssetRef asset;
@override final  String faultType;
@override final  Priority priority;
@override final  String reportedById;
@override final  String reportedByName;
@override final  DateTime createdAt;
@override final  IssueStatus status;
@override@JsonKey() final  String note;
 final  List<String> _photos;
@override@JsonKey() List<String> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? alertId;
@override final  String? workOrderId;
@override final  String? threadId;
@override final  String? returnReason;
/// Readings captured at report time (e.g. max cell temp, fault code, SoC).
@override final  double? maxCellTempC;
@override final  String? faultCode;
@override final  int? soc;

/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssueCopyWith<_Issue> get copyWith => __$IssueCopyWithImpl<_Issue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IssueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Issue&&(identical(other.id, id) || other.id == id)&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.faultType, faultType) || other.faultType == faultType)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.reportedById, reportedById) || other.reportedById == reportedById)&&(identical(other.reportedByName, reportedByName) || other.reportedByName == reportedByName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._photos, _photos)&&(identical(other.alertId, alertId) || other.alertId == alertId)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.returnReason, returnReason) || other.returnReason == returnReason)&&(identical(other.maxCellTempC, maxCellTempC) || other.maxCellTempC == maxCellTempC)&&(identical(other.faultCode, faultCode) || other.faultCode == faultCode)&&(identical(other.soc, soc) || other.soc == soc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,asset,faultType,priority,reportedById,reportedByName,createdAt,status,note,const DeepCollectionEquality().hash(_photos),alertId,workOrderId,threadId,returnReason,maxCellTempC,faultCode,soc);

@override
String toString() {
  return 'Issue(id: $id, asset: $asset, faultType: $faultType, priority: $priority, reportedById: $reportedById, reportedByName: $reportedByName, createdAt: $createdAt, status: $status, note: $note, photos: $photos, alertId: $alertId, workOrderId: $workOrderId, threadId: $threadId, returnReason: $returnReason, maxCellTempC: $maxCellTempC, faultCode: $faultCode, soc: $soc)';
}


}

/// @nodoc
abstract mixin class _$IssueCopyWith<$Res> implements $IssueCopyWith<$Res> {
  factory _$IssueCopyWith(_Issue value, $Res Function(_Issue) _then) = __$IssueCopyWithImpl;
@override @useResult
$Res call({
 String id, AssetRef asset, String faultType, Priority priority, String reportedById, String reportedByName, DateTime createdAt, IssueStatus status, String note, List<String> photos, String? alertId, String? workOrderId, String? threadId, String? returnReason, double? maxCellTempC, String? faultCode, int? soc
});


@override $AssetRefCopyWith<$Res> get asset;

}
/// @nodoc
class __$IssueCopyWithImpl<$Res>
    implements _$IssueCopyWith<$Res> {
  __$IssueCopyWithImpl(this._self, this._then);

  final _Issue _self;
  final $Res Function(_Issue) _then;

/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? asset = null,Object? faultType = null,Object? priority = null,Object? reportedById = null,Object? reportedByName = null,Object? createdAt = null,Object? status = null,Object? note = null,Object? photos = null,Object? alertId = freezed,Object? workOrderId = freezed,Object? threadId = freezed,Object? returnReason = freezed,Object? maxCellTempC = freezed,Object? faultCode = freezed,Object? soc = freezed,}) {
  return _then(_Issue(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as AssetRef,faultType: null == faultType ? _self.faultType : faultType // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,reportedById: null == reportedById ? _self.reportedById : reportedById // ignore: cast_nullable_to_non_nullable
as String,reportedByName: null == reportedByName ? _self.reportedByName : reportedByName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IssueStatus,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,alertId: freezed == alertId ? _self.alertId : alertId // ignore: cast_nullable_to_non_nullable
as String?,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,returnReason: freezed == returnReason ? _self.returnReason : returnReason // ignore: cast_nullable_to_non_nullable
as String?,maxCellTempC: freezed == maxCellTempC ? _self.maxCellTempC : maxCellTempC // ignore: cast_nullable_to_non_nullable
as double?,faultCode: freezed == faultCode ? _self.faultCode : faultCode // ignore: cast_nullable_to_non_nullable
as String?,soc: freezed == soc ? _self.soc : soc // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of Issue
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetRefCopyWith<$Res> get asset {
  
  return $AssetRefCopyWith<$Res>(_self.asset, (value) {
    return _then(_self.copyWith(asset: value));
  });
}
}


/// @nodoc
mixin _$WorkOrderEvent {

 DateTime get at; String get title; String? get detail; String? get actorName; WorkOrderStatus? get status;
/// Create a copy of WorkOrderEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkOrderEventCopyWith<WorkOrderEvent> get copyWith => _$WorkOrderEventCopyWithImpl<WorkOrderEvent>(this as WorkOrderEvent, _$identity);

  /// Serializes this WorkOrderEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkOrderEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.title, title) || other.title == title)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,at,title,detail,actorName,status);

@override
String toString() {
  return 'WorkOrderEvent(at: $at, title: $title, detail: $detail, actorName: $actorName, status: $status)';
}


}

/// @nodoc
abstract mixin class $WorkOrderEventCopyWith<$Res>  {
  factory $WorkOrderEventCopyWith(WorkOrderEvent value, $Res Function(WorkOrderEvent) _then) = _$WorkOrderEventCopyWithImpl;
@useResult
$Res call({
 DateTime at, String title, String? detail, String? actorName, WorkOrderStatus? status
});




}
/// @nodoc
class _$WorkOrderEventCopyWithImpl<$Res>
    implements $WorkOrderEventCopyWith<$Res> {
  _$WorkOrderEventCopyWithImpl(this._self, this._then);

  final WorkOrderEvent _self;
  final $Res Function(WorkOrderEvent) _then;

/// Create a copy of WorkOrderEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = null,Object? title = null,Object? detail = freezed,Object? actorName = freezed,Object? status = freezed,}) {
  return _then(_self.copyWith(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,actorName: freezed == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkOrderStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkOrderEvent].
extension WorkOrderEventPatterns on WorkOrderEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkOrderEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkOrderEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkOrderEvent value)  $default,){
final _that = this;
switch (_that) {
case _WorkOrderEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkOrderEvent value)?  $default,){
final _that = this;
switch (_that) {
case _WorkOrderEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime at,  String title,  String? detail,  String? actorName,  WorkOrderStatus? status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkOrderEvent() when $default != null:
return $default(_that.at,_that.title,_that.detail,_that.actorName,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime at,  String title,  String? detail,  String? actorName,  WorkOrderStatus? status)  $default,) {final _that = this;
switch (_that) {
case _WorkOrderEvent():
return $default(_that.at,_that.title,_that.detail,_that.actorName,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime at,  String title,  String? detail,  String? actorName,  WorkOrderStatus? status)?  $default,) {final _that = this;
switch (_that) {
case _WorkOrderEvent() when $default != null:
return $default(_that.at,_that.title,_that.detail,_that.actorName,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkOrderEvent implements WorkOrderEvent {
  const _WorkOrderEvent({required this.at, required this.title, this.detail, this.actorName, this.status});
  factory _WorkOrderEvent.fromJson(Map<String, dynamic> json) => _$WorkOrderEventFromJson(json);

@override final  DateTime at;
@override final  String title;
@override final  String? detail;
@override final  String? actorName;
@override final  WorkOrderStatus? status;

/// Create a copy of WorkOrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkOrderEventCopyWith<_WorkOrderEvent> get copyWith => __$WorkOrderEventCopyWithImpl<_WorkOrderEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkOrderEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkOrderEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.title, title) || other.title == title)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.actorName, actorName) || other.actorName == actorName)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,at,title,detail,actorName,status);

@override
String toString() {
  return 'WorkOrderEvent(at: $at, title: $title, detail: $detail, actorName: $actorName, status: $status)';
}


}

/// @nodoc
abstract mixin class _$WorkOrderEventCopyWith<$Res> implements $WorkOrderEventCopyWith<$Res> {
  factory _$WorkOrderEventCopyWith(_WorkOrderEvent value, $Res Function(_WorkOrderEvent) _then) = __$WorkOrderEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, String title, String? detail, String? actorName, WorkOrderStatus? status
});




}
/// @nodoc
class __$WorkOrderEventCopyWithImpl<$Res>
    implements _$WorkOrderEventCopyWith<$Res> {
  __$WorkOrderEventCopyWithImpl(this._self, this._then);

  final _WorkOrderEvent _self;
  final $Res Function(_WorkOrderEvent) _then;

/// Create a copy of WorkOrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? title = null,Object? detail = freezed,Object? actorName = freezed,Object? status = freezed,}) {
  return _then(_WorkOrderEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,actorName: freezed == actorName ? _self.actorName : actorName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkOrderStatus?,
  ));
}


}


/// @nodoc
mixin _$Resolution {

 String get summary; List<String> get parts; int get photoCount; int get minutes; String? get rootCause; String? get notes; List<String> get safetyChecksPassed;
/// Create a copy of Resolution
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResolutionCopyWith<Resolution> get copyWith => _$ResolutionCopyWithImpl<Resolution>(this as Resolution, _$identity);

  /// Serializes this Resolution to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Resolution&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.parts, parts)&&(identical(other.photoCount, photoCount) || other.photoCount == photoCount)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.rootCause, rootCause) || other.rootCause == rootCause)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.safetyChecksPassed, safetyChecksPassed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(parts),photoCount,minutes,rootCause,notes,const DeepCollectionEquality().hash(safetyChecksPassed));

@override
String toString() {
  return 'Resolution(summary: $summary, parts: $parts, photoCount: $photoCount, minutes: $minutes, rootCause: $rootCause, notes: $notes, safetyChecksPassed: $safetyChecksPassed)';
}


}

/// @nodoc
abstract mixin class $ResolutionCopyWith<$Res>  {
  factory $ResolutionCopyWith(Resolution value, $Res Function(Resolution) _then) = _$ResolutionCopyWithImpl;
@useResult
$Res call({
 String summary, List<String> parts, int photoCount, int minutes, String? rootCause, String? notes, List<String> safetyChecksPassed
});




}
/// @nodoc
class _$ResolutionCopyWithImpl<$Res>
    implements $ResolutionCopyWith<$Res> {
  _$ResolutionCopyWithImpl(this._self, this._then);

  final Resolution _self;
  final $Res Function(Resolution) _then;

/// Create a copy of Resolution
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? parts = null,Object? photoCount = null,Object? minutes = null,Object? rootCause = freezed,Object? notes = freezed,Object? safetyChecksPassed = null,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<String>,photoCount: null == photoCount ? _self.photoCount : photoCount // ignore: cast_nullable_to_non_nullable
as int,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,rootCause: freezed == rootCause ? _self.rootCause : rootCause // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,safetyChecksPassed: null == safetyChecksPassed ? _self.safetyChecksPassed : safetyChecksPassed // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Resolution].
extension ResolutionPatterns on Resolution {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Resolution value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Resolution() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Resolution value)  $default,){
final _that = this;
switch (_that) {
case _Resolution():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Resolution value)?  $default,){
final _that = this;
switch (_that) {
case _Resolution() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String summary,  List<String> parts,  int photoCount,  int minutes,  String? rootCause,  String? notes,  List<String> safetyChecksPassed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Resolution() when $default != null:
return $default(_that.summary,_that.parts,_that.photoCount,_that.minutes,_that.rootCause,_that.notes,_that.safetyChecksPassed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String summary,  List<String> parts,  int photoCount,  int minutes,  String? rootCause,  String? notes,  List<String> safetyChecksPassed)  $default,) {final _that = this;
switch (_that) {
case _Resolution():
return $default(_that.summary,_that.parts,_that.photoCount,_that.minutes,_that.rootCause,_that.notes,_that.safetyChecksPassed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String summary,  List<String> parts,  int photoCount,  int minutes,  String? rootCause,  String? notes,  List<String> safetyChecksPassed)?  $default,) {final _that = this;
switch (_that) {
case _Resolution() when $default != null:
return $default(_that.summary,_that.parts,_that.photoCount,_that.minutes,_that.rootCause,_that.notes,_that.safetyChecksPassed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Resolution implements Resolution {
  const _Resolution({required this.summary, final  List<String> parts = const [], this.photoCount = 0, required this.minutes, this.rootCause, this.notes, final  List<String> safetyChecksPassed = const []}): _parts = parts,_safetyChecksPassed = safetyChecksPassed;
  factory _Resolution.fromJson(Map<String, dynamic> json) => _$ResolutionFromJson(json);

@override final  String summary;
 final  List<String> _parts;
@override@JsonKey() List<String> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}

@override@JsonKey() final  int photoCount;
@override final  int minutes;
@override final  String? rootCause;
@override final  String? notes;
 final  List<String> _safetyChecksPassed;
@override@JsonKey() List<String> get safetyChecksPassed {
  if (_safetyChecksPassed is EqualUnmodifiableListView) return _safetyChecksPassed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_safetyChecksPassed);
}


/// Create a copy of Resolution
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResolutionCopyWith<_Resolution> get copyWith => __$ResolutionCopyWithImpl<_Resolution>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResolutionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Resolution&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._parts, _parts)&&(identical(other.photoCount, photoCount) || other.photoCount == photoCount)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.rootCause, rootCause) || other.rootCause == rootCause)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._safetyChecksPassed, _safetyChecksPassed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(_parts),photoCount,minutes,rootCause,notes,const DeepCollectionEquality().hash(_safetyChecksPassed));

@override
String toString() {
  return 'Resolution(summary: $summary, parts: $parts, photoCount: $photoCount, minutes: $minutes, rootCause: $rootCause, notes: $notes, safetyChecksPassed: $safetyChecksPassed)';
}


}

/// @nodoc
abstract mixin class _$ResolutionCopyWith<$Res> implements $ResolutionCopyWith<$Res> {
  factory _$ResolutionCopyWith(_Resolution value, $Res Function(_Resolution) _then) = __$ResolutionCopyWithImpl;
@override @useResult
$Res call({
 String summary, List<String> parts, int photoCount, int minutes, String? rootCause, String? notes, List<String> safetyChecksPassed
});




}
/// @nodoc
class __$ResolutionCopyWithImpl<$Res>
    implements _$ResolutionCopyWith<$Res> {
  __$ResolutionCopyWithImpl(this._self, this._then);

  final _Resolution _self;
  final $Res Function(_Resolution) _then;

/// Create a copy of Resolution
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? parts = null,Object? photoCount = null,Object? minutes = null,Object? rootCause = freezed,Object? notes = freezed,Object? safetyChecksPassed = null,}) {
  return _then(_Resolution(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<String>,photoCount: null == photoCount ? _self.photoCount : photoCount // ignore: cast_nullable_to_non_nullable
as int,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,rootCause: freezed == rootCause ? _self.rootCause : rootCause // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,safetyChecksPassed: null == safetyChecksPassed ? _self._safetyChecksPassed : safetyChecksPassed // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$WorkOrder {

 String get id; String get title; AssetRef get asset; Priority get priority; WorkOrderStatus get status; DateTime get createdAt; DateTime get dueAt; String get createdById; WorkOrderKind get kind; String? get issueId; String? get threadId; String? get description; String? get assigneeId; String? get assigneeName; int? get etaMinutes; double? get distanceKm; List<WorkOrderEvent> get events; Resolution? get resolution;/// Can't-fix reason key (Needs a part / Needs help / Unsafe to continue / Something else).
 String? get holdReason;/// Engineer's "What did you find?" text when putting the job on hold.
 String? get holdFinding; bool get partRequested; String? get escalationReason; String? get reopenReason; String? get declineReason;/// Engineer asked the Station Manager to open the bay door.
 bool get doorRequested; bool get doorOpened;/// Repair checklist items ticked by the engineer.
 List<String> get checklistDone;/// Station Manager confirmed the fix (A13).
 DateTime? get confirmedAt;
/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkOrderCopyWith<WorkOrder> get copyWith => _$WorkOrderCopyWithImpl<WorkOrder>(this as WorkOrder, _$identity);

  /// Serializes this WorkOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.issueId, issueId) || other.issueId == issueId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.description, description) || other.description == description)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.assigneeName, assigneeName) || other.assigneeName == assigneeName)&&(identical(other.etaMinutes, etaMinutes) || other.etaMinutes == etaMinutes)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&const DeepCollectionEquality().equals(other.events, events)&&(identical(other.resolution, resolution) || other.resolution == resolution)&&(identical(other.holdReason, holdReason) || other.holdReason == holdReason)&&(identical(other.holdFinding, holdFinding) || other.holdFinding == holdFinding)&&(identical(other.partRequested, partRequested) || other.partRequested == partRequested)&&(identical(other.escalationReason, escalationReason) || other.escalationReason == escalationReason)&&(identical(other.reopenReason, reopenReason) || other.reopenReason == reopenReason)&&(identical(other.declineReason, declineReason) || other.declineReason == declineReason)&&(identical(other.doorRequested, doorRequested) || other.doorRequested == doorRequested)&&(identical(other.doorOpened, doorOpened) || other.doorOpened == doorOpened)&&const DeepCollectionEquality().equals(other.checklistDone, checklistDone)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,asset,priority,status,createdAt,dueAt,createdById,kind,issueId,threadId,description,assigneeId,assigneeName,etaMinutes,distanceKm,const DeepCollectionEquality().hash(events),resolution,holdReason,holdFinding,partRequested,escalationReason,reopenReason,declineReason,doorRequested,doorOpened,const DeepCollectionEquality().hash(checklistDone),confirmedAt]);

@override
String toString() {
  return 'WorkOrder(id: $id, title: $title, asset: $asset, priority: $priority, status: $status, createdAt: $createdAt, dueAt: $dueAt, createdById: $createdById, kind: $kind, issueId: $issueId, threadId: $threadId, description: $description, assigneeId: $assigneeId, assigneeName: $assigneeName, etaMinutes: $etaMinutes, distanceKm: $distanceKm, events: $events, resolution: $resolution, holdReason: $holdReason, holdFinding: $holdFinding, partRequested: $partRequested, escalationReason: $escalationReason, reopenReason: $reopenReason, declineReason: $declineReason, doorRequested: $doorRequested, doorOpened: $doorOpened, checklistDone: $checklistDone, confirmedAt: $confirmedAt)';
}


}

/// @nodoc
abstract mixin class $WorkOrderCopyWith<$Res>  {
  factory $WorkOrderCopyWith(WorkOrder value, $Res Function(WorkOrder) _then) = _$WorkOrderCopyWithImpl;
@useResult
$Res call({
 String id, String title, AssetRef asset, Priority priority, WorkOrderStatus status, DateTime createdAt, DateTime dueAt, String createdById, WorkOrderKind kind, String? issueId, String? threadId, String? description, String? assigneeId, String? assigneeName, int? etaMinutes, double? distanceKm, List<WorkOrderEvent> events, Resolution? resolution, String? holdReason, String? holdFinding, bool partRequested, String? escalationReason, String? reopenReason, String? declineReason, bool doorRequested, bool doorOpened, List<String> checklistDone, DateTime? confirmedAt
});


$AssetRefCopyWith<$Res> get asset;$ResolutionCopyWith<$Res>? get resolution;

}
/// @nodoc
class _$WorkOrderCopyWithImpl<$Res>
    implements $WorkOrderCopyWith<$Res> {
  _$WorkOrderCopyWithImpl(this._self, this._then);

  final WorkOrder _self;
  final $Res Function(WorkOrder) _then;

/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? priority = null,Object? status = null,Object? createdAt = null,Object? dueAt = null,Object? createdById = null,Object? kind = null,Object? issueId = freezed,Object? threadId = freezed,Object? description = freezed,Object? assigneeId = freezed,Object? assigneeName = freezed,Object? etaMinutes = freezed,Object? distanceKm = freezed,Object? events = null,Object? resolution = freezed,Object? holdReason = freezed,Object? holdFinding = freezed,Object? partRequested = null,Object? escalationReason = freezed,Object? reopenReason = freezed,Object? declineReason = freezed,Object? doorRequested = null,Object? doorOpened = null,Object? checklistDone = null,Object? confirmedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as AssetRef,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkOrderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WorkOrderKind,issueId: freezed == issueId ? _self.issueId : issueId // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,assigneeName: freezed == assigneeName ? _self.assigneeName : assigneeName // ignore: cast_nullable_to_non_nullable
as String?,etaMinutes: freezed == etaMinutes ? _self.etaMinutes : etaMinutes // ignore: cast_nullable_to_non_nullable
as int?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<WorkOrderEvent>,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as Resolution?,holdReason: freezed == holdReason ? _self.holdReason : holdReason // ignore: cast_nullable_to_non_nullable
as String?,holdFinding: freezed == holdFinding ? _self.holdFinding : holdFinding // ignore: cast_nullable_to_non_nullable
as String?,partRequested: null == partRequested ? _self.partRequested : partRequested // ignore: cast_nullable_to_non_nullable
as bool,escalationReason: freezed == escalationReason ? _self.escalationReason : escalationReason // ignore: cast_nullable_to_non_nullable
as String?,reopenReason: freezed == reopenReason ? _self.reopenReason : reopenReason // ignore: cast_nullable_to_non_nullable
as String?,declineReason: freezed == declineReason ? _self.declineReason : declineReason // ignore: cast_nullable_to_non_nullable
as String?,doorRequested: null == doorRequested ? _self.doorRequested : doorRequested // ignore: cast_nullable_to_non_nullable
as bool,doorOpened: null == doorOpened ? _self.doorOpened : doorOpened // ignore: cast_nullable_to_non_nullable
as bool,checklistDone: null == checklistDone ? _self.checklistDone : checklistDone // ignore: cast_nullable_to_non_nullable
as List<String>,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetRefCopyWith<$Res> get asset {
  
  return $AssetRefCopyWith<$Res>(_self.asset, (value) {
    return _then(_self.copyWith(asset: value));
  });
}/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResolutionCopyWith<$Res>? get resolution {
    if (_self.resolution == null) {
    return null;
  }

  return $ResolutionCopyWith<$Res>(_self.resolution!, (value) {
    return _then(_self.copyWith(resolution: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkOrder].
extension WorkOrderPatterns on WorkOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkOrder value)  $default,){
final _that = this;
switch (_that) {
case _WorkOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkOrder value)?  $default,){
final _that = this;
switch (_that) {
case _WorkOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  AssetRef asset,  Priority priority,  WorkOrderStatus status,  DateTime createdAt,  DateTime dueAt,  String createdById,  WorkOrderKind kind,  String? issueId,  String? threadId,  String? description,  String? assigneeId,  String? assigneeName,  int? etaMinutes,  double? distanceKm,  List<WorkOrderEvent> events,  Resolution? resolution,  String? holdReason,  String? holdFinding,  bool partRequested,  String? escalationReason,  String? reopenReason,  String? declineReason,  bool doorRequested,  bool doorOpened,  List<String> checklistDone,  DateTime? confirmedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkOrder() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.priority,_that.status,_that.createdAt,_that.dueAt,_that.createdById,_that.kind,_that.issueId,_that.threadId,_that.description,_that.assigneeId,_that.assigneeName,_that.etaMinutes,_that.distanceKm,_that.events,_that.resolution,_that.holdReason,_that.holdFinding,_that.partRequested,_that.escalationReason,_that.reopenReason,_that.declineReason,_that.doorRequested,_that.doorOpened,_that.checklistDone,_that.confirmedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  AssetRef asset,  Priority priority,  WorkOrderStatus status,  DateTime createdAt,  DateTime dueAt,  String createdById,  WorkOrderKind kind,  String? issueId,  String? threadId,  String? description,  String? assigneeId,  String? assigneeName,  int? etaMinutes,  double? distanceKm,  List<WorkOrderEvent> events,  Resolution? resolution,  String? holdReason,  String? holdFinding,  bool partRequested,  String? escalationReason,  String? reopenReason,  String? declineReason,  bool doorRequested,  bool doorOpened,  List<String> checklistDone,  DateTime? confirmedAt)  $default,) {final _that = this;
switch (_that) {
case _WorkOrder():
return $default(_that.id,_that.title,_that.asset,_that.priority,_that.status,_that.createdAt,_that.dueAt,_that.createdById,_that.kind,_that.issueId,_that.threadId,_that.description,_that.assigneeId,_that.assigneeName,_that.etaMinutes,_that.distanceKm,_that.events,_that.resolution,_that.holdReason,_that.holdFinding,_that.partRequested,_that.escalationReason,_that.reopenReason,_that.declineReason,_that.doorRequested,_that.doorOpened,_that.checklistDone,_that.confirmedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  AssetRef asset,  Priority priority,  WorkOrderStatus status,  DateTime createdAt,  DateTime dueAt,  String createdById,  WorkOrderKind kind,  String? issueId,  String? threadId,  String? description,  String? assigneeId,  String? assigneeName,  int? etaMinutes,  double? distanceKm,  List<WorkOrderEvent> events,  Resolution? resolution,  String? holdReason,  String? holdFinding,  bool partRequested,  String? escalationReason,  String? reopenReason,  String? declineReason,  bool doorRequested,  bool doorOpened,  List<String> checklistDone,  DateTime? confirmedAt)?  $default,) {final _that = this;
switch (_that) {
case _WorkOrder() when $default != null:
return $default(_that.id,_that.title,_that.asset,_that.priority,_that.status,_that.createdAt,_that.dueAt,_that.createdById,_that.kind,_that.issueId,_that.threadId,_that.description,_that.assigneeId,_that.assigneeName,_that.etaMinutes,_that.distanceKm,_that.events,_that.resolution,_that.holdReason,_that.holdFinding,_that.partRequested,_that.escalationReason,_that.reopenReason,_that.declineReason,_that.doorRequested,_that.doorOpened,_that.checklistDone,_that.confirmedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkOrder extends WorkOrder {
  const _WorkOrder({required this.id, required this.title, required this.asset, required this.priority, required this.status, required this.createdAt, required this.dueAt, required this.createdById, this.kind = WorkOrderKind.repair, this.issueId, this.threadId, this.description, this.assigneeId, this.assigneeName, this.etaMinutes, this.distanceKm, final  List<WorkOrderEvent> events = const [], this.resolution, this.holdReason, this.holdFinding, this.partRequested = false, this.escalationReason, this.reopenReason, this.declineReason, this.doorRequested = false, this.doorOpened = false, final  List<String> checklistDone = const [], this.confirmedAt}): _events = events,_checklistDone = checklistDone,super._();
  factory _WorkOrder.fromJson(Map<String, dynamic> json) => _$WorkOrderFromJson(json);

@override final  String id;
@override final  String title;
@override final  AssetRef asset;
@override final  Priority priority;
@override final  WorkOrderStatus status;
@override final  DateTime createdAt;
@override final  DateTime dueAt;
@override final  String createdById;
@override@JsonKey() final  WorkOrderKind kind;
@override final  String? issueId;
@override final  String? threadId;
@override final  String? description;
@override final  String? assigneeId;
@override final  String? assigneeName;
@override final  int? etaMinutes;
@override final  double? distanceKm;
 final  List<WorkOrderEvent> _events;
@override@JsonKey() List<WorkOrderEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

@override final  Resolution? resolution;
/// Can't-fix reason key (Needs a part / Needs help / Unsafe to continue / Something else).
@override final  String? holdReason;
/// Engineer's "What did you find?" text when putting the job on hold.
@override final  String? holdFinding;
@override@JsonKey() final  bool partRequested;
@override final  String? escalationReason;
@override final  String? reopenReason;
@override final  String? declineReason;
/// Engineer asked the Station Manager to open the bay door.
@override@JsonKey() final  bool doorRequested;
@override@JsonKey() final  bool doorOpened;
/// Repair checklist items ticked by the engineer.
 final  List<String> _checklistDone;
/// Repair checklist items ticked by the engineer.
@override@JsonKey() List<String> get checklistDone {
  if (_checklistDone is EqualUnmodifiableListView) return _checklistDone;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checklistDone);
}

/// Station Manager confirmed the fix (A13).
@override final  DateTime? confirmedAt;

/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkOrderCopyWith<_WorkOrder> get copyWith => __$WorkOrderCopyWithImpl<_WorkOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkOrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.asset, asset) || other.asset == asset)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.issueId, issueId) || other.issueId == issueId)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.description, description) || other.description == description)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.assigneeName, assigneeName) || other.assigneeName == assigneeName)&&(identical(other.etaMinutes, etaMinutes) || other.etaMinutes == etaMinutes)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&const DeepCollectionEquality().equals(other._events, _events)&&(identical(other.resolution, resolution) || other.resolution == resolution)&&(identical(other.holdReason, holdReason) || other.holdReason == holdReason)&&(identical(other.holdFinding, holdFinding) || other.holdFinding == holdFinding)&&(identical(other.partRequested, partRequested) || other.partRequested == partRequested)&&(identical(other.escalationReason, escalationReason) || other.escalationReason == escalationReason)&&(identical(other.reopenReason, reopenReason) || other.reopenReason == reopenReason)&&(identical(other.declineReason, declineReason) || other.declineReason == declineReason)&&(identical(other.doorRequested, doorRequested) || other.doorRequested == doorRequested)&&(identical(other.doorOpened, doorOpened) || other.doorOpened == doorOpened)&&const DeepCollectionEquality().equals(other._checklistDone, _checklistDone)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,asset,priority,status,createdAt,dueAt,createdById,kind,issueId,threadId,description,assigneeId,assigneeName,etaMinutes,distanceKm,const DeepCollectionEquality().hash(_events),resolution,holdReason,holdFinding,partRequested,escalationReason,reopenReason,declineReason,doorRequested,doorOpened,const DeepCollectionEquality().hash(_checklistDone),confirmedAt]);

@override
String toString() {
  return 'WorkOrder(id: $id, title: $title, asset: $asset, priority: $priority, status: $status, createdAt: $createdAt, dueAt: $dueAt, createdById: $createdById, kind: $kind, issueId: $issueId, threadId: $threadId, description: $description, assigneeId: $assigneeId, assigneeName: $assigneeName, etaMinutes: $etaMinutes, distanceKm: $distanceKm, events: $events, resolution: $resolution, holdReason: $holdReason, holdFinding: $holdFinding, partRequested: $partRequested, escalationReason: $escalationReason, reopenReason: $reopenReason, declineReason: $declineReason, doorRequested: $doorRequested, doorOpened: $doorOpened, checklistDone: $checklistDone, confirmedAt: $confirmedAt)';
}


}

/// @nodoc
abstract mixin class _$WorkOrderCopyWith<$Res> implements $WorkOrderCopyWith<$Res> {
  factory _$WorkOrderCopyWith(_WorkOrder value, $Res Function(_WorkOrder) _then) = __$WorkOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, AssetRef asset, Priority priority, WorkOrderStatus status, DateTime createdAt, DateTime dueAt, String createdById, WorkOrderKind kind, String? issueId, String? threadId, String? description, String? assigneeId, String? assigneeName, int? etaMinutes, double? distanceKm, List<WorkOrderEvent> events, Resolution? resolution, String? holdReason, String? holdFinding, bool partRequested, String? escalationReason, String? reopenReason, String? declineReason, bool doorRequested, bool doorOpened, List<String> checklistDone, DateTime? confirmedAt
});


@override $AssetRefCopyWith<$Res> get asset;@override $ResolutionCopyWith<$Res>? get resolution;

}
/// @nodoc
class __$WorkOrderCopyWithImpl<$Res>
    implements _$WorkOrderCopyWith<$Res> {
  __$WorkOrderCopyWithImpl(this._self, this._then);

  final _WorkOrder _self;
  final $Res Function(_WorkOrder) _then;

/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? asset = null,Object? priority = null,Object? status = null,Object? createdAt = null,Object? dueAt = null,Object? createdById = null,Object? kind = null,Object? issueId = freezed,Object? threadId = freezed,Object? description = freezed,Object? assigneeId = freezed,Object? assigneeName = freezed,Object? etaMinutes = freezed,Object? distanceKm = freezed,Object? events = null,Object? resolution = freezed,Object? holdReason = freezed,Object? holdFinding = freezed,Object? partRequested = null,Object? escalationReason = freezed,Object? reopenReason = freezed,Object? declineReason = freezed,Object? doorRequested = null,Object? doorOpened = null,Object? checklistDone = null,Object? confirmedAt = freezed,}) {
  return _then(_WorkOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,asset: null == asset ? _self.asset : asset // ignore: cast_nullable_to_non_nullable
as AssetRef,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkOrderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdById: null == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WorkOrderKind,issueId: freezed == issueId ? _self.issueId : issueId // ignore: cast_nullable_to_non_nullable
as String?,threadId: freezed == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,assigneeName: freezed == assigneeName ? _self.assigneeName : assigneeName // ignore: cast_nullable_to_non_nullable
as String?,etaMinutes: freezed == etaMinutes ? _self.etaMinutes : etaMinutes // ignore: cast_nullable_to_non_nullable
as int?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<WorkOrderEvent>,resolution: freezed == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as Resolution?,holdReason: freezed == holdReason ? _self.holdReason : holdReason // ignore: cast_nullable_to_non_nullable
as String?,holdFinding: freezed == holdFinding ? _self.holdFinding : holdFinding // ignore: cast_nullable_to_non_nullable
as String?,partRequested: null == partRequested ? _self.partRequested : partRequested // ignore: cast_nullable_to_non_nullable
as bool,escalationReason: freezed == escalationReason ? _self.escalationReason : escalationReason // ignore: cast_nullable_to_non_nullable
as String?,reopenReason: freezed == reopenReason ? _self.reopenReason : reopenReason // ignore: cast_nullable_to_non_nullable
as String?,declineReason: freezed == declineReason ? _self.declineReason : declineReason // ignore: cast_nullable_to_non_nullable
as String?,doorRequested: null == doorRequested ? _self.doorRequested : doorRequested // ignore: cast_nullable_to_non_nullable
as bool,doorOpened: null == doorOpened ? _self.doorOpened : doorOpened // ignore: cast_nullable_to_non_nullable
as bool,checklistDone: null == checklistDone ? _self._checklistDone : checklistDone // ignore: cast_nullable_to_non_nullable
as List<String>,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetRefCopyWith<$Res> get asset {
  
  return $AssetRefCopyWith<$Res>(_self.asset, (value) {
    return _then(_self.copyWith(asset: value));
  });
}/// Create a copy of WorkOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResolutionCopyWith<$Res>? get resolution {
    if (_self.resolution == null) {
    return null;
  }

  return $ResolutionCopyWith<$Res>(_self.resolution!, (value) {
    return _then(_self.copyWith(resolution: value));
  });
}
}


/// @nodoc
mixin _$ChatMessage {

 String get id; String get threadId; MessageKind get kind; DateTime get sentAt; String get text; String? get senderId; String? get senderName; String? get photo; MessageReceipt get receipt;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);

  /// Serializes this ChatMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,threadId,kind,sentAt,text,senderId,senderName,photo,receipt);

@override
String toString() {
  return 'ChatMessage(id: $id, threadId: $threadId, kind: $kind, sentAt: $sentAt, text: $text, senderId: $senderId, senderName: $senderName, photo: $photo, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, String threadId, MessageKind kind, DateTime sentAt, String text, String? senderId, String? senderName, String? photo, MessageReceipt receipt
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? threadId = null,Object? kind = null,Object? sentAt = null,Object? text = null,Object? senderId = freezed,Object? senderName = freezed,Object? photo = freezed,Object? receipt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,threadId: null == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MessageKind,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,senderName: freezed == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,receipt: null == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as MessageReceipt,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String threadId,  MessageKind kind,  DateTime sentAt,  String text,  String? senderId,  String? senderName,  String? photo,  MessageReceipt receipt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.threadId,_that.kind,_that.sentAt,_that.text,_that.senderId,_that.senderName,_that.photo,_that.receipt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String threadId,  MessageKind kind,  DateTime sentAt,  String text,  String? senderId,  String? senderName,  String? photo,  MessageReceipt receipt)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.threadId,_that.kind,_that.sentAt,_that.text,_that.senderId,_that.senderName,_that.photo,_that.receipt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String threadId,  MessageKind kind,  DateTime sentAt,  String text,  String? senderId,  String? senderName,  String? photo,  MessageReceipt receipt)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.threadId,_that.kind,_that.sentAt,_that.text,_that.senderId,_that.senderName,_that.photo,_that.receipt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, required this.threadId, required this.kind, required this.sentAt, required this.text, this.senderId, this.senderName, this.photo, this.receipt = MessageReceipt.sent});
  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);

@override final  String id;
@override final  String threadId;
@override final  MessageKind kind;
@override final  DateTime sentAt;
@override final  String text;
@override final  String? senderId;
@override final  String? senderName;
@override final  String? photo;
@override@JsonKey() final  MessageReceipt receipt;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.threadId, threadId) || other.threadId == threadId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.photo, photo) || other.photo == photo)&&(identical(other.receipt, receipt) || other.receipt == receipt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,threadId,kind,sentAt,text,senderId,senderName,photo,receipt);

@override
String toString() {
  return 'ChatMessage(id: $id, threadId: $threadId, kind: $kind, sentAt: $sentAt, text: $text, senderId: $senderId, senderName: $senderName, photo: $photo, receipt: $receipt)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String threadId, MessageKind kind, DateTime sentAt, String text, String? senderId, String? senderName, String? photo, MessageReceipt receipt
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? threadId = null,Object? kind = null,Object? sentAt = null,Object? text = null,Object? senderId = freezed,Object? senderName = freezed,Object? photo = freezed,Object? receipt = null,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,threadId: null == threadId ? _self.threadId : threadId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MessageKind,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String?,senderName: freezed == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String?,photo: freezed == photo ? _self.photo : photo // ignore: cast_nullable_to_non_nullable
as String?,receipt: null == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as MessageReceipt,
  ));
}


}


/// @nodoc
mixin _$Engineer {

 String get id; String get name; String get phone; EngineerAvailability get availability; List<String> get skills; int get activeJobs; double? get distanceKm; String? get base; double get rating;
/// Create a copy of Engineer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EngineerCopyWith<Engineer> get copyWith => _$EngineerCopyWithImpl<Engineer>(this as Engineer, _$identity);

  /// Serializes this Engineer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Engineer&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.availability, availability) || other.availability == availability)&&const DeepCollectionEquality().equals(other.skills, skills)&&(identical(other.activeJobs, activeJobs) || other.activeJobs == activeJobs)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.base, base) || other.base == base)&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,phone,availability,const DeepCollectionEquality().hash(skills),activeJobs,distanceKm,base,rating);

@override
String toString() {
  return 'Engineer(id: $id, name: $name, phone: $phone, availability: $availability, skills: $skills, activeJobs: $activeJobs, distanceKm: $distanceKm, base: $base, rating: $rating)';
}


}

/// @nodoc
abstract mixin class $EngineerCopyWith<$Res>  {
  factory $EngineerCopyWith(Engineer value, $Res Function(Engineer) _then) = _$EngineerCopyWithImpl;
@useResult
$Res call({
 String id, String name, String phone, EngineerAvailability availability, List<String> skills, int activeJobs, double? distanceKm, String? base, double rating
});




}
/// @nodoc
class _$EngineerCopyWithImpl<$Res>
    implements $EngineerCopyWith<$Res> {
  _$EngineerCopyWithImpl(this._self, this._then);

  final Engineer _self;
  final $Res Function(Engineer) _then;

/// Create a copy of Engineer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? availability = null,Object? skills = null,Object? activeJobs = null,Object? distanceKm = freezed,Object? base = freezed,Object? rating = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as EngineerAvailability,skills: null == skills ? _self.skills : skills // ignore: cast_nullable_to_non_nullable
as List<String>,activeJobs: null == activeJobs ? _self.activeJobs : activeJobs // ignore: cast_nullable_to_non_nullable
as int,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Engineer].
extension EngineerPatterns on Engineer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Engineer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Engineer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Engineer value)  $default,){
final _that = this;
switch (_that) {
case _Engineer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Engineer value)?  $default,){
final _that = this;
switch (_that) {
case _Engineer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String phone,  EngineerAvailability availability,  List<String> skills,  int activeJobs,  double? distanceKm,  String? base,  double rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Engineer() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.availability,_that.skills,_that.activeJobs,_that.distanceKm,_that.base,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String phone,  EngineerAvailability availability,  List<String> skills,  int activeJobs,  double? distanceKm,  String? base,  double rating)  $default,) {final _that = this;
switch (_that) {
case _Engineer():
return $default(_that.id,_that.name,_that.phone,_that.availability,_that.skills,_that.activeJobs,_that.distanceKm,_that.base,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String phone,  EngineerAvailability availability,  List<String> skills,  int activeJobs,  double? distanceKm,  String? base,  double rating)?  $default,) {final _that = this;
switch (_that) {
case _Engineer() when $default != null:
return $default(_that.id,_that.name,_that.phone,_that.availability,_that.skills,_that.activeJobs,_that.distanceKm,_that.base,_that.rating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Engineer implements Engineer {
  const _Engineer({required this.id, required this.name, required this.phone, required this.availability, final  List<String> skills = const [], this.activeJobs = 0, this.distanceKm, this.base, this.rating = 0}): _skills = skills;
  factory _Engineer.fromJson(Map<String, dynamic> json) => _$EngineerFromJson(json);

@override final  String id;
@override final  String name;
@override final  String phone;
@override final  EngineerAvailability availability;
 final  List<String> _skills;
@override@JsonKey() List<String> get skills {
  if (_skills is EqualUnmodifiableListView) return _skills;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skills);
}

@override@JsonKey() final  int activeJobs;
@override final  double? distanceKm;
@override final  String? base;
@override@JsonKey() final  double rating;

/// Create a copy of Engineer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EngineerCopyWith<_Engineer> get copyWith => __$EngineerCopyWithImpl<_Engineer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EngineerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Engineer&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.availability, availability) || other.availability == availability)&&const DeepCollectionEquality().equals(other._skills, _skills)&&(identical(other.activeJobs, activeJobs) || other.activeJobs == activeJobs)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.base, base) || other.base == base)&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,phone,availability,const DeepCollectionEquality().hash(_skills),activeJobs,distanceKm,base,rating);

@override
String toString() {
  return 'Engineer(id: $id, name: $name, phone: $phone, availability: $availability, skills: $skills, activeJobs: $activeJobs, distanceKm: $distanceKm, base: $base, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$EngineerCopyWith<$Res> implements $EngineerCopyWith<$Res> {
  factory _$EngineerCopyWith(_Engineer value, $Res Function(_Engineer) _then) = __$EngineerCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String phone, EngineerAvailability availability, List<String> skills, int activeJobs, double? distanceKm, String? base, double rating
});




}
/// @nodoc
class __$EngineerCopyWithImpl<$Res>
    implements _$EngineerCopyWith<$Res> {
  __$EngineerCopyWithImpl(this._self, this._then);

  final _Engineer _self;
  final $Res Function(_Engineer) _then;

/// Create a copy of Engineer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? phone = null,Object? availability = null,Object? skills = null,Object? activeJobs = null,Object? distanceKm = freezed,Object? base = freezed,Object? rating = null,}) {
  return _then(_Engineer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,availability: null == availability ? _self.availability : availability // ignore: cast_nullable_to_non_nullable
as EngineerAvailability,skills: null == skills ? _self._skills : skills // ignore: cast_nullable_to_non_nullable
as List<String>,activeJobs: null == activeJobs ? _self.activeJobs : activeJobs // ignore: cast_nullable_to_non_nullable
as int,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
