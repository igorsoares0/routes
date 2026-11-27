// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LonLat {

 double get lon; double get lat;
/// Create a copy of LonLat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LonLatCopyWith<LonLat> get copyWith => _$LonLatCopyWithImpl<LonLat>(this as LonLat, _$identity);

  /// Serializes this LonLat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LonLat;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LonLat&&(identical(other.lon, _this.lon) || other.lon == _this.lon)&&(identical(other.lat, _this.lat) || other.lat == _this.lat));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LonLat;
  return Object.hash(runtimeType,_this.lon,_this.lat);
}

@override
String toString() {
  final _this = this as LonLat;
  return 'LonLat(lon: ${_this.lon}, lat: ${_this.lat})';
}


}

/// @nodoc
abstract mixin class $LonLatCopyWith<$Res>  {
  factory $LonLatCopyWith(LonLat value, $Res Function(LonLat) _then) = _$LonLatCopyWithImpl;
@useResult
$Res call({
 double lon, double lat
});




}
/// @nodoc
class _$LonLatCopyWithImpl<$Res>
    implements $LonLatCopyWith<$Res> {
  _$LonLatCopyWithImpl(this._self, this._then);

  final LonLat _self;
  final $Res Function(LonLat) _then;

/// Create a copy of LonLat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lon = null,Object? lat = null,}) {
  return _then(LonLat(
lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [LonLat].
extension LonLatPatterns on LonLat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LonLat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LonLat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LonLat value)  $default,){
final _that = this;
switch (_that) {
case _LonLat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LonLat value)?  $default,){
final _that = this;
switch (_that) {
case _LonLat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double lon,  double lat)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LonLat() when $default != null:
return $default(_that.lon,_that.lat);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double lon,  double lat)  $default,) {final _that = this;
switch (_that) {
case _LonLat():
return $default(_that.lon,_that.lat);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double lon,  double lat)?  $default,) {final _that = this;
switch (_that) {
case _LonLat() when $default != null:
return $default(_that.lon,_that.lat);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LonLat implements LonLat {
  const _LonLat({required this.lon, required this.lat});
  factory _LonLat.fromJson(Map<String, dynamic> json) => _$LonLatFromJson(json);

@override final  double lon;
@override final  double lat;

/// Create a copy of LonLat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LonLatCopyWith<_LonLat> get copyWith => __$LonLatCopyWithImpl<_LonLat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LonLatToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LonLat&&(identical(other.lon, lon) || other.lon == lon)&&(identical(other.lat, lat) || other.lat == lat));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lon,lat);
}

@override
String toString() {
    return 'LonLat(lon: $lon, lat: $lat)';
}


}

/// @nodoc
abstract mixin class _$LonLatCopyWith<$Res> implements $LonLatCopyWith<$Res> {
  factory _$LonLatCopyWith(_LonLat value, $Res Function(_LonLat) _then) = __$LonLatCopyWithImpl;
@override @useResult
$Res call({
 double lon, double lat
});




}
/// @nodoc
class __$LonLatCopyWithImpl<$Res>
    implements _$LonLatCopyWith<$Res> {
  __$LonLatCopyWithImpl(this._self, this._then);

  final _LonLat _self;
  final $Res Function(_LonLat) _then;

/// Create a copy of LonLat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lon = null,Object? lat = null,}) {
  return _then(_LonLat(
lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as double,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$Stop {

 String get id; String get rawAddress; List<String> get complements; int get packageCount; LonLat? get location; String? get geocodeSource; double? get geocodeConfidence; String? get label; String? get district; bool get needsReview; String? get timeWindowStart; String? get timeWindowEnd; int get serviceTimeS; int get priority; int? get sequence; String? get eta; String get status; String? get failureReason; bool get hasPhoto; String? get proofNote; String? get notes; String? get completedAt;
/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopCopyWith<Stop> get copyWith => _$StopCopyWithImpl<Stop>(this as Stop, _$identity);

  /// Serializes this Stop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Stop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stop&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rawAddress, _this.rawAddress) || other.rawAddress == _this.rawAddress)&&const DeepCollectionEquality().equals(other.complements, _this.complements)&&(identical(other.packageCount, _this.packageCount) || other.packageCount == _this.packageCount)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.geocodeSource, _this.geocodeSource) || other.geocodeSource == _this.geocodeSource)&&(identical(other.geocodeConfidence, _this.geocodeConfidence) || other.geocodeConfidence == _this.geocodeConfidence)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.needsReview, _this.needsReview) || other.needsReview == _this.needsReview)&&(identical(other.timeWindowStart, _this.timeWindowStart) || other.timeWindowStart == _this.timeWindowStart)&&(identical(other.timeWindowEnd, _this.timeWindowEnd) || other.timeWindowEnd == _this.timeWindowEnd)&&(identical(other.serviceTimeS, _this.serviceTimeS) || other.serviceTimeS == _this.serviceTimeS)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.sequence, _this.sequence) || other.sequence == _this.sequence)&&(identical(other.eta, _this.eta) || other.eta == _this.eta)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.failureReason, _this.failureReason) || other.failureReason == _this.failureReason)&&(identical(other.hasPhoto, _this.hasPhoto) || other.hasPhoto == _this.hasPhoto)&&(identical(other.proofNote, _this.proofNote) || other.proofNote == _this.proofNote)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Stop;
  return Object.hashAll([runtimeType,_this.id,_this.rawAddress,const DeepCollectionEquality().hash(_this.complements),_this.packageCount,_this.location,_this.geocodeSource,_this.geocodeConfidence,_this.label,_this.district,_this.needsReview,_this.timeWindowStart,_this.timeWindowEnd,_this.serviceTimeS,_this.priority,_this.sequence,_this.eta,_this.status,_this.failureReason,_this.hasPhoto,_this.proofNote,_this.notes,_this.completedAt]);
}

@override
String toString() {
  final _this = this as Stop;
  return 'Stop(id: ${_this.id}, rawAddress: ${_this.rawAddress}, complements: ${_this.complements}, packageCount: ${_this.packageCount}, location: ${_this.location}, geocodeSource: ${_this.geocodeSource}, geocodeConfidence: ${_this.geocodeConfidence}, label: ${_this.label}, district: ${_this.district}, needsReview: ${_this.needsReview}, timeWindowStart: ${_this.timeWindowStart}, timeWindowEnd: ${_this.timeWindowEnd}, serviceTimeS: ${_this.serviceTimeS}, priority: ${_this.priority}, sequence: ${_this.sequence}, eta: ${_this.eta}, status: ${_this.status}, failureReason: ${_this.failureReason}, hasPhoto: ${_this.hasPhoto}, proofNote: ${_this.proofNote}, notes: ${_this.notes}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $StopCopyWith<$Res>  {
  factory $StopCopyWith(Stop value, $Res Function(Stop) _then) = _$StopCopyWithImpl;
@useResult
$Res call({
 String id, String rawAddress, List<String> complements, int packageCount, LonLat? location, String? geocodeSource, double? geocodeConfidence, String? label, String? district, bool needsReview, String? timeWindowStart, String? timeWindowEnd, int serviceTimeS, int priority, int? sequence, String? eta, String status, String? failureReason, bool hasPhoto, String? proofNote, String? notes, String? completedAt
});


$LonLatCopyWith<$Res>? get location;

}
/// @nodoc
class _$StopCopyWithImpl<$Res>
    implements $StopCopyWith<$Res> {
  _$StopCopyWithImpl(this._self, this._then);

  final Stop _self;
  final $Res Function(Stop) _then;

/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rawAddress = null,Object? complements = null,Object? packageCount = null,Object? location = freezed,Object? geocodeSource = freezed,Object? geocodeConfidence = freezed,Object? label = freezed,Object? district = freezed,Object? needsReview = null,Object? timeWindowStart = freezed,Object? timeWindowEnd = freezed,Object? serviceTimeS = null,Object? priority = null,Object? sequence = freezed,Object? eta = freezed,Object? status = null,Object? failureReason = freezed,Object? hasPhoto = null,Object? proofNote = freezed,Object? notes = freezed,Object? completedAt = freezed,}) {
  return _then(Stop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rawAddress: null == rawAddress ? _self.rawAddress : rawAddress // ignore: cast_nullable_to_non_nullable
as String,complements: null == complements ? _self.complements : complements // ignore: cast_nullable_to_non_nullable
as List<String>,packageCount: null == packageCount ? _self.packageCount : packageCount // ignore: cast_nullable_to_non_nullable
as int,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LonLat?,geocodeSource: freezed == geocodeSource ? _self.geocodeSource : geocodeSource // ignore: cast_nullable_to_non_nullable
as String?,geocodeConfidence: freezed == geocodeConfidence ? _self.geocodeConfidence : geocodeConfidence // ignore: cast_nullable_to_non_nullable
as double?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,needsReview: null == needsReview ? _self.needsReview : needsReview // ignore: cast_nullable_to_non_nullable
as bool,timeWindowStart: freezed == timeWindowStart ? _self.timeWindowStart : timeWindowStart // ignore: cast_nullable_to_non_nullable
as String?,timeWindowEnd: freezed == timeWindowEnd ? _self.timeWindowEnd : timeWindowEnd // ignore: cast_nullable_to_non_nullable
as String?,serviceTimeS: null == serviceTimeS ? _self.serviceTimeS : serviceTimeS // ignore: cast_nullable_to_non_nullable
as int,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,sequence: freezed == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,hasPhoto: null == hasPhoto ? _self.hasPhoto : hasPhoto // ignore: cast_nullable_to_non_nullable
as bool,proofNote: freezed == proofNote ? _self.proofNote : proofNote // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [Stop].
extension StopPatterns on Stop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stop value)  $default,){
final _that = this;
switch (_that) {
case _Stop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stop value)?  $default,){
final _that = this;
switch (_that) {
case _Stop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String rawAddress,  List<String> complements,  int packageCount,  LonLat? location,  String? geocodeSource,  double? geocodeConfidence,  String? label,  String? district,  bool needsReview,  String? timeWindowStart,  String? timeWindowEnd,  int serviceTimeS,  int priority,  int? sequence,  String? eta,  String status,  String? failureReason,  bool hasPhoto,  String? proofNote,  String? notes,  String? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stop() when $default != null:
return $default(_that.id,_that.rawAddress,_that.complements,_that.packageCount,_that.location,_that.geocodeSource,_that.geocodeConfidence,_that.label,_that.district,_that.needsReview,_that.timeWindowStart,_that.timeWindowEnd,_that.serviceTimeS,_that.priority,_that.sequence,_that.eta,_that.status,_that.failureReason,_that.hasPhoto,_that.proofNote,_that.notes,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String rawAddress,  List<String> complements,  int packageCount,  LonLat? location,  String? geocodeSource,  double? geocodeConfidence,  String? label,  String? district,  bool needsReview,  String? timeWindowStart,  String? timeWindowEnd,  int serviceTimeS,  int priority,  int? sequence,  String? eta,  String status,  String? failureReason,  bool hasPhoto,  String? proofNote,  String? notes,  String? completedAt)  $default,) {final _that = this;
switch (_that) {
case _Stop():
return $default(_that.id,_that.rawAddress,_that.complements,_that.packageCount,_that.location,_that.geocodeSource,_that.geocodeConfidence,_that.label,_that.district,_that.needsReview,_that.timeWindowStart,_that.timeWindowEnd,_that.serviceTimeS,_that.priority,_that.sequence,_that.eta,_that.status,_that.failureReason,_that.hasPhoto,_that.proofNote,_that.notes,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String rawAddress,  List<String> complements,  int packageCount,  LonLat? location,  String? geocodeSource,  double? geocodeConfidence,  String? label,  String? district,  bool needsReview,  String? timeWindowStart,  String? timeWindowEnd,  int serviceTimeS,  int priority,  int? sequence,  String? eta,  String status,  String? failureReason,  bool hasPhoto,  String? proofNote,  String? notes,  String? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _Stop() when $default != null:
return $default(_that.id,_that.rawAddress,_that.complements,_that.packageCount,_that.location,_that.geocodeSource,_that.geocodeConfidence,_that.label,_that.district,_that.needsReview,_that.timeWindowStart,_that.timeWindowEnd,_that.serviceTimeS,_that.priority,_that.sequence,_that.eta,_that.status,_that.failureReason,_that.hasPhoto,_that.proofNote,_that.notes,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Stop extends Stop {
  const _Stop({required this.id, required this.rawAddress,  List<String> complements = const [], this.packageCount = 1, this.location, this.geocodeSource, this.geocodeConfidence, this.label, this.district, this.needsReview = false, this.timeWindowStart, this.timeWindowEnd, this.serviceTimeS = 60, this.priority = 0, this.sequence, this.eta, this.status = 'pending', this.failureReason, this.hasPhoto = false, this.proofNote, this.notes, this.completedAt}): _complements = complements,super._();
  factory _Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);

@override final  String id;
@override final  String rawAddress;
 final  List<String> _complements;
@override@JsonKey() List<String> get complements {
  if (_complements is EqualUnmodifiableListView) return _complements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_complements);
}

@override@JsonKey() final  int packageCount;
@override final  LonLat? location;
@override final  String? geocodeSource;
@override final  double? geocodeConfidence;
@override final  String? label;
@override final  String? district;
@override@JsonKey() final  bool needsReview;
@override final  String? timeWindowStart;
@override final  String? timeWindowEnd;
@override@JsonKey() final  int serviceTimeS;
@override@JsonKey() final  int priority;
@override final  int? sequence;
@override final  String? eta;
@override@JsonKey() final  String status;
@override final  String? failureReason;
@override@JsonKey() final  bool hasPhoto;
@override final  String? proofNote;
@override final  String? notes;
@override final  String? completedAt;

/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopCopyWith<_Stop> get copyWith => __$StopCopyWithImpl<_Stop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StopToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stop&&(identical(other.id, id) || other.id == id)&&(identical(other.rawAddress, rawAddress) || other.rawAddress == rawAddress)&&const DeepCollectionEquality().equals(other.complements, _complements)&&(identical(other.packageCount, packageCount) || other.packageCount == packageCount)&&(identical(other.location, location) || other.location == location)&&(identical(other.geocodeSource, geocodeSource) || other.geocodeSource == geocodeSource)&&(identical(other.geocodeConfidence, geocodeConfidence) || other.geocodeConfidence == geocodeConfidence)&&(identical(other.label, label) || other.label == label)&&(identical(other.district, district) || other.district == district)&&(identical(other.needsReview, needsReview) || other.needsReview == needsReview)&&(identical(other.timeWindowStart, timeWindowStart) || other.timeWindowStart == timeWindowStart)&&(identical(other.timeWindowEnd, timeWindowEnd) || other.timeWindowEnd == timeWindowEnd)&&(identical(other.serviceTimeS, serviceTimeS) || other.serviceTimeS == serviceTimeS)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.status, status) || other.status == status)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.hasPhoto, hasPhoto) || other.hasPhoto == hasPhoto)&&(identical(other.proofNote, proofNote) || other.proofNote == proofNote)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,rawAddress,const DeepCollectionEquality().hash(_complements),packageCount,location,geocodeSource,geocodeConfidence,label,district,needsReview,timeWindowStart,timeWindowEnd,serviceTimeS,priority,sequence,eta,status,failureReason,hasPhoto,proofNote,notes,completedAt]);
}

