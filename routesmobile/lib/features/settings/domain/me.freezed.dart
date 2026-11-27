// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'me.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Prefs {

 String get units; String? get navApp; int get serviceTimeS; bool get proofOnDelivery;
/// Create a copy of Prefs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrefsCopyWith<Prefs> get copyWith => _$PrefsCopyWithImpl<Prefs>(this as Prefs, _$identity);

  /// Serializes this Prefs to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Prefs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Prefs&&(identical(other.units, _this.units) || other.units == _this.units)&&(identical(other.navApp, _this.navApp) || other.navApp == _this.navApp)&&(identical(other.serviceTimeS, _this.serviceTimeS) || other.serviceTimeS == _this.serviceTimeS)&&(identical(other.proofOnDelivery, _this.proofOnDelivery) || other.proofOnDelivery == _this.proofOnDelivery));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Prefs;
  return Object.hash(runtimeType,_this.units,_this.navApp,_this.serviceTimeS,_this.proofOnDelivery);
}

@override
String toString() {
  final _this = this as Prefs;
  return 'Prefs(units: ${_this.units}, navApp: ${_this.navApp}, serviceTimeS: ${_this.serviceTimeS}, proofOnDelivery: ${_this.proofOnDelivery})';
}


}

/// @nodoc
abstract mixin class $PrefsCopyWith<$Res>  {
  factory $PrefsCopyWith(Prefs value, $Res Function(Prefs) _then) = _$PrefsCopyWithImpl;
@useResult
$Res call({
 String units, String? navApp, int serviceTimeS, bool proofOnDelivery
});




}
/// @nodoc
class _$PrefsCopyWithImpl<$Res>
    implements $PrefsCopyWith<$Res> {
  _$PrefsCopyWithImpl(this._self, this._then);

  final Prefs _self;
  final $Res Function(Prefs) _then;

/// Create a copy of Prefs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? units = null,Object? navApp = freezed,Object? serviceTimeS = null,Object? proofOnDelivery = null,}) {
  return _then(Prefs(
units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String,navApp: freezed == navApp ? _self.navApp : navApp // ignore: cast_nullable_to_non_nullable
as String?,serviceTimeS: null == serviceTimeS ? _self.serviceTimeS : serviceTimeS // ignore: cast_nullable_to_non_nullable
as int,proofOnDelivery: null == proofOnDelivery ? _self.proofOnDelivery : proofOnDelivery // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Prefs].
extension PrefsPatterns on Prefs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Prefs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Prefs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Prefs value)  $default,){
final _that = this;
switch (_that) {
case _Prefs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Prefs value)?  $default,){
final _that = this;
switch (_that) {
case _Prefs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String units,  String? navApp,  int serviceTimeS,  bool proofOnDelivery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Prefs() when $default != null:
return $default(_that.units,_that.navApp,_that.serviceTimeS,_that.proofOnDelivery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String units,  String? navApp,  int serviceTimeS,  bool proofOnDelivery)  $default,) {final _that = this;
switch (_that) {
case _Prefs():
return $default(_that.units,_that.navApp,_that.serviceTimeS,_that.proofOnDelivery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String units,  String? navApp,  int serviceTimeS,  bool proofOnDelivery)?  $default,) {final _that = this;
switch (_that) {
case _Prefs() when $default != null:
return $default(_that.units,_that.navApp,_that.serviceTimeS,_that.proofOnDelivery);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Prefs implements Prefs {
  const _Prefs({this.units = 'km', this.navApp, this.serviceTimeS = 120, this.proofOnDelivery = true});
  factory _Prefs.fromJson(Map<String, dynamic> json) => _$PrefsFromJson(json);

@override@JsonKey() final  String units;
@override final  String? navApp;
@override@JsonKey() final  int serviceTimeS;
@override@JsonKey() final  bool proofOnDelivery;

/// Create a copy of Prefs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrefsCopyWith<_Prefs> get copyWith => __$PrefsCopyWithImpl<_Prefs>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrefsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Prefs&&(identical(other.units, units) || other.units == units)&&(identical(other.navApp, navApp) || other.navApp == navApp)&&(identical(other.serviceTimeS, serviceTimeS) || other.serviceTimeS == serviceTimeS)&&(identical(other.proofOnDelivery, proofOnDelivery) || other.proofOnDelivery == proofOnDelivery));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,units,navApp,serviceTimeS,proofOnDelivery);
}

@override
String toString() {
    return 'Prefs(units: $units, navApp: $navApp, serviceTimeS: $serviceTimeS, proofOnDelivery: $proofOnDelivery)';
}


}

/// @nodoc
abstract mixin class _$PrefsCopyWith<$Res> implements $PrefsCopyWith<$Res> {
  factory _$PrefsCopyWith(_Prefs value, $Res Function(_Prefs) _then) = __$PrefsCopyWithImpl;
@override @useResult
$Res call({
 String units, String? navApp, int serviceTimeS, bool proofOnDelivery
});




}
/// @nodoc
class __$PrefsCopyWithImpl<$Res>
    implements _$PrefsCopyWith<$Res> {
  __$PrefsCopyWithImpl(this._self, this._then);

  final _Prefs _self;
  final $Res Function(_Prefs) _then;

/// Create a copy of Prefs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? units = null,Object? navApp = freezed,Object? serviceTimeS = null,Object? proofOnDelivery = null,}) {
  return _then(_Prefs(
units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as String,navApp: freezed == navApp ? _self.navApp : navApp // ignore: cast_nullable_to_non_nullable
as String?,serviceTimeS: null == serviceTimeS ? _self.serviceTimeS : serviceTimeS // ignore: cast_nullable_to_non_nullable
as int,proofOnDelivery: null == proofOnDelivery ? _self.proofOnDelivery : proofOnDelivery // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Plan {

 bool get pro; String? get proUntil; String? get proStatus; int get maxStops; int get optimizationsPerDay; int get optimizationsToday;
/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanCopyWith<Plan> get copyWith => _$PlanCopyWithImpl<Plan>(this as Plan, _$identity);

  /// Serializes this Plan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Plan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Plan&&(identical(other.pro, _this.pro) || other.pro == _this.pro)&&(identical(other.proUntil, _this.proUntil) || other.proUntil == _this.proUntil)&&(identical(other.proStatus, _this.proStatus) || other.proStatus == _this.proStatus)&&(identical(other.maxStops, _this.maxStops) || other.maxStops == _this.maxStops)&&(identical(other.optimizationsPerDay, _this.optimizationsPerDay) || other.optimizationsPerDay == _this.optimizationsPerDay)&&(identical(other.optimizationsToday, _this.optimizationsToday) || other.optimizationsToday == _this.optimizationsToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Plan;
  return Object.hash(runtimeType,_this.pro,_this.proUntil,_this.proStatus,_this.maxStops,_this.optimizationsPerDay,_this.optimizationsToday);
}

@override
String toString() {
  final _this = this as Plan;
  return 'Plan(pro: ${_this.pro}, proUntil: ${_this.proUntil}, proStatus: ${_this.proStatus}, maxStops: ${_this.maxStops}, optimizationsPerDay: ${_this.optimizationsPerDay}, optimizationsToday: ${_this.optimizationsToday})';
}


}

/// @nodoc
abstract mixin class $PlanCopyWith<$Res>  {
  factory $PlanCopyWith(Plan value, $Res Function(Plan) _then) = _$PlanCopyWithImpl;
@useResult
$Res call({
 bool pro, String? proUntil, String? proStatus, int maxStops, int optimizationsPerDay, int optimizationsToday
});




}
/// @nodoc
class _$PlanCopyWithImpl<$Res>
    implements $PlanCopyWith<$Res> {
  _$PlanCopyWithImpl(this._self, this._then);

  final Plan _self;
  final $Res Function(Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pro = null,Object? proUntil = freezed,Object? proStatus = freezed,Object? maxStops = null,Object? optimizationsPerDay = null,Object? optimizationsToday = null,}) {
  return _then(Plan(
pro: null == pro ? _self.pro : pro // ignore: cast_nullable_to_non_nullable
as bool,proUntil: freezed == proUntil ? _self.proUntil : proUntil // ignore: cast_nullable_to_non_nullable
as String?,proStatus: freezed == proStatus ? _self.proStatus : proStatus // ignore: cast_nullable_to_non_nullable
as String?,maxStops: null == maxStops ? _self.maxStops : maxStops // ignore: cast_nullable_to_non_nullable
as int,optimizationsPerDay: null == optimizationsPerDay ? _self.optimizationsPerDay : optimizationsPerDay // ignore: cast_nullable_to_non_nullable
as int,optimizationsToday: null == optimizationsToday ? _self.optimizationsToday : optimizationsToday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Plan].
extension PlanPatterns on Plan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Plan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Plan value)  $default,){
final _that = this;
switch (_that) {
case _Plan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Plan value)?  $default,){
final _that = this;
switch (_that) {
case _Plan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool pro,  String? proUntil,  String? proStatus,  int maxStops,  int optimizationsPerDay,  int optimizationsToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.pro,_that.proUntil,_that.proStatus,_that.maxStops,_that.optimizationsPerDay,_that.optimizationsToday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool pro,  String? proUntil,  String? proStatus,  int maxStops,  int optimizationsPerDay,  int optimizationsToday)  $default,) {final _that = this;
switch (_that) {
case _Plan():
return $default(_that.pro,_that.proUntil,_that.proStatus,_that.maxStops,_that.optimizationsPerDay,_that.optimizationsToday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool pro,  String? proUntil,  String? proStatus,  int maxStops,  int optimizationsPerDay,  int optimizationsToday)?  $default,) {final _that = this;
switch (_that) {
case _Plan() when $default != null:
return $default(_that.pro,_that.proUntil,_that.proStatus,_that.maxStops,_that.optimizationsPerDay,_that.optimizationsToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Plan extends Plan {
  const _Plan({this.pro = false, this.proUntil, this.proStatus, this.maxStops = 15, this.optimizationsPerDay = 1, this.optimizationsToday = 0}): super._();
  factory _Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);

@override@JsonKey() final  bool pro;
@override final  String? proUntil;
@override final  String? proStatus;
@override@JsonKey() final  int maxStops;
@override@JsonKey() final  int optimizationsPerDay;
@override@JsonKey() final  int optimizationsToday;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanCopyWith<_Plan> get copyWith => __$PlanCopyWithImpl<_Plan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Plan&&(identical(other.pro, pro) || other.pro == pro)&&(identical(other.proUntil, proUntil) || other.proUntil == proUntil)&&(identical(other.proStatus, proStatus) || other.proStatus == proStatus)&&(identical(other.maxStops, maxStops) || other.maxStops == maxStops)&&(identical(other.optimizationsPerDay, optimizationsPerDay) || other.optimizationsPerDay == optimizationsPerDay)&&(identical(other.optimizationsToday, optimizationsToday) || other.optimizationsToday == optimizationsToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pro,proUntil,proStatus,maxStops,optimizationsPerDay,optimizationsToday);
}

@override
String toString() {
    return 'Plan(pro: $pro, proUntil: $proUntil, proStatus: $proStatus, maxStops: $maxStops, optimizationsPerDay: $optimizationsPerDay, optimizationsToday: $optimizationsToday)';
}


}

/// @nodoc
abstract mixin class _$PlanCopyWith<$Res> implements $PlanCopyWith<$Res> {
  factory _$PlanCopyWith(_Plan value, $Res Function(_Plan) _then) = __$PlanCopyWithImpl;
@override @useResult
$Res call({
 bool pro, String? proUntil, String? proStatus, int maxStops, int optimizationsPerDay, int optimizationsToday
});




}
/// @nodoc
class __$PlanCopyWithImpl<$Res>
    implements _$PlanCopyWith<$Res> {
  __$PlanCopyWithImpl(this._self, this._then);

  final _Plan _self;
  final $Res Function(_Plan) _then;

/// Create a copy of Plan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pro = null,Object? proUntil = freezed,Object? proStatus = freezed,Object? maxStops = null,Object? optimizationsPerDay = null,Object? optimizationsToday = null,}) {
  return _then(_Plan(
pro: null == pro ? _self.pro : pro // ignore: cast_nullable_to_non_nullable
as bool,proUntil: freezed == proUntil ? _self.proUntil : proUntil // ignore: cast_nullable_to_non_nullable
as String?,proStatus: freezed == proStatus ? _self.proStatus : proStatus // ignore: cast_nullable_to_non_nullable
as String?,maxStops: null == maxStops ? _self.maxStops : maxStops // ignore: cast_nullable_to_non_nullable
as int,optimizationsPerDay: null == optimizationsPerDay ? _self.optimizationsPerDay : optimizationsPerDay // ignore: cast_nullable_to_non_nullable
as int,optimizationsToday: null == optimizationsToday ? _self.optimizationsToday : optimizationsToday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Me {

 String get id; String? get email; String? get displayName; String get locale; String? get country; Prefs get prefs; Plan? get plan;
/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeCopyWith<Me> get copyWith => _$MeCopyWithImpl<Me>(this as Me, _$identity);

  /// Serializes this Me to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Me;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Me&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.prefs, _this.prefs) || other.prefs == _this.prefs)&&(identical(other.plan, _this.plan) || other.plan == _this.plan));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Me;
  return Object.hash(runtimeType,_this.id,_this.email,_this.displayName,_this.locale,_this.country,_this.prefs,_this.plan);
}

@override
String toString() {
  final _this = this as Me;
  return 'Me(id: ${_this.id}, email: ${_this.email}, displayName: ${_this.displayName}, locale: ${_this.locale}, country: ${_this.country}, prefs: ${_this.prefs}, plan: ${_this.plan})';
}


}

/// @nodoc
abstract mixin class $MeCopyWith<$Res>  {
  factory $MeCopyWith(Me value, $Res Function(Me) _then) = _$MeCopyWithImpl;
@useResult
$Res call({
 String id, String? email, String? displayName, String locale, String? country, Prefs prefs, Plan? plan
});


$PrefsCopyWith<$Res> get prefs;$PlanCopyWith<$Res>? get plan;

}
/// @nodoc
class _$MeCopyWithImpl<$Res>
    implements $MeCopyWith<$Res> {
  _$MeCopyWithImpl(this._self, this._then);

  final Me _self;
  final $Res Function(Me) _then;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? email = freezed,Object? displayName = freezed,Object? locale = null,Object? country = freezed,Object? prefs = null,Object? plan = freezed,}) {
  return _then(Me(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,prefs: null == prefs ? _self.prefs : prefs // ignore: cast_nullable_to_non_nullable
as Prefs,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as Plan?,
  ));
}
/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrefsCopyWith<$Res> get prefs {
  
  return $PrefsCopyWith<$Res>(_self.prefs, (value) {
    return _then(_self.copyWith(prefs: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}


/// Adds pattern-matching-related methods to [Me].
extension MePatterns on Me {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Me value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Me() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Me value)  $default,){
final _that = this;
switch (_that) {
case _Me():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Me value)?  $default,){
final _that = this;
switch (_that) {
case _Me() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? email,  String? displayName,  String locale,  String? country,  Prefs prefs,  Plan? plan)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Me() when $default != null:
return $default(_that.id,_that.email,_that.displayName,_that.locale,_that.country,_that.prefs,_that.plan);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? email,  String? displayName,  String locale,  String? country,  Prefs prefs,  Plan? plan)  $default,) {final _that = this;
switch (_that) {
case _Me():
return $default(_that.id,_that.email,_that.displayName,_that.locale,_that.country,_that.prefs,_that.plan);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? email,  String? displayName,  String locale,  String? country,  Prefs prefs,  Plan? plan)?  $default,) {final _that = this;
switch (_that) {
case _Me() when $default != null:
return $default(_that.id,_that.email,_that.displayName,_that.locale,_that.country,_that.prefs,_that.plan);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Me implements Me {
  const _Me({required this.id, this.email, this.displayName, required this.locale, this.country, this.prefs = const Prefs(), this.plan});
  factory _Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);

@override final  String id;
@override final  String? email;
@override final  String? displayName;
@override final  String locale;
@override final  String? country;
@override@JsonKey() final  Prefs prefs;
@override final  Plan? plan;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeCopyWith<_Me> get copyWith => __$MeCopyWithImpl<_Me>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Me&&(identical(other.id, id) || other.id == id)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.country, country) || other.country == country)&&(identical(other.prefs, prefs) || other.prefs == prefs)&&(identical(other.plan, plan) || other.plan == plan));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,email,displayName,locale,country,prefs,plan);
}

@override
String toString() {
    return 'Me(id: $id, email: $email, displayName: $displayName, locale: $locale, country: $country, prefs: $prefs, plan: $plan)';
}


}

/// @nodoc
abstract mixin class _$MeCopyWith<$Res> implements $MeCopyWith<$Res> {
  factory _$MeCopyWith(_Me value, $Res Function(_Me) _then) = __$MeCopyWithImpl;
@override @useResult
$Res call({
 String id, String? email, String? displayName, String locale, String? country, Prefs prefs, Plan? plan
});


@override $PrefsCopyWith<$Res> get prefs;@override $PlanCopyWith<$Res>? get plan;

}
/// @nodoc
class __$MeCopyWithImpl<$Res>
    implements _$MeCopyWith<$Res> {
  __$MeCopyWithImpl(this._self, this._then);

  final _Me _self;
  final $Res Function(_Me) _then;

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? email = freezed,Object? displayName = freezed,Object? locale = null,Object? country = freezed,Object? prefs = null,Object? plan = freezed,}) {
  return _then(_Me(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,prefs: null == prefs ? _self.prefs : prefs // ignore: cast_nullable_to_non_nullable
as Prefs,plan: freezed == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as Plan?,
  ));
}

/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PrefsCopyWith<$Res> get prefs {
  
  return $PrefsCopyWith<$Res>(_self.prefs, (value) {
    return _then(_self.copyWith(prefs: value));
  });
}/// Create a copy of Me
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlanCopyWith<$Res>? get plan {
    if (_self.plan == null) {
    return null;
  }

  return $PlanCopyWith<$Res>(_self.plan!, (value) {
    return _then(_self.copyWith(plan: value));
  });
}
}

// dart format on
