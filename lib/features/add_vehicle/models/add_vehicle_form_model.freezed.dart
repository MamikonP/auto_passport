// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_vehicle_form_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AddVehicleFormModel {

 String get id; String get vin; String get make; String get model; int get year; String get fuelPowertrain; String get bodyType; String get licensePlate; int get mileage; DistanceUnit get distanceUnit; Currency get currency; bool get hasPhoto; String? get photoPath;
/// Create a copy of AddVehicleFormModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddVehicleFormModelCopyWith<AddVehicleFormModel> get copyWith => _$AddVehicleFormModelCopyWithImpl<AddVehicleFormModel>(this as AddVehicleFormModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddVehicleFormModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddVehicleFormModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.vin, _this.vin) || other.vin == _this.vin)&&(identical(other.make, _this.make) || other.make == _this.make)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.fuelPowertrain, _this.fuelPowertrain) || other.fuelPowertrain == _this.fuelPowertrain)&&(identical(other.bodyType, _this.bodyType) || other.bodyType == _this.bodyType)&&(identical(other.licensePlate, _this.licensePlate) || other.licensePlate == _this.licensePlate)&&(identical(other.mileage, _this.mileage) || other.mileage == _this.mileage)&&(identical(other.distanceUnit, _this.distanceUnit) || other.distanceUnit == _this.distanceUnit)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.hasPhoto, _this.hasPhoto) || other.hasPhoto == _this.hasPhoto)&&(identical(other.photoPath, _this.photoPath) || other.photoPath == _this.photoPath));
}


@override
int get hashCode {
  final _this = this as AddVehicleFormModel;
  return Object.hash(runtimeType,_this.id,_this.vin,_this.make,_this.model,_this.year,_this.fuelPowertrain,_this.bodyType,_this.licensePlate,_this.mileage,_this.distanceUnit,_this.currency,_this.hasPhoto,_this.photoPath);
}

@override
String toString() {
  final _this = this as AddVehicleFormModel;
  return 'AddVehicleFormModel(id: ${_this.id}, vin: ${_this.vin}, make: ${_this.make}, model: ${_this.model}, year: ${_this.year}, fuelPowertrain: ${_this.fuelPowertrain}, bodyType: ${_this.bodyType}, licensePlate: ${_this.licensePlate}, mileage: ${_this.mileage}, distanceUnit: ${_this.distanceUnit}, currency: ${_this.currency}, hasPhoto: ${_this.hasPhoto}, photoPath: ${_this.photoPath})';
}


}