@override
String toString() {
    return 'Stop(id: $id, rawAddress: $rawAddress, complements: $complements, packageCount: $packageCount, location: $location, geocodeSource: $geocodeSource, geocodeConfidence: $geocodeConfidence, label: $label, district: $district, needsReview: $needsReview, timeWindowStart: $timeWindowStart, timeWindowEnd: $timeWindowEnd, serviceTimeS: $serviceTimeS, priority: $priority, sequence: $sequence, eta: $eta, status: $status, failureReason: $failureReason, hasPhoto: $hasPhoto, proofNote: $proofNote, notes: $notes, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$StopCopyWith<$Res> implements $StopCopyWith<$Res> {
  factory _$StopCopyWith(_Stop value, $Res Function(_Stop) _then) = __$StopCopyWithImpl;
@override @useResult
$Res call({
 String id, String rawAddress, List<String> complements, int packageCount, LonLat? location, String? geocodeSource, double? geocodeConfidence, String? label, String? district, bool needsReview, String? timeWindowStart, String? timeWindowEnd, int serviceTimeS, int priority, int? sequence, String? eta, String status, String? failureReason, bool hasPhoto, String? proofNote, String? notes, String? completedAt
});


@override $LonLatCopyWith<$Res>? get location;

}
/// @nodoc
class __$StopCopyWithImpl<$Res>
    implements _$StopCopyWith<$Res> {
  __$StopCopyWithImpl(this._self, this._then);

  final _Stop _self;
  final $Res Function(_Stop) _then;

/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rawAddress = null,Object? complements = null,Object? packageCount = null,Object? location = freezed,Object? geocodeSource = freezed,Object? geocodeConfidence = freezed,Object? label = freezed,Object? district = freezed,Object? needsReview = null,Object? timeWindowStart = freezed,Object? timeWindowEnd = freezed,Object? serviceTimeS = null,Object? priority = null,Object? sequence = freezed,Object? eta = freezed,Object? status = null,Object? failureReason = freezed,Object? hasPhoto = null,Object? proofNote = freezed,Object? notes = freezed,Object? completedAt = freezed,}) {
  return _then(_Stop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rawAddress: null == rawAddress ? _self.rawAddress : rawAddress // ignore: cast_nullable_to_non_nullable
as String,complements: null == complements ? _self._complements : complements // ignore: cast_nullable_to_non_nullable
as List<String>,packageCount: null == packageCount ? _self.packageCount : packageCount // ignore: cast_nullable_to_non_nullable
as int,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LonLat?,geocodeSource: freezed == geocodeSource ? _self.geocodeSource : geocodeSource // ignore: cast_nullable_to_non_nullable
as String?,geocodeConfidence: freezed == geocodeConfidence ? _self.geocodeConfidence : geocodeConfidence // ignore: cast_nullable_to_non_nullable
as double?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,needsReview: null == needsReview ? _self.needsReview : needsReview // ignore: cast_nullable_to_non_nullable
as bool,timeWindowStart: freezed == timeWindowStart ? _self.timeWindowStart : timeWindowStart // ignore: cast_nullable_to_non_nullable
as String?,timeWindowEnd: freezed == timeWindowEnd ? _self.timeWindowEnd : timeWindowEnd // ignore: cast_nullable_to_non_nullable
as String?,serviceTimeS: null == serviceTimeS ? _self.serviceTimeS : serviceTimeS // ignore: cast_nullable_to_non_nullable
as int,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,sequence: freezed == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,hasPhoto: null == hasPhoto ? _self.hasPhoto : hasPhoto // ignore: cast_nullable_to_non_nullable
as bool,proofNote: freezed == proofNote ? _self.proofNote : proofNote // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Stop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// @nodoc
mixin _$Leg {

 int get idx; String? get fromStopId; String? get toStopId; String get polyline6; int get distanceM; int get durationS;
/// Create a copy of Leg
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegCopyWith<Leg> get copyWith => _$LegCopyWithImpl<Leg>(this as Leg, _$identity);

  /// Serializes this Leg to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Leg;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Leg&&(identical(other.idx, _this.idx) || other.idx == _this.idx)&&(identical(other.fromStopId, _this.fromStopId) || other.fromStopId == _this.fromStopId)&&(identical(other.toStopId, _this.toStopId) || other.toStopId == _this.toStopId)&&(identical(other.polyline6, _this.polyline6) || other.polyline6 == _this.polyline6)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.durationS, _this.durationS) || other.durationS == _this.durationS));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Leg;
  return Object.hash(runtimeType,_this.idx,_this.fromStopId,_this.toStopId,_this.polyline6,_this.distanceM,_this.durationS);
}

@override
String toString() {
  final _this = this as Leg;
  return 'Leg(idx: ${_this.idx}, fromStopId: ${_this.fromStopId}, toStopId: ${_this.toStopId}, polyline6: ${_this.polyline6}, distanceM: ${_this.distanceM}, durationS: ${_this.durationS})';
}


}

/// @nodoc
abstract mixin class $LegCopyWith<$Res>  {
  factory $LegCopyWith(Leg value, $Res Function(Leg) _then) = _$LegCopyWithImpl;
@useResult
$Res call({
 int idx, String? fromStopId, String? toStopId, String polyline6, int distanceM, int durationS
});




}
/// @nodoc
class _$LegCopyWithImpl<$Res>
    implements $LegCopyWith<$Res> {
  _$LegCopyWithImpl(this._self, this._then);

  final Leg _self;
  final $Res Function(Leg) _then;

/// Create a copy of Leg
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? idx = null,Object? fromStopId = freezed,Object? toStopId = freezed,Object? polyline6 = null,Object? distanceM = null,Object? durationS = null,}) {
  return _then(Leg(
idx: null == idx ? _self.idx : idx // ignore: cast_nullable_to_non_nullable
as int,fromStopId: freezed == fromStopId ? _self.fromStopId : fromStopId // ignore: cast_nullable_to_non_nullable
as String?,toStopId: freezed == toStopId ? _self.toStopId : toStopId // ignore: cast_nullable_to_non_nullable
as String?,polyline6: null == polyline6 ? _self.polyline6 : polyline6 // ignore: cast_nullable_to_non_nullable
as String,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Leg].
extension LegPatterns on Leg {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Leg value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Leg() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Leg value)  $default,){
final _that = this;
switch (_that) {
case _Leg():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Leg value)?  $default,){
final _that = this;
switch (_that) {
case _Leg() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int idx,  String? fromStopId,  String? toStopId,  String polyline6,  int distanceM,  int durationS)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Leg() when $default != null:
return $default(_that.idx,_that.fromStopId,_that.toStopId,_that.polyline6,_that.distanceM,_that.durationS);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int idx,  String? fromStopId,  String? toStopId,  String polyline6,  int distanceM,  int durationS)  $default,) {final _that = this;
switch (_that) {
case _Leg():
return $default(_that.idx,_that.fromStopId,_that.toStopId,_that.polyline6,_that.distanceM,_that.durationS);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int idx,  String? fromStopId,  String? toStopId,  String polyline6,  int distanceM,  int durationS)?  $default,) {final _that = this;
switch (_that) {
case _Leg() when $default != null:
return $default(_that.idx,_that.fromStopId,_that.toStopId,_that.polyline6,_that.distanceM,_that.durationS);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Leg implements Leg {
  const _Leg({required this.idx, this.fromStopId, this.toStopId, required this.polyline6, required this.distanceM, required this.durationS});
  factory _Leg.fromJson(Map<String, dynamic> json) => _$LegFromJson(json);

@override final  int idx;
@override final  String? fromStopId;
@override final  String? toStopId;
@override final  String polyline6;
@override final  int distanceM;
@override final  int durationS;

/// Create a copy of Leg
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegCopyWith<_Leg> get copyWith => __$LegCopyWithImpl<_Leg>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Leg&&(identical(other.idx, idx) || other.idx == idx)&&(identical(other.fromStopId, fromStopId) || other.fromStopId == fromStopId)&&(identical(other.toStopId, toStopId) || other.toStopId == toStopId)&&(identical(other.polyline6, polyline6) || other.polyline6 == polyline6)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.durationS, durationS) || other.durationS == durationS));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,idx,fromStopId,toStopId,polyline6,distanceM,durationS);
}

