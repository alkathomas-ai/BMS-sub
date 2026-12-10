// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Alert {

 String get id; String get title; String get stationId; String get location; AlertSource get source; AlertSeverity get severity; DateTime get raisedAt; String? get code; String? get cabinetId; int? get bayNumber; String? get detail;/// Battery pack involved, when known (rider reports name their pack).
 String? get packId;/// Who raised it, for rider reports, e.g. `Arjun Menon · +91 98470 12345`.
 String? get reportedBy; String? get issueId; String? get workOrderId; bool get resolved;
/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertCopyWith<Alert> get copyWith => _$AlertCopyWithImpl<Alert>(this as Alert, _$identity);

  /// Serializes this Alert to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Alert&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.location, location) || other.location == location)&&(identical(other.source, source) || other.source == source)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.raisedAt, raisedAt) || other.raisedAt == raisedAt)&&(identical(other.code, code) || other.code == code)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.reportedBy, reportedBy) || other.reportedBy == reportedBy)&&(identical(other.issueId, issueId) || other.issueId == issueId)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.resolved, resolved) || other.resolved == resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,stationId,location,source,severity,raisedAt,code,cabinetId,bayNumber,detail,packId,reportedBy,issueId,workOrderId,resolved);

@override
String toString() {
  return 'Alert(id: $id, title: $title, stationId: $stationId, location: $location, source: $source, severity: $severity, raisedAt: $raisedAt, code: $code, cabinetId: $cabinetId, bayNumber: $bayNumber, detail: $detail, packId: $packId, reportedBy: $reportedBy, issueId: $issueId, workOrderId: $workOrderId, resolved: $resolved)';
}


}

/// @nodoc
abstract mixin class $AlertCopyWith<$Res>  {
  factory $AlertCopyWith(Alert value, $Res Function(Alert) _then) = _$AlertCopyWithImpl;
@useResult
$Res call({
 String id, String title, String stationId, String location, AlertSource source, AlertSeverity severity, DateTime raisedAt, String? code, String? cabinetId, int? bayNumber, String? detail, String? packId, String? reportedBy, String? issueId, String? workOrderId, bool resolved
});




}
/// @nodoc
class _$AlertCopyWithImpl<$Res>
    implements $AlertCopyWith<$Res> {
  _$AlertCopyWithImpl(this._self, this._then);

  final Alert _self;
  final $Res Function(Alert) _then;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? stationId = null,Object? location = null,Object? source = null,Object? severity = null,Object? raisedAt = null,Object? code = freezed,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? detail = freezed,Object? packId = freezed,Object? reportedBy = freezed,Object? issueId = freezed,Object? workOrderId = freezed,Object? resolved = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as AlertSource,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as AlertSeverity,raisedAt: null == raisedAt ? _self.raisedAt : raisedAt // ignore: cast_nullable_to_non_nullable
as DateTime,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,packId: freezed == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String?,reportedBy: freezed == reportedBy ? _self.reportedBy : reportedBy // ignore: cast_nullable_to_non_nullable
as String?,issueId: freezed == issueId ? _self.issueId : issueId // ignore: cast_nullable_to_non_nullable
as String?,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Alert].
extension AlertPatterns on Alert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Alert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Alert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Alert value)  $default,){
final _that = this;
switch (_that) {
case _Alert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Alert value)?  $default,){
final _that = this;
switch (_that) {
case _Alert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String stationId,  String location,  AlertSource source,  AlertSeverity severity,  DateTime raisedAt,  String? code,  String? cabinetId,  int? bayNumber,  String? detail,  String? packId,  String? reportedBy,  String? issueId,  String? workOrderId,  bool resolved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Alert() when $default != null:
return $default(_that.id,_that.title,_that.stationId,_that.location,_that.source,_that.severity,_that.raisedAt,_that.code,_that.cabinetId,_that.bayNumber,_that.detail,_that.packId,_that.reportedBy,_that.issueId,_that.workOrderId,_that.resolved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String stationId,  String location,  AlertSource source,  AlertSeverity severity,  DateTime raisedAt,  String? code,  String? cabinetId,  int? bayNumber,  String? detail,  String? packId,  String? reportedBy,  String? issueId,  String? workOrderId,  bool resolved)  $default,) {final _that = this;
switch (_that) {
case _Alert():
return $default(_that.id,_that.title,_that.stationId,_that.location,_that.source,_that.severity,_that.raisedAt,_that.code,_that.cabinetId,_that.bayNumber,_that.detail,_that.packId,_that.reportedBy,_that.issueId,_that.workOrderId,_that.resolved);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String stationId,  String location,  AlertSource source,  AlertSeverity severity,  DateTime raisedAt,  String? code,  String? cabinetId,  int? bayNumber,  String? detail,  String? packId,  String? reportedBy,  String? issueId,  String? workOrderId,  bool resolved)?  $default,) {final _that = this;
switch (_that) {
case _Alert() when $default != null:
return $default(_that.id,_that.title,_that.stationId,_that.location,_that.source,_that.severity,_that.raisedAt,_that.code,_that.cabinetId,_that.bayNumber,_that.detail,_that.packId,_that.reportedBy,_that.issueId,_that.workOrderId,_that.resolved);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Alert implements Alert {
  const _Alert({required this.id, required this.title, required this.stationId, required this.location, required this.source, required this.severity, required this.raisedAt, this.code, this.cabinetId, this.bayNumber, this.detail, this.packId, this.reportedBy, this.issueId, this.workOrderId, this.resolved = false});
  factory _Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);

@override final  String id;
@override final  String title;
@override final  String stationId;
@override final  String location;
@override final  AlertSource source;
@override final  AlertSeverity severity;
@override final  DateTime raisedAt;
@override final  String? code;
@override final  String? cabinetId;
@override final  int? bayNumber;
@override final  String? detail;
/// Battery pack involved, when known (rider reports name their pack).
@override final  String? packId;
/// Who raised it, for rider reports, e.g. `Arjun Menon · +91 98470 12345`.
@override final  String? reportedBy;
@override final  String? issueId;
@override final  String? workOrderId;
@override@JsonKey() final  bool resolved;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertCopyWith<_Alert> get copyWith => __$AlertCopyWithImpl<_Alert>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Alert&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.stationId, stationId) || other.stationId == stationId)&&(identical(other.location, location) || other.location == location)&&(identical(other.source, source) || other.source == source)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.raisedAt, raisedAt) || other.raisedAt == raisedAt)&&(identical(other.code, code) || other.code == code)&&(identical(other.cabinetId, cabinetId) || other.cabinetId == cabinetId)&&(identical(other.bayNumber, bayNumber) || other.bayNumber == bayNumber)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.packId, packId) || other.packId == packId)&&(identical(other.reportedBy, reportedBy) || other.reportedBy == reportedBy)&&(identical(other.issueId, issueId) || other.issueId == issueId)&&(identical(other.workOrderId, workOrderId) || other.workOrderId == workOrderId)&&(identical(other.resolved, resolved) || other.resolved == resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,stationId,location,source,severity,raisedAt,code,cabinetId,bayNumber,detail,packId,reportedBy,issueId,workOrderId,resolved);

