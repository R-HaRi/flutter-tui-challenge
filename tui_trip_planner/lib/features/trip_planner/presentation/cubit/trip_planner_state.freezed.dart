// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_planner_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TripPlannerData {

 List<FlightConnection> get connections; List<City> get cities; List<String> get availableCities; String? get departure; String? get destination;
/// Create a copy of TripPlannerData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<TripPlannerData> get copyWith => _$TripPlannerDataCopyWithImpl<TripPlannerData>(this as TripPlannerData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TripPlannerData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerData&&const DeepCollectionEquality().equals(other.connections, _this.connections)&&const DeepCollectionEquality().equals(other.cities, _this.cities)&&const DeepCollectionEquality().equals(other.availableCities, _this.availableCities)&&(identical(other.departure, _this.departure) || other.departure == _this.departure)&&(identical(other.destination, _this.destination) || other.destination == _this.destination));
}


@override
int get hashCode {
  final _this = this as TripPlannerData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.connections),const DeepCollectionEquality().hash(_this.cities),const DeepCollectionEquality().hash(_this.availableCities),_this.departure,_this.destination);
}

@override
String toString() {
  final _this = this as TripPlannerData;
  return 'TripPlannerData(connections: ${_this.connections}, cities: ${_this.cities}, availableCities: ${_this.availableCities}, departure: ${_this.departure}, destination: ${_this.destination})';
}


}

/// @nodoc
abstract mixin class $TripPlannerDataCopyWith<$Res>  {
  factory $TripPlannerDataCopyWith(TripPlannerData value, $Res Function(TripPlannerData) _then) = _$TripPlannerDataCopyWithImpl;
@useResult
$Res call({
 List<FlightConnection> connections, List<City> cities, List<String> availableCities, String? departure, String? destination
});




}
/// @nodoc
class _$TripPlannerDataCopyWithImpl<$Res>
    implements $TripPlannerDataCopyWith<$Res> {
  _$TripPlannerDataCopyWithImpl(this._self, this._then);

  final TripPlannerData _self;
  final $Res Function(TripPlannerData) _then;

/// Create a copy of TripPlannerData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? connections = null,Object? cities = null,Object? availableCities = null,Object? departure = freezed,Object? destination = freezed,}) {
  return _then(TripPlannerData(
connections: null == connections ? _self.connections : connections // ignore: cast_nullable_to_non_nullable
as List<FlightConnection>,cities: null == cities ? _self.cities : cities // ignore: cast_nullable_to_non_nullable
as List<City>,availableCities: null == availableCities ? _self.availableCities : availableCities // ignore: cast_nullable_to_non_nullable
as List<String>,departure: freezed == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as String?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TripPlannerData].
extension TripPlannerDataPatterns on TripPlannerData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripPlannerData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripPlannerData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripPlannerData value)  $default,){
final _that = this;
switch (_that) {
case _TripPlannerData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripPlannerData value)?  $default,){
final _that = this;
switch (_that) {
case _TripPlannerData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FlightConnection> connections,  List<City> cities,  List<String> availableCities,  String? departure,  String? destination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripPlannerData() when $default != null:
return $default(_that.connections,_that.cities,_that.availableCities,_that.departure,_that.destination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FlightConnection> connections,  List<City> cities,  List<String> availableCities,  String? departure,  String? destination)  $default,) {final _that = this;
switch (_that) {
case _TripPlannerData():
return $default(_that.connections,_that.cities,_that.availableCities,_that.departure,_that.destination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FlightConnection> connections,  List<City> cities,  List<String> availableCities,  String? departure,  String? destination)?  $default,) {final _that = this;
switch (_that) {
case _TripPlannerData() when $default != null:
return $default(_that.connections,_that.cities,_that.availableCities,_that.departure,_that.destination);case _:
  return null;

}
}

}

/// @nodoc


class _TripPlannerData implements TripPlannerData {
  const _TripPlannerData({ List<FlightConnection> connections = const <FlightConnection>[],  List<City> cities = const <City>[],  List<String> availableCities = const <String>[], this.departure, this.destination}): _connections = connections,_cities = cities,_availableCities = availableCities;
  

 final  List<FlightConnection> _connections;
@override@JsonKey() List<FlightConnection> get connections {
  if (_connections is EqualUnmodifiableListView) return _connections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_connections);
}

 final  List<City> _cities;
@override@JsonKey() List<City> get cities {
  if (_cities is EqualUnmodifiableListView) return _cities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cities);
}

 final  List<String> _availableCities;