@override
String toString() {
    return 'Leg(idx: $idx, fromStopId: $fromStopId, toStopId: $toStopId, polyline6: $polyline6, distanceM: $distanceM, durationS: $durationS)';
}


}

/// @nodoc
abstract mixin class _$LegCopyWith<$Res> implements $LegCopyWith<$Res> {
  factory _$LegCopyWith(_Leg value, $Res Function(_Leg) _then) = __$LegCopyWithImpl;
@override @useResult
$Res call({
 int idx, String? fromStopId, String? toStopId, String polyline6, int distanceM, int durationS
});




}
/// @nodoc
class __$LegCopyWithImpl<$Res>
    implements _$LegCopyWith<$Res> {
  __$LegCopyWithImpl(this._self, this._then);

  final _Leg _self;
  final $Res Function(_Leg) _then;

/// Create a copy of Leg
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? idx = null,Object? fromStopId = freezed,Object? toStopId = freezed,Object? polyline6 = null,Object? distanceM = null,Object? durationS = null,}) {
  return _then(_Leg(
idx: null == idx ? _self.idx : idx // ignore: cast_nullable_to_non_nullable
as int,fromStopId: freezed == fromStopId ? _self.fromStopId : fromStopId // ignore: cast_nullable_to_non_nullable
as String?,toStopId: freezed == toStopId ? _self.toStopId : toStopId // ignore: cast_nullable_to_non_nullable
as String?,polyline6: null == polyline6 ? _self.polyline6 : polyline6 // ignore: cast_nullable_to_non_nullable
as String,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Unassigned {

 String get stopId; String get reason;
/// Create a copy of Unassigned
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnassignedCopyWith<Unassigned> get copyWith => _$UnassignedCopyWithImpl<Unassigned>(this as Unassigned, _$identity);

  /// Serializes this Unassigned to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Unassigned;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Unassigned&&(identical(other.stopId, _this.stopId) || other.stopId == _this.stopId)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Unassigned;
  return Object.hash(runtimeType,_this.stopId,_this.reason);
}

@override
String toString() {
  final _this = this as Unassigned;
  return 'Unassigned(stopId: ${_this.stopId}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $UnassignedCopyWith<$Res>  {
  factory $UnassignedCopyWith(Unassigned value, $Res Function(Unassigned) _then) = _$UnassignedCopyWithImpl;
@useResult
$Res call({
 String stopId, String reason
});




}
/// @nodoc
class _$UnassignedCopyWithImpl<$Res>
    implements $UnassignedCopyWith<$Res> {
  _$UnassignedCopyWithImpl(this._self, this._then);

  final Unassigned _self;
  final $Res Function(Unassigned) _then;

/// Create a copy of Unassigned
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stopId = null,Object? reason = null,}) {
  return _then(Unassigned(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Unassigned].
extension UnassignedPatterns on Unassigned {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Unassigned value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Unassigned() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Unassigned value)  $default,){
final _that = this;
switch (_that) {
case _Unassigned():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Unassigned value)?  $default,){
final _that = this;
switch (_that) {
case _Unassigned() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stopId,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Unassigned() when $default != null:
return $default(_that.stopId,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stopId,  String reason)  $default,) {final _that = this;
switch (_that) {
case _Unassigned():
return $default(_that.stopId,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stopId,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _Unassigned() when $default != null:
return $default(_that.stopId,_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Unassigned implements Unassigned {
  const _Unassigned({required this.stopId, required this.reason});
  factory _Unassigned.fromJson(Map<String, dynamic> json) => _$UnassignedFromJson(json);

@override final  String stopId;
@override final  String reason;

/// Create a copy of Unassigned
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnassignedCopyWith<_Unassigned> get copyWith => __$UnassignedCopyWithImpl<_Unassigned>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnassignedToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Unassigned&&(identical(other.stopId, stopId) || other.stopId == stopId)&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stopId,reason);
}

@override
String toString() {
    return 'Unassigned(stopId: $stopId, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$UnassignedCopyWith<$Res> implements $UnassignedCopyWith<$Res> {
  factory _$UnassignedCopyWith(_Unassigned value, $Res Function(_Unassigned) _then) = __$UnassignedCopyWithImpl;
@override @useResult
$Res call({
 String stopId, String reason
});




}
/// @nodoc
class __$UnassignedCopyWithImpl<$Res>
    implements _$UnassignedCopyWith<$Res> {
  __$UnassignedCopyWithImpl(this._self, this._then);

  final _Unassigned _self;
  final $Res Function(_Unassigned) _then;

/// Create a copy of Unassigned
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stopId = null,Object? reason = null,}) {
  return _then(_Unassigned(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RouteDetail {

 String get id; String get name; String get status; String? get timezone; String? get departureAt; LonLat? get start; String? get startAddress; String get endMode; LonLat? get end; String? get endAddress; int? get totalDistanceM; int? get totalDurationS; int? get originalDistanceM; int get currentLeg; String? get startedAt; String? get finishedAt; List<Stop> get stops; List<Leg> get legs; List<Unassigned> get unassigned;
/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteDetailCopyWith<RouteDetail> get copyWith => _$RouteDetailCopyWithImpl<RouteDetail>(this as RouteDetail, _$identity);

  /// Serializes this RouteDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.departureAt, _this.departureAt) || other.departureAt == _this.departureAt)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.startAddress, _this.startAddress) || other.startAddress == _this.startAddress)&&(identical(other.endMode, _this.endMode) || other.endMode == _this.endMode)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.endAddress, _this.endAddress) || other.endAddress == _this.endAddress)&&(identical(other.totalDistanceM, _this.totalDistanceM) || other.totalDistanceM == _this.totalDistanceM)&&(identical(other.totalDurationS, _this.totalDurationS) || other.totalDurationS == _this.totalDurationS)&&(identical(other.originalDistanceM, _this.originalDistanceM) || other.originalDistanceM == _this.originalDistanceM)&&(identical(other.currentLeg, _this.currentLeg) || other.currentLeg == _this.currentLeg)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&const DeepCollectionEquality().equals(other.stops, _this.stops)&&const DeepCollectionEquality().equals(other.legs, _this.legs)&&const DeepCollectionEquality().equals(other.unassigned, _this.unassigned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteDetail;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.status,_this.timezone,_this.departureAt,_this.start,_this.startAddress,_this.endMode,_this.end,_this.endAddress,_this.totalDistanceM,_this.totalDurationS,_this.originalDistanceM,_this.currentLeg,_this.startedAt,_this.finishedAt,const DeepCollectionEquality().hash(_this.stops),const DeepCollectionEquality().hash(_this.legs),const DeepCollectionEquality().hash(_this.unassigned)]);
}

@override
String toString() {
  final _this = this as RouteDetail;
  return 'RouteDetail(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, timezone: ${_this.timezone}, departureAt: ${_this.departureAt}, start: ${_this.start}, startAddress: ${_this.startAddress}, endMode: ${_this.endMode}, end: ${_this.end}, endAddress: ${_this.endAddress}, totalDistanceM: ${_this.totalDistanceM}, totalDurationS: ${_this.totalDurationS}, originalDistanceM: ${_this.originalDistanceM}, currentLeg: ${_this.currentLeg}, startedAt: ${_this.startedAt}, finishedAt: ${_this.finishedAt}, stops: ${_this.stops}, legs: ${_this.legs}, unassigned: ${_this.unassigned})';
}


}

/// @nodoc
abstract mixin class $RouteDetailCopyWith<$Res>  {
  factory $RouteDetailCopyWith(RouteDetail value, $Res Function(RouteDetail) _then) = _$RouteDetailCopyWithImpl;
@useResult
$Res call({
 String id, String name, String status, String? timezone, String? departureAt, LonLat? start, String? startAddress, String endMode, LonLat? end, String? endAddress, int? totalDistanceM, int? totalDurationS, int? originalDistanceM, int currentLeg, String? startedAt, String? finishedAt, List<Stop> stops, List<Leg> legs, List<Unassigned> unassigned
});


$LonLatCopyWith<$Res>? get start;$LonLatCopyWith<$Res>? get end;

}
/// @nodoc
class _$RouteDetailCopyWithImpl<$Res>
    implements $RouteDetailCopyWith<$Res> {
  _$RouteDetailCopyWithImpl(this._self, this._then);

  final RouteDetail _self;
  final $Res Function(RouteDetail) _then;

/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? timezone = freezed,Object? departureAt = freezed,Object? start = freezed,Object? startAddress = freezed,Object? endMode = null,Object? end = freezed,Object? endAddress = freezed,Object? totalDistanceM = freezed,Object? totalDurationS = freezed,Object? originalDistanceM = freezed,Object? currentLeg = null,Object? startedAt = freezed,Object? finishedAt = freezed,Object? stops = null,Object? legs = null,Object? unassigned = null,}) {
  return _then(RouteDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,departureAt: freezed == departureAt ? _self.departureAt : departureAt // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as LonLat?,startAddress: freezed == startAddress ? _self.startAddress : startAddress // ignore: cast_nullable_to_non_nullable
as String?,endMode: null == endMode ? _self.endMode : endMode // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as LonLat?,endAddress: freezed == endAddress ? _self.endAddress : endAddress // ignore: cast_nullable_to_non_nullable
as String?,totalDistanceM: freezed == totalDistanceM ? _self.totalDistanceM : totalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,totalDurationS: freezed == totalDurationS ? _self.totalDurationS : totalDurationS // ignore: cast_nullable_to_non_nullable
as int?,originalDistanceM: freezed == originalDistanceM ? _self.originalDistanceM : originalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,currentLeg: null == currentLeg ? _self.currentLeg : currentLeg // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as String?,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as List<Stop>,legs: null == legs ? _self.legs : legs // ignore: cast_nullable_to_non_nullable
as List<Leg>,unassigned: null == unassigned ? _self.unassigned : unassigned // ignore: cast_nullable_to_non_nullable
as List<Unassigned>,
  ));
}
/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get start {
    if (_self.start == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.start!, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get end {
    if (_self.end == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.end!, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// Adds pattern-matching-related methods to [RouteDetail].
extension RouteDetailPatterns on RouteDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteDetail value)  $default,){
final _that = this;
switch (_that) {
case _RouteDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteDetail value)?  $default,){
final _that = this;
switch (_that) {
case _RouteDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String status,  String? timezone,  String? departureAt,  LonLat? start,  String? startAddress,  String endMode,  LonLat? end,  String? endAddress,  int? totalDistanceM,  int? totalDurationS,  int? originalDistanceM,  int currentLeg,  String? startedAt,  String? finishedAt,  List<Stop> stops,  List<Leg> legs,  List<Unassigned> unassigned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteDetail() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.timezone,_that.departureAt,_that.start,_that.startAddress,_that.endMode,_that.end,_that.endAddress,_that.totalDistanceM,_that.totalDurationS,_that.originalDistanceM,_that.currentLeg,_that.startedAt,_that.finishedAt,_that.stops,_that.legs,_that.unassigned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String status,  String? timezone,  String? departureAt,  LonLat? start,  String? startAddress,  String endMode,  LonLat? end,  String? endAddress,  int? totalDistanceM,  int? totalDurationS,  int? originalDistanceM,  int currentLeg,  String? startedAt,  String? finishedAt,  List<Stop> stops,  List<Leg> legs,  List<Unassigned> unassigned)  $default,) {final _that = this;
switch (_that) {
case _RouteDetail():
return $default(_that.id,_that.name,_that.status,_that.timezone,_that.departureAt,_that.start,_that.startAddress,_that.endMode,_that.end,_that.endAddress,_that.totalDistanceM,_that.totalDurationS,_that.originalDistanceM,_that.currentLeg,_that.startedAt,_that.finishedAt,_that.stops,_that.legs,_that.unassigned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String status,  String? timezone,  String? departureAt,  LonLat? start,  String? startAddress,  String endMode,  LonLat? end,  String? endAddress,  int? totalDistanceM,  int? totalDurationS,  int? originalDistanceM,  int currentLeg,  String? startedAt,  String? finishedAt,  List<Stop> stops,  List<Leg> legs,  List<Unassigned> unassigned)?  $default,) {final _that = this;
switch (_that) {
case _RouteDetail() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.timezone,_that.departureAt,_that.start,_that.startAddress,_that.endMode,_that.end,_that.endAddress,_that.totalDistanceM,_that.totalDurationS,_that.originalDistanceM,_that.currentLeg,_that.startedAt,_that.finishedAt,_that.stops,_that.legs,_that.unassigned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteDetail extends RouteDetail {
  const _RouteDetail({required this.id, required this.name, required this.status, this.timezone, this.departureAt, this.start, this.startAddress, this.endMode = 'none', this.end, this.endAddress, this.totalDistanceM, this.totalDurationS, this.originalDistanceM, this.currentLeg = 0, this.startedAt, this.finishedAt,  List<Stop> stops = const [],  List<Leg> legs = const [],  List<Unassigned> unassigned = const []}): _stops = stops,_legs = legs,_unassigned = unassigned,super._();
  factory _RouteDetail.fromJson(Map<String, dynamic> json) => _$RouteDetailFromJson(json);

@override final  String id;
@override final  String name;
@override final  String status;
@override final  String? timezone;
@override final  String? departureAt;
@override final  LonLat? start;
@override final  String? startAddress;
@override@JsonKey() final  String endMode;
@override final  LonLat? end;
@override final  String? endAddress;
@override final  int? totalDistanceM;
@override final  int? totalDurationS;
@override final  int? originalDistanceM;
@override@JsonKey() final  int currentLeg;
@override final  String? startedAt;
@override final  String? finishedAt;
 final  List<Stop> _stops;
@override@JsonKey() List<Stop> get stops {
  if (_stops is EqualUnmodifiableListView) return _stops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stops);
}

 final  List<Leg> _legs;
@override@JsonKey() List<Leg> get legs {
  if (_legs is EqualUnmodifiableListView) return _legs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_legs);
}

 final  List<Unassigned> _unassigned;
@override@JsonKey() List<Unassigned> get unassigned {
  if (_unassigned is EqualUnmodifiableListView) return _unassigned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unassigned);
}


/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteDetailCopyWith<_RouteDetail> get copyWith => __$RouteDetailCopyWithImpl<_RouteDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.departureAt, departureAt) || other.departureAt == departureAt)&&(identical(other.start, start) || other.start == start)&&(identical(other.startAddress, startAddress) || other.startAddress == startAddress)&&(identical(other.endMode, endMode) || other.endMode == endMode)&&(identical(other.end, end) || other.end == end)&&(identical(other.endAddress, endAddress) || other.endAddress == endAddress)&&(identical(other.totalDistanceM, totalDistanceM) || other.totalDistanceM == totalDistanceM)&&(identical(other.totalDurationS, totalDurationS) || other.totalDurationS == totalDurationS)&&(identical(other.originalDistanceM, originalDistanceM) || other.originalDistanceM == originalDistanceM)&&(identical(other.currentLeg, currentLeg) || other.currentLeg == currentLeg)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&const DeepCollectionEquality().equals(other.stops, _stops)&&const DeepCollectionEquality().equals(other.legs, _legs)&&const DeepCollectionEquality().equals(other.unassigned, _unassigned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,status,timezone,departureAt,start,startAddress,endMode,end,endAddress,totalDistanceM,totalDurationS,originalDistanceM,currentLeg,startedAt,finishedAt,const DeepCollectionEquality().hash(_stops),const DeepCollectionEquality().hash(_legs),const DeepCollectionEquality().hash(_unassigned)]);
}

@override
String toString() {
    return 'RouteDetail(id: $id, name: $name, status: $status, timezone: $timezone, departureAt: $departureAt, start: $start, startAddress: $startAddress, endMode: $endMode, end: $end, endAddress: $endAddress, totalDistanceM: $totalDistanceM, totalDurationS: $totalDurationS, originalDistanceM: $originalDistanceM, currentLeg: $currentLeg, startedAt: $startedAt, finishedAt: $finishedAt, stops: $stops, legs: $legs, unassigned: $unassigned)';
}


}

/// @nodoc
abstract mixin class _$RouteDetailCopyWith<$Res> implements $RouteDetailCopyWith<$Res> {
  factory _$RouteDetailCopyWith(_RouteDetail value, $Res Function(_RouteDetail) _then) = __$RouteDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String status, String? timezone, String? departureAt, LonLat? start, String? startAddress, String endMode, LonLat? end, String? endAddress, int? totalDistanceM, int? totalDurationS, int? originalDistanceM, int currentLeg, String? startedAt, String? finishedAt, List<Stop> stops, List<Leg> legs, List<Unassigned> unassigned
});


@override $LonLatCopyWith<$Res>? get start;@override $LonLatCopyWith<$Res>? get end;

}
/// @nodoc
class __$RouteDetailCopyWithImpl<$Res>
    implements _$RouteDetailCopyWith<$Res> {
  __$RouteDetailCopyWithImpl(this._self, this._then);

  final _RouteDetail _self;
  final $Res Function(_RouteDetail) _then;

/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? timezone = freezed,Object? departureAt = freezed,Object? start = freezed,Object? startAddress = freezed,Object? endMode = null,Object? end = freezed,Object? endAddress = freezed,Object? totalDistanceM = freezed,Object? totalDurationS = freezed,Object? originalDistanceM = freezed,Object? currentLeg = null,Object? startedAt = freezed,Object? finishedAt = freezed,Object? stops = null,Object? legs = null,Object? unassigned = null,}) {
  return _then(_RouteDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,departureAt: freezed == departureAt ? _self.departureAt : departureAt // ignore: cast_nullable_to_non_nullable
as String?,start: freezed == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as LonLat?,startAddress: freezed == startAddress ? _self.startAddress : startAddress // ignore: cast_nullable_to_non_nullable
as String?,endMode: null == endMode ? _self.endMode : endMode // ignore: cast_nullable_to_non_nullable
as String,end: freezed == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as LonLat?,endAddress: freezed == endAddress ? _self.endAddress : endAddress // ignore: cast_nullable_to_non_nullable
as String?,totalDistanceM: freezed == totalDistanceM ? _self.totalDistanceM : totalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,totalDurationS: freezed == totalDurationS ? _self.totalDurationS : totalDurationS // ignore: cast_nullable_to_non_nullable
as int?,originalDistanceM: freezed == originalDistanceM ? _self.originalDistanceM : originalDistanceM // ignore: cast_nullable_to_non_nullable
as int?,currentLeg: null == currentLeg ? _self.currentLeg : currentLeg // ignore: cast_nullable_to_non_nullable
as int,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as String?,stops: null == stops ? _self._stops : stops // ignore: cast_nullable_to_non_nullable
as List<Stop>,legs: null == legs ? _self._legs : legs // ignore: cast_nullable_to_non_nullable
as List<Leg>,unassigned: null == unassigned ? _self._unassigned : unassigned // ignore: cast_nullable_to_non_nullable
as List<Unassigned>,
  ));
}

