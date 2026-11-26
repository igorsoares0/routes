// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RouteSummary {

 String get id; String get name; String get status; DateTime? get departureAt; int get stopCount; int? get totalDistanceM; DateTime get createdAt;
/// Create a copy of RouteSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteSummaryCopyWith<RouteSummary> get copyWith => _$RouteSummaryCopyWithImpl<RouteSummary>(this as RouteSummary, _$identity);

  /// Serializes this RouteSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.departureAt, _this.departureAt) || other.departureAt == _this.departureAt)&&(identical(other.stopCount, _this.stopCount) || other.stopCount == _this.stopCount)&&(identical(other.totalDistanceM, _this.totalDistanceM) || other.totalDistanceM == _this.totalDistanceM)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.departureAt,_this.stopCount,_this.totalDistanceM,_this.createdAt);
}

@override
String toString() {
  final _this = this as RouteSummary;
  return 'RouteSummary(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, departureAt: ${_this.departureAt}, stopCount: ${_this.stopCount}, totalDistanceM: ${_this.totalDistanceM}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $RouteSummaryCopyWith<$Res>  {
  factory $RouteSummaryCopyWith(RouteSummary value, $Res Function(RouteSummary) _then) = _$RouteSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, DateTime? departureAt, int stopCount, int? totalDistanceM, DateTime createdAt
});




}
/// @nodoc
class _$RouteSummaryCopyWithImpl<$Res>
    implements $RouteSummaryCopyWith<$Res> {
  _$RouteSummaryCopyWithImpl(this._self, this._then);

  final RouteSummary _self;
  final $Res Function(RouteSummary) _then;

/// Create a copy of RouteSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? departureAt = freezed,Object? stopCount = null,Object? totalDistanceM = freezed,Object? createdAt = null,}) {
  return _then(RouteSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,departureAt: freezed == departureAt ? _self.departureAt : departureAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stopCount: null == stopCount ? _self.stopCount : stopCount // ignore: cast_nullable_to_non_nullable
as int,totalDistanceM: freezed == totalDistanceM ? _self.totalDistanceM : totalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteSummary].
extension RouteSummaryPatterns on RouteSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteSummary value)  $default,){
final _that = this;
switch (_that) {
case _RouteSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RouteSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime? departureAt,  int stopCount,  int? totalDistanceM,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.departureAt,_that.stopCount,_that.totalDistanceM,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  DateTime? departureAt,  int stopCount,  int? totalDistanceM,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _RouteSummary():
return $default(_that.id,_that.name,_that.status,_that.departureAt,_that.stopCount,_that.totalDistanceM,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  DateTime? departureAt,  int stopCount,  int? totalDistanceM,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _RouteSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.departureAt,_that.stopCount,_that.totalDistanceM,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteSummary extends RouteSummary {
  const _RouteSummary({required this.id, required this.name, required this.status, this.departureAt, required this.stopCount, this.totalDistanceM, required this.createdAt}): super._();
  factory _RouteSummary.fromJson(Map<String, dynamic> json) => _$RouteSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  DateTime? departureAt;
@override final  int stopCount;
@override final  int? totalDistanceM;
@override final  DateTime createdAt;

/// Create a copy of RouteSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteSummaryCopyWith<_RouteSummary> get copyWith => __$RouteSummaryCopyWithImpl<_RouteSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.departureAt, departureAt) || other.departureAt == departureAt)&&(identical(other.stopCount, stopCount) || other.stopCount == stopCount)&&(identical(other.totalDistanceM, totalDistanceM) || other.totalDistanceM == totalDistanceM)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,departureAt,stopCount,totalDistanceM,createdAt);
}

@override
String toString() {
    return 'RouteSummary(id: $id, name: $name, status: $status, departureAt: $departureAt, stopCount: $stopCount, totalDistanceM: $totalDistanceM, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$RouteSummaryCopyWith<$Res> implements $RouteSummaryCopyWith<$Res> {
  factory _$RouteSummaryCopyWith(_RouteSummary value, $Res Function(_RouteSummary) _then) = __$RouteSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, DateTime? departureAt, int stopCount, int? totalDistanceM, DateTime createdAt
});




}
/// @nodoc
class __$RouteSummaryCopyWithImpl<$Res>
    implements _$RouteSummaryCopyWith<$Res> {
  __$RouteSummaryCopyWithImpl(this._self, this._then);

  final _RouteSummary _self;
  final $Res Function(_RouteSummary) _then;

/// Create a copy of RouteSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? departureAt = freezed,Object? stopCount = null,Object? totalDistanceM = freezed,Object? createdAt = null,}) {
  return _then(_RouteSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,departureAt: freezed == departureAt ? _self.departureAt : departureAt // ignore: cast_nullable_to_non_nullable
as DateTime?,stopCount: null == stopCount ? _self.stopCount : stopCount // ignore: cast_nullable_to_non_nullable
as int,totalDistanceM: freezed == totalDistanceM ? _self.totalDistanceM : totalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