/// @nodoc
abstract mixin class $AddVehicleFormModelCopyWith<$Res>  {
  factory $AddVehicleFormModelCopyWith(AddVehicleFormModel value, $Res Function(AddVehicleFormModel) _then) = _$AddVehicleFormModelCopyWithImpl;
@useResult
$Res call({
 String id, String vin, String make, String model, int year, String fuelPowertrain, String bodyType, String licensePlate, int mileage, DistanceUnit distanceUnit, Currency currency, bool hasPhoto, String? photoPath
});




}
/// @nodoc
class _$AddVehicleFormModelCopyWithImpl<$Res>
    implements $AddVehicleFormModelCopyWith<$Res> {
  _$AddVehicleFormModelCopyWithImpl(this._self, this._then);

  final AddVehicleFormModel _self;
  final $Res Function(AddVehicleFormModel) _then;

/// Create a copy of AddVehicleFormModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? vin = null,Object? make = null,Object? model = null,Object? year = null,Object? fuelPowertrain = null,Object? bodyType = null,Object? licensePlate = null,Object? mileage = null,Object? distanceUnit = null,Object? currency = null,Object? hasPhoto = null,Object? photoPath = freezed,}) {
  return _then(AddVehicleFormModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vin: null == vin ? _self.vin : vin // ignore: cast_nullable_to_non_nullable
as String,make: null == make ? _self.make : make // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,fuelPowertrain: null == fuelPowertrain ? _self.fuelPowertrain : fuelPowertrain // ignore: cast_nullable_to_non_nullable
as String,bodyType: null == bodyType ? _self.bodyType : bodyType // ignore: cast_nullable_to_non_nullable
as String,licensePlate: null == licensePlate ? _self.licensePlate : licensePlate // ignore: cast_nullable_to_non_nullable
as String,mileage: null == mileage ? _self.mileage : mileage // ignore: cast_nullable_to_non_nullable
as int,distanceUnit: null == distanceUnit ? _self.distanceUnit : distanceUnit // ignore: cast_nullable_to_non_nullable
as DistanceUnit,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,hasPhoto: null == hasPhoto ? _self.hasPhoto : hasPhoto // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddVehicleFormModel].
extension AddVehicleFormModelPatterns on AddVehicleFormModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddVehicleFormModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddVehicleFormModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddVehicleFormModel value)  $default,){
final _that = this;
switch (_that) {
case _AddVehicleFormModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddVehicleFormModel value)?  $default,){
final _that = this;
switch (_that) {
case _AddVehicleFormModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String vin,  String make,  String model,  int year,  String fuelPowertrain,  String bodyType,  String licensePlate,  int mileage,  DistanceUnit distanceUnit,  Currency currency,  bool hasPhoto,  String? photoPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddVehicleFormModel() when $default != null:
return $default(_that.id,_that.vin,_that.make,_that.model,_that.year,_that.fuelPowertrain,_that.bodyType,_that.licensePlate,_that.mileage,_that.distanceUnit,_that.currency,_that.hasPhoto,_that.photoPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String vin,  String make,  String model,  int year,  String fuelPowertrain,  String bodyType,  String licensePlate,  int mileage,  DistanceUnit distanceUnit,  Currency currency,  bool hasPhoto,  String? photoPath)  $default,) {final _that = this;
switch (_that) {
case _AddVehicleFormModel():
return $default(_that.id,_that.vin,_that.make,_that.model,_that.year,_that.fuelPowertrain,_that.bodyType,_that.licensePlate,_that.mileage,_that.distanceUnit,_that.currency,_that.hasPhoto,_that.photoPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String vin,  String make,  String model,  int year,  String fuelPowertrain,  String bodyType,  String licensePlate,  int mileage,  DistanceUnit distanceUnit,  Currency currency,  bool hasPhoto,  String? photoPath)?  $default,) {final _that = this;
switch (_that) {
case _AddVehicleFormModel() when $default != null:
return $default(_that.id,_that.vin,_that.make,_that.model,_that.year,_that.fuelPowertrain,_that.bodyType,_that.licensePlate,_that.mileage,_that.distanceUnit,_that.currency,_that.hasPhoto,_that.photoPath);case _:
  return null;

}
}

}

/// @nodoc


class _AddVehicleFormModel extends AddVehicleFormModel {
  const _AddVehicleFormModel({required this.id, required this.vin, required this.make, required this.model, required this.year, required this.fuelPowertrain, required this.bodyType, this.licensePlate = '', required this.mileage, required this.distanceUnit, required this.currency, required this.hasPhoto, this.photoPath}): super._();
  

@override final  String id;
@override final  String vin;
@override final  String make;
@override final  String model;
@override final  int year;
@override final  String fuelPowertrain;
@override final  String bodyType;
@override@JsonKey() final  String licensePlate;
@override final  int mileage;
@override final  DistanceUnit distanceUnit;
@override final  Currency currency;
@override final  bool hasPhoto;
@override final  String? photoPath;

/// Create a copy of AddVehicleFormModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddVehicleFormModelCopyWith<_AddVehicleFormModel> get copyWith => __$AddVehicleFormModelCopyWithImpl<_AddVehicleFormModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddVehicleFormModel&&(identical(other.id, id) || other.id == id)&&(identical(other.vin, vin) || other.vin == vin)&&(identical(other.make, make) || other.make == make)&&(identical(other.model, model) || other.model == model)&&(identical(other.year, year) || other.year == year)&&(identical(other.fuelPowertrain, fuelPowertrain) || other.fuelPowertrain == fuelPowertrain)&&(identical(other.bodyType, bodyType) || other.bodyType == bodyType)&&(identical(other.licensePlate, licensePlate) || other.licensePlate == licensePlate)&&(identical(other.mileage, mileage) || other.mileage == mileage)&&(identical(other.distanceUnit, distanceUnit) || other.distanceUnit == distanceUnit)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.hasPhoto, hasPhoto) || other.hasPhoto == hasPhoto)&&(identical(other.photoPath, photoPath) || other.photoPath == photoPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,vin,make,model,year,fuelPowertrain,bodyType,licensePlate,mileage,distanceUnit,currency,hasPhoto,photoPath);
}

@override
String toString() {
    return 'AddVehicleFormModel(id: $id, vin: $vin, make: $make, model: $model, year: $year, fuelPowertrain: $fuelPowertrain, bodyType: $bodyType, licensePlate: $licensePlate, mileage: $mileage, distanceUnit: $distanceUnit, currency: $currency, hasPhoto: $hasPhoto, photoPath: $photoPath)';
}


}

/// @nodoc
abstract mixin class _$AddVehicleFormModelCopyWith<$Res> implements $AddVehicleFormModelCopyWith<$Res> {
  factory _$AddVehicleFormModelCopyWith(_AddVehicleFormModel value, $Res Function(_AddVehicleFormModel) _then) = __$AddVehicleFormModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String vin, String make, String model, int year, String fuelPowertrain, String bodyType, String licensePlate, int mileage, DistanceUnit distanceUnit, Currency currency, bool hasPhoto, String? photoPath
});




}
/// @nodoc
class __$AddVehicleFormModelCopyWithImpl<$Res>
    implements _$AddVehicleFormModelCopyWith<$Res> {
  __$AddVehicleFormModelCopyWithImpl(this._self, this._then);

  final _AddVehicleFormModel _self;
  final $Res Function(_AddVehicleFormModel) _then;

/// Create a copy of AddVehicleFormModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? vin = null,Object? make = null,Object? model = null,Object? year = null,Object? fuelPowertrain = null,Object? bodyType = null,Object? licensePlate = null,Object? mileage = null,Object? distanceUnit = null,Object? currency = null,Object? hasPhoto = null,Object? photoPath = freezed,}) {
  return _then(_AddVehicleFormModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,vin: null == vin ? _self.vin : vin // ignore: cast_nullable_to_non_nullable
as String,make: null == make ? _self.make : make // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,fuelPowertrain: null == fuelPowertrain ? _self.fuelPowertrain : fuelPowertrain // ignore: cast_nullable_to_non_nullable
as String,bodyType: null == bodyType ? _self.bodyType : bodyType // ignore: cast_nullable_to_non_nullable
as String,licensePlate: null == licensePlate ? _self.licensePlate : licensePlate // ignore: cast_nullable_to_non_nullable
as String,mileage: null == mileage ? _self.mileage : mileage // ignore: cast_nullable_to_non_nullable
as int,distanceUnit: null == distanceUnit ? _self.distanceUnit : distanceUnit // ignore: cast_nullable_to_non_nullable
as DistanceUnit,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,hasPhoto: null == hasPhoto ? _self.hasPhoto : hasPhoto // ignore: cast_nullable_to_non_nullable
as bool,photoPath: freezed == photoPath ? _self.photoPath : photoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