/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get start {
    if (_self.start == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.start!, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of RouteDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LonLatCopyWith<$Res>? get end {
    if (_self.end == null) {
    return null;
  }

  return $LonLatCopyWith<$Res>(_self.end!, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// @nodoc
mixin _$AddSummary {

 int get entries; int get stops; int get grouped;
/// Create a copy of AddSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddSummaryCopyWith<AddSummary> get copyWith => _$AddSummaryCopyWithImpl<AddSummary>(this as AddSummary, _$identity);

  /// Serializes this AddSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddSummary&&(identical(other.entries, _this.entries) || other.entries == _this.entries)&&(identical(other.stops, _this.stops) || other.stops == _this.stops)&&(identical(other.grouped, _this.grouped) || other.grouped == _this.grouped));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddSummary;
  return Object.hash(runtimeType,_this.entries,_this.stops,_this.grouped);
}

@override
String toString() {
  final _this = this as AddSummary;
  return 'AddSummary(entries: ${_this.entries}, stops: ${_this.stops}, grouped: ${_this.grouped})';
}


}

/// @nodoc
abstract mixin class $AddSummaryCopyWith<$Res>  {
  factory $AddSummaryCopyWith(AddSummary value, $Res Function(AddSummary) _then) = _$AddSummaryCopyWithImpl;
@useResult
$Res call({
 int entries, int stops, int grouped
});




}
/// @nodoc
class _$AddSummaryCopyWithImpl<$Res>
    implements $AddSummaryCopyWith<$Res> {
  _$AddSummaryCopyWithImpl(this._self, this._then);

  final AddSummary _self;
  final $Res Function(AddSummary) _then;

/// Create a copy of AddSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? stops = null,Object? grouped = null,}) {
  return _then(AddSummary(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as int,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as int,grouped: null == grouped ? _self.grouped : grouped // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AddSummary].
extension AddSummaryPatterns on AddSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddSummary value)  $default,){
final _that = this;
switch (_that) {
case _AddSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddSummary value)?  $default,){
final _that = this;
switch (_that) {
case _AddSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int entries,  int stops,  int grouped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddSummary() when $default != null:
return $default(_that.entries,_that.stops,_that.grouped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int entries,  int stops,  int grouped)  $default,) {final _that = this;
switch (_that) {
case _AddSummary():
return $default(_that.entries,_that.stops,_that.grouped);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int entries,  int stops,  int grouped)?  $default,) {final _that = this;
switch (_that) {
case _AddSummary() when $default != null:
return $default(_that.entries,_that.stops,_that.grouped);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddSummary implements AddSummary {
  const _AddSummary({required this.entries, required this.stops, required this.grouped});
  factory _AddSummary.fromJson(Map<String, dynamic> json) => _$AddSummaryFromJson(json);

@override final  int entries;
@override final  int stops;
@override final  int grouped;

/// Create a copy of AddSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddSummaryCopyWith<_AddSummary> get copyWith => __$AddSummaryCopyWithImpl<_AddSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddSummary&&(identical(other.entries, entries) || other.entries == entries)&&(identical(other.stops, stops) || other.stops == stops)&&(identical(other.grouped, grouped) || other.grouped == grouped));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,entries,stops,grouped);
}

@override
String toString() {
    return 'AddSummary(entries: $entries, stops: $stops, grouped: $grouped)';
}


}

/// @nodoc
abstract mixin class _$AddSummaryCopyWith<$Res> implements $AddSummaryCopyWith<$Res> {
  factory _$AddSummaryCopyWith(_AddSummary value, $Res Function(_AddSummary) _then) = __$AddSummaryCopyWithImpl;
@override @useResult
$Res call({
 int entries, int stops, int grouped
});




}
/// @nodoc
class __$AddSummaryCopyWithImpl<$Res>
    implements _$AddSummaryCopyWith<$Res> {
  __$AddSummaryCopyWithImpl(this._self, this._then);

  final _AddSummary _self;
  final $Res Function(_AddSummary) _then;

/// Create a copy of AddSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? stops = null,Object? grouped = null,}) {
  return _then(_AddSummary(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as int,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as int,grouped: null == grouped ? _self.grouped : grouped // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
