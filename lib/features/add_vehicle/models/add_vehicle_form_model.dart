import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/vehicle_model.dart';

part 'add_vehicle_form_model.freezed.dart';

@freezed
abstract class AddVehicleFormModel with _$AddVehicleFormModel {
  const AddVehicleFormModel._();

  const factory AddVehicleFormModel({
    required String id,
    required String vin,
    required String make,
    required String model,
    required int year,
    required String fuelPowertrain,
    required String bodyType,
    @Default('') String licensePlate,
    required int mileage,
    required DistanceUnit distanceUnit,
    required Currency currency,
    required bool hasPhoto,
    String? photoPath,
  }) = _AddVehicleFormModel;

  VehiclePassportModel toVehiclePassportModel({
    VehiclePassportModel? existing,
  }) {
    if (existing != null) {
      return existing.copyWith(
        vin: vin.toUpperCase(),
        make: make,
        model: model,
        year: year,
        fuelPowertrain: fuelPowertrain,
        bodyType: bodyType,
        licensePlate: licensePlate.trim().toUpperCase(),
        currentMileage: mileage,
        distanceUnit: distanceUnit,
        currency: currency,
        photoUrl: photoPath,
      );
    }

    return VehiclePassportModel(
      id: id,
      make: make,
      model: model,
      year: year,
      vin: vin.toUpperCase(),
      fuelPowertrain: fuelPowertrain,
      bodyType: bodyType,
      currentMileage: mileage,
      distanceUnit: distanceUnit,
      currency: currency,
      isActive: true,
      photoUrl: photoPath,
      licensePlate: licensePlate.trim().toUpperCase(),
      serviceRecords: const [],
    );
  }
}