@override
String toString() {
  return 'Alert(id: $id, title: $title, stationId: $stationId, location: $location, source: $source, severity: $severity, raisedAt: $raisedAt, code: $code, cabinetId: $cabinetId, bayNumber: $bayNumber, detail: $detail, packId: $packId, reportedBy: $reportedBy, issueId: $issueId, workOrderId: $workOrderId, resolved: $resolved)';
}


}

/// @nodoc
abstract mixin class _$AlertCopyWith<$Res> implements $AlertCopyWith<$Res> {
  factory _$AlertCopyWith(_Alert value, $Res Function(_Alert) _then) = __$AlertCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String stationId, String location, AlertSource source, AlertSeverity severity, DateTime raisedAt, String? code, String? cabinetId, int? bayNumber, String? detail, String? packId, String? reportedBy, String? issueId, String? workOrderId, bool resolved
});




}
/// @nodoc
class __$AlertCopyWithImpl<$Res>
    implements _$AlertCopyWith<$Res> {
  __$AlertCopyWithImpl(this._self, this._then);

  final _Alert _self;
  final $Res Function(_Alert) _then;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? stationId = null,Object? location = null,Object? source = null,Object? severity = null,Object? raisedAt = null,Object? code = freezed,Object? cabinetId = freezed,Object? bayNumber = freezed,Object? detail = freezed,Object? packId = freezed,Object? reportedBy = freezed,Object? issueId = freezed,Object? workOrderId = freezed,Object? resolved = null,}) {
  return _then(_Alert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,stationId: null == stationId ? _self.stationId : stationId // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as AlertSource,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as AlertSeverity,raisedAt: null == raisedAt ? _self.raisedAt : raisedAt // ignore: cast_nullable_to_non_nullable
as DateTime,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,cabinetId: freezed == cabinetId ? _self.cabinetId : cabinetId // ignore: cast_nullable_to_non_nullable
as String?,bayNumber: freezed == bayNumber ? _self.bayNumber : bayNumber // ignore: cast_nullable_to_non_nullable
as int?,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,packId: freezed == packId ? _self.packId : packId // ignore: cast_nullable_to_non_nullable
as String?,reportedBy: freezed == reportedBy ? _self.reportedBy : reportedBy // ignore: cast_nullable_to_non_nullable
as String?,issueId: freezed == issueId ? _self.issueId : issueId // ignore: cast_nullable_to_non_nullable
as String?,workOrderId: freezed == workOrderId ? _self.workOrderId : workOrderId // ignore: cast_nullable_to_non_nullable
as String?,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