@override@JsonKey() List<String> get availableCities {
  if (_availableCities is EqualUnmodifiableListView) return _availableCities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_availableCities);
}

@override final  String? departure;
@override final  String? destination;

/// Create a copy of TripPlannerData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripPlannerDataCopyWith<_TripPlannerData> get copyWith => __$TripPlannerDataCopyWithImpl<_TripPlannerData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripPlannerData&&const DeepCollectionEquality().equals(other.connections, _connections)&&const DeepCollectionEquality().equals(other.cities, _cities)&&const DeepCollectionEquality().equals(other.availableCities, _availableCities)&&(identical(other.departure, departure) || other.departure == departure)&&(identical(other.destination, destination) || other.destination == destination));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_connections),const DeepCollectionEquality().hash(_cities),const DeepCollectionEquality().hash(_availableCities),departure,destination);
}

@override
String toString() {
    return 'TripPlannerData(connections: $connections, cities: $cities, availableCities: $availableCities, departure: $departure, destination: $destination)';
}


}

/// @nodoc
abstract mixin class _$TripPlannerDataCopyWith<$Res> implements $TripPlannerDataCopyWith<$Res> {
  factory _$TripPlannerDataCopyWith(_TripPlannerData value, $Res Function(_TripPlannerData) _then) = __$TripPlannerDataCopyWithImpl;
@override @useResult
$Res call({
 List<FlightConnection> connections, List<City> cities, List<String> availableCities, String? departure, String? destination
});




}
/// @nodoc
class __$TripPlannerDataCopyWithImpl<$Res>
    implements _$TripPlannerDataCopyWith<$Res> {
  __$TripPlannerDataCopyWithImpl(this._self, this._then);

  final _TripPlannerData _self;
  final $Res Function(_TripPlannerData) _then;

/// Create a copy of TripPlannerData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? connections = null,Object? cities = null,Object? availableCities = null,Object? departure = freezed,Object? destination = freezed,}) {
  return _then(_TripPlannerData(
connections: null == connections ? _self._connections : connections // ignore: cast_nullable_to_non_nullable
as List<FlightConnection>,cities: null == cities ? _self._cities : cities // ignore: cast_nullable_to_non_nullable
as List<City>,availableCities: null == availableCities ? _self._availableCities : availableCities // ignore: cast_nullable_to_non_nullable
as List<String>,departure: freezed == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as String?,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$TripPlannerState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripPlannerState()';
}


}

/// @nodoc
class $TripPlannerStateCopyWith<$Res>  {
$TripPlannerStateCopyWith(TripPlannerState _, $Res Function(TripPlannerState) __);
}


/// Adds pattern-matching-related methods to [TripPlannerState].
extension TripPlannerStatePatterns on TripPlannerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TripPlannerInitial value)?  initial,TResult Function( TripPlannerLoading value)?  loading,TResult Function( TripPlannerLoaded value)?  loaded,TResult Function( TripPlannerRouteSearching value)?  routeSearching,TResult Function( TripPlannerRouteFound value)?  routeFound,TResult Function( TripPlannerNoRouteFound value)?  noRouteFound,TResult Function( TripPlannerEmpty value)?  empty,TResult Function( TripPlannerFailure value)?  failure,TResult Function( TripPlannerRouteFailure value)?  routeFailure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TripPlannerInitial() when initial != null:
return initial(_that);case TripPlannerLoading() when loading != null:
return loading(_that);case TripPlannerLoaded() when loaded != null:
return loaded(_that);case TripPlannerRouteSearching() when routeSearching != null:
return routeSearching(_that);case TripPlannerRouteFound() when routeFound != null:
return routeFound(_that);case TripPlannerNoRouteFound() when noRouteFound != null:
return noRouteFound(_that);case TripPlannerEmpty() when empty != null:
return empty(_that);case TripPlannerFailure() when failure != null:
return failure(_that);case TripPlannerRouteFailure() when routeFailure != null:
return routeFailure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TripPlannerInitial value)  initial,required TResult Function( TripPlannerLoading value)  loading,required TResult Function( TripPlannerLoaded value)  loaded,required TResult Function( TripPlannerRouteSearching value)  routeSearching,required TResult Function( TripPlannerRouteFound value)  routeFound,required TResult Function( TripPlannerNoRouteFound value)  noRouteFound,required TResult Function( TripPlannerEmpty value)  empty,required TResult Function( TripPlannerFailure value)  failure,required TResult Function( TripPlannerRouteFailure value)  routeFailure,}){
final _that = this;
switch (_that) {
case TripPlannerInitial():
return initial(_that);case TripPlannerLoading():
return loading(_that);case TripPlannerLoaded():
return loaded(_that);case TripPlannerRouteSearching():
return routeSearching(_that);case TripPlannerRouteFound():
return routeFound(_that);case TripPlannerNoRouteFound():
return noRouteFound(_that);case TripPlannerEmpty():
return empty(_that);case TripPlannerFailure():
return failure(_that);case TripPlannerRouteFailure():
return routeFailure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TripPlannerInitial value)?  initial,TResult? Function( TripPlannerLoading value)?  loading,TResult? Function( TripPlannerLoaded value)?  loaded,TResult? Function( TripPlannerRouteSearching value)?  routeSearching,TResult? Function( TripPlannerRouteFound value)?  routeFound,TResult? Function( TripPlannerNoRouteFound value)?  noRouteFound,TResult? Function( TripPlannerEmpty value)?  empty,TResult? Function( TripPlannerFailure value)?  failure,TResult? Function( TripPlannerRouteFailure value)?  routeFailure,}){
final _that = this;
switch (_that) {
case TripPlannerInitial() when initial != null:
return initial(_that);case TripPlannerLoading() when loading != null:
return loading(_that);case TripPlannerLoaded() when loaded != null:
return loaded(_that);case TripPlannerRouteSearching() when routeSearching != null:
return routeSearching(_that);case TripPlannerRouteFound() when routeFound != null:
return routeFound(_that);case TripPlannerNoRouteFound() when noRouteFound != null:
return noRouteFound(_that);case TripPlannerEmpty() when empty != null:
return empty(_that);case TripPlannerFailure() when failure != null:
return failure(_that);case TripPlannerRouteFailure() when routeFailure != null:
return routeFailure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( TripPlannerData data)?  loading,TResult Function( TripPlannerData data)?  loaded,TResult Function( TripPlannerData data)?  routeSearching,TResult Function( TripPlannerData data,  RouteResult route)?  routeFound,TResult Function( TripPlannerData data)?  noRouteFound,TResult Function()?  empty,TResult Function( Failure failure,  TripPlannerData? data)?  failure,TResult Function( Failure failure,  TripPlannerData data)?  routeFailure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TripPlannerInitial() when initial != null:
return initial();case TripPlannerLoading() when loading != null:
return loading(_that.data);case TripPlannerLoaded() when loaded != null:
return loaded(_that.data);case TripPlannerRouteSearching() when routeSearching != null:
return routeSearching(_that.data);case TripPlannerRouteFound() when routeFound != null:
return routeFound(_that.data,_that.route);case TripPlannerNoRouteFound() when noRouteFound != null:
return noRouteFound(_that.data);case TripPlannerEmpty() when empty != null:
return empty();case TripPlannerFailure() when failure != null:
return failure(_that.failure,_that.data);case TripPlannerRouteFailure() when routeFailure != null:
return routeFailure(_that.failure,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( TripPlannerData data)  loading,required TResult Function( TripPlannerData data)  loaded,required TResult Function( TripPlannerData data)  routeSearching,required TResult Function( TripPlannerData data,  RouteResult route)  routeFound,required TResult Function( TripPlannerData data)  noRouteFound,required TResult Function()  empty,required TResult Function( Failure failure,  TripPlannerData? data)  failure,required TResult Function( Failure failure,  TripPlannerData data)  routeFailure,}) {final _that = this;
switch (_that) {
case TripPlannerInitial():
return initial();case TripPlannerLoading():
return loading(_that.data);case TripPlannerLoaded():
return loaded(_that.data);case TripPlannerRouteSearching():
return routeSearching(_that.data);case TripPlannerRouteFound():
return routeFound(_that.data,_that.route);case TripPlannerNoRouteFound():
return noRouteFound(_that.data);case TripPlannerEmpty():
return empty();case TripPlannerFailure():
return failure(_that.failure,_that.data);case TripPlannerRouteFailure():
return routeFailure(_that.failure,_that.data);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( TripPlannerData data)?  loading,TResult? Function( TripPlannerData data)?  loaded,TResult? Function( TripPlannerData data)?  routeSearching,TResult? Function( TripPlannerData data,  RouteResult route)?  routeFound,TResult? Function( TripPlannerData data)?  noRouteFound,TResult? Function()?  empty,TResult? Function( Failure failure,  TripPlannerData? data)?  failure,TResult? Function( Failure failure,  TripPlannerData data)?  routeFailure,}) {final _that = this;
switch (_that) {
case TripPlannerInitial() when initial != null:
return initial();case TripPlannerLoading() when loading != null:
return loading(_that.data);case TripPlannerLoaded() when loaded != null:
return loaded(_that.data);case TripPlannerRouteSearching() when routeSearching != null:
return routeSearching(_that.data);case TripPlannerRouteFound() when routeFound != null:
return routeFound(_that.data,_that.route);case TripPlannerNoRouteFound() when noRouteFound != null:
return noRouteFound(_that.data);case TripPlannerEmpty() when empty != null:
return empty();case TripPlannerFailure() when failure != null:
return failure(_that.failure,_that.data);case TripPlannerRouteFailure() when routeFailure != null:
return routeFailure(_that.failure,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class TripPlannerInitial implements TripPlannerState {
  const TripPlannerInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripPlannerState.initial()';
}


}




/// @nodoc


class TripPlannerLoading implements TripPlannerState {
  const TripPlannerLoading({this.data = const TripPlannerData()});
  

@JsonKey() final  TripPlannerData data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerLoadingCopyWith<TripPlannerLoading> get copyWith => _$TripPlannerLoadingCopyWithImpl<TripPlannerLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerLoading&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'TripPlannerState.loading(data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerLoadingCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerLoadingCopyWith(TripPlannerLoading value, $Res Function(TripPlannerLoading) _then) = _$TripPlannerLoadingCopyWithImpl;
@useResult
$Res call({
 TripPlannerData data
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerLoadingCopyWithImpl<$Res>
    implements $TripPlannerLoadingCopyWith<$Res> {
  _$TripPlannerLoadingCopyWithImpl(this._self, this._then);

  final TripPlannerLoading _self;
  final $Res Function(TripPlannerLoading) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(TripPlannerLoading(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerLoaded implements TripPlannerState {
  const TripPlannerLoaded({required this.data});
  

 final  TripPlannerData data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerLoadedCopyWith<TripPlannerLoaded> get copyWith => _$TripPlannerLoadedCopyWithImpl<TripPlannerLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerLoaded&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'TripPlannerState.loaded(data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerLoadedCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerLoadedCopyWith(TripPlannerLoaded value, $Res Function(TripPlannerLoaded) _then) = _$TripPlannerLoadedCopyWithImpl;
@useResult
$Res call({
 TripPlannerData data
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerLoadedCopyWithImpl<$Res>
    implements $TripPlannerLoadedCopyWith<$Res> {
  _$TripPlannerLoadedCopyWithImpl(this._self, this._then);

  final TripPlannerLoaded _self;
  final $Res Function(TripPlannerLoaded) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(TripPlannerLoaded(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerRouteSearching implements TripPlannerState {
  const TripPlannerRouteSearching({required this.data});
  

 final  TripPlannerData data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerRouteSearchingCopyWith<TripPlannerRouteSearching> get copyWith => _$TripPlannerRouteSearchingCopyWithImpl<TripPlannerRouteSearching>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerRouteSearching&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'TripPlannerState.routeSearching(data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerRouteSearchingCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerRouteSearchingCopyWith(TripPlannerRouteSearching value, $Res Function(TripPlannerRouteSearching) _then) = _$TripPlannerRouteSearchingCopyWithImpl;
@useResult
$Res call({
 TripPlannerData data
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerRouteSearchingCopyWithImpl<$Res>
    implements $TripPlannerRouteSearchingCopyWith<$Res> {
  _$TripPlannerRouteSearchingCopyWithImpl(this._self, this._then);

  final TripPlannerRouteSearching _self;
  final $Res Function(TripPlannerRouteSearching) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(TripPlannerRouteSearching(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerRouteFound implements TripPlannerState {
  const TripPlannerRouteFound({required this.data, required this.route});
  

 final  TripPlannerData data;
 final  RouteResult route;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerRouteFoundCopyWith<TripPlannerRouteFound> get copyWith => _$TripPlannerRouteFoundCopyWithImpl<TripPlannerRouteFound>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerRouteFound&&(identical(other.data, data) || other.data == data)&&(identical(other.route, route) || other.route == route));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,route);
}

@override
String toString() {
    return 'TripPlannerState.routeFound(data: $data, route: $route)';
}


}

/// @nodoc
abstract mixin class $TripPlannerRouteFoundCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerRouteFoundCopyWith(TripPlannerRouteFound value, $Res Function(TripPlannerRouteFound) _then) = _$TripPlannerRouteFoundCopyWithImpl;
@useResult
$Res call({
 TripPlannerData data, RouteResult route
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerRouteFoundCopyWithImpl<$Res>
    implements $TripPlannerRouteFoundCopyWith<$Res> {
  _$TripPlannerRouteFoundCopyWithImpl(this._self, this._then);

  final TripPlannerRouteFound _self;
  final $Res Function(TripPlannerRouteFound) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,Object? route = null,}) {
  return _then(TripPlannerRouteFound(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,route: null == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as RouteResult,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerNoRouteFound implements TripPlannerState {
  const TripPlannerNoRouteFound({required this.data});
  

 final  TripPlannerData data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerNoRouteFoundCopyWith<TripPlannerNoRouteFound> get copyWith => _$TripPlannerNoRouteFoundCopyWithImpl<TripPlannerNoRouteFound>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerNoRouteFound&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'TripPlannerState.noRouteFound(data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerNoRouteFoundCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerNoRouteFoundCopyWith(TripPlannerNoRouteFound value, $Res Function(TripPlannerNoRouteFound) _then) = _$TripPlannerNoRouteFoundCopyWithImpl;
@useResult
$Res call({
 TripPlannerData data
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerNoRouteFoundCopyWithImpl<$Res>
    implements $TripPlannerNoRouteFoundCopyWith<$Res> {
  _$TripPlannerNoRouteFoundCopyWithImpl(this._self, this._then);

  final TripPlannerNoRouteFound _self;
  final $Res Function(TripPlannerNoRouteFound) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(TripPlannerNoRouteFound(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerEmpty implements TripPlannerState {
  const TripPlannerEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TripPlannerState.empty()';
}


}




/// @nodoc


class TripPlannerFailure implements TripPlannerState {
  const TripPlannerFailure({required this.failure, this.data});
  

 final  Failure failure;
 final  TripPlannerData? data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerFailureCopyWith<TripPlannerFailure> get copyWith => _$TripPlannerFailureCopyWithImpl<TripPlannerFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,data);
}

@override
String toString() {
    return 'TripPlannerState.failure(failure: $failure, data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerFailureCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerFailureCopyWith(TripPlannerFailure value, $Res Function(TripPlannerFailure) _then) = _$TripPlannerFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure, TripPlannerData? data
});


$TripPlannerDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$TripPlannerFailureCopyWithImpl<$Res>
    implements $TripPlannerFailureCopyWith<$Res> {
  _$TripPlannerFailureCopyWithImpl(this._self, this._then);

  final TripPlannerFailure _self;
  final $Res Function(TripPlannerFailure) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? data = freezed,}) {
  return _then(TripPlannerFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData?,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $TripPlannerDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class TripPlannerRouteFailure implements TripPlannerState {
  const TripPlannerRouteFailure({required this.failure, required this.data});
  

 final  Failure failure;
 final  TripPlannerData data;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripPlannerRouteFailureCopyWith<TripPlannerRouteFailure> get copyWith => _$TripPlannerRouteFailureCopyWithImpl<TripPlannerRouteFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TripPlannerRouteFailure&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,data);
}

@override
String toString() {
    return 'TripPlannerState.routeFailure(failure: $failure, data: $data)';
}


}

/// @nodoc
abstract mixin class $TripPlannerRouteFailureCopyWith<$Res> implements $TripPlannerStateCopyWith<$Res> {
  factory $TripPlannerRouteFailureCopyWith(TripPlannerRouteFailure value, $Res Function(TripPlannerRouteFailure) _then) = _$TripPlannerRouteFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure, TripPlannerData data
});


$TripPlannerDataCopyWith<$Res> get data;

}
/// @nodoc
class _$TripPlannerRouteFailureCopyWithImpl<$Res>
    implements $TripPlannerRouteFailureCopyWith<$Res> {
  _$TripPlannerRouteFailureCopyWithImpl(this._self, this._then);

  final TripPlannerRouteFailure _self;
  final $Res Function(TripPlannerRouteFailure) _then;

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? data = null,}) {
  return _then(TripPlannerRouteFailure(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as TripPlannerData,
  ));
}

/// Create a copy of TripPlannerState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TripPlannerDataCopyWith<$Res> get data {
  
  return $TripPlannerDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
