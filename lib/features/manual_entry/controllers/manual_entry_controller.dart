import 'package:mobx/mobx.dart';

import '../../../core/di/locator.dart';
import '../../../core/enums/currency.dart';
import '../../../core/enums/distance_unit.dart';
import '../../../core/enums/proof_classification.dart';
import '../../../core/enums/service_category.dart';
import '../../../core/models/service_record_model.dart';
import '../../../core/repository/service_record_repository.dart';
import '../../../core/repository/vehicle_repository.dart';
import '../../../core/services/voice/voice_log_parser.dart';
import '../models/manual_entry_form_model.dart';

part 'manual_entry_controller.g.dart';

// ignore: library_private_types_in_public_api
class ManualEntryController = _ManualEntryControllerBase
    with _$ManualEntryController;

abstract class _ManualEntryControllerBase with Store {
  final ServiceRecordRepository _serviceRecordRepository;
  final VehicleRepository _vehicleRepository;

  _ManualEntryControllerBase({
    ServiceRecordRepository? serviceRecordRepository,
    VehicleRepository? vehicleRepository,
  }) : _serviceRecordRepository =
           serviceRecordRepository ?? Locator.serviceRecordRepository,
       _vehicleRepository = vehicleRepository ?? Locator.vehicleRepository;

  @observable
  ProofClassification proofClassification = ProofClassification.informalMaster;

  @observable
  ServiceCategory selectedCategory = ServiceCategory.suspension;

  @observable
  DateTime serviceDate = DateTime.now();

  @observable
  Currency selectedCurrency = Currency.amd;

  @observable
  DistanceUnit selectedDistanceUnit = DistanceUnit.km;

  @observable
  ObservableList<String> proofImagePaths = ObservableList<String>();

  VoiceParsedServiceLog? _pendingVoiceLog;

  void setPendingVoiceLog(VoiceParsedServiceLog log) {
    _pendingVoiceLog = log;
  }

  VoiceParsedServiceLog? consumePendingVoiceLog() {
    final log = _pendingVoiceLog;
    _pendingVoiceLog = null;
    if (log != null) {
      selectedCategory = log.category;
      selectedCurrency = log.currency;
      serviceDate = DateTime.now();
    }
    return log;
  }

  @action
  void initializeWithProofType(String? proofType) {
    selectedCurrency = Locator.settingsRepository.displayCurrency;
    selectedDistanceUnit = Locator.settingsRepository.distanceUnit;
    proofImagePaths.clear();
    if (proofType == 'paper_receipt') {
      setClassification(ProofClassification.formalStoreReceipt);
    } else {
      setClassification(ProofClassification.informalMaster);
    }
  }

  @action
  void initializeForEdit(ServiceRecordModel record, {String? vehicleId}) {
    proofClassification = record.proofClassification;
    selectedCategory = record.category;
    serviceDate = record.date;
    selectedCurrency = record.currency;
    selectedDistanceUnit = record.distanceUnit;
    proofImagePaths = ObservableList<String>.of(record.proofImagePaths);
  }

  @action
  void setClassification(ProofClassification val) {
    proofClassification = val;
  }

  @action
  void setCategory(ServiceCategory val) => selectedCategory = val;

  @action
  void setDate(DateTime val) => serviceDate = val;

  @action
  void setCurrency(Currency val) => selectedCurrency = val;

  @action
  void setDistanceUnit(DistanceUnit val) => selectedDistanceUnit = val;

  @action
  void addProofImage(String imagePath) {
    if (!proofImagePaths.contains(imagePath)) {
      proofImagePaths.add(imagePath);
    }
  }

  @action
  void removeProofImage(String imagePath) {
    proofImagePaths.remove(imagePath);
  }

  @action
  ServiceRecordModel saveRecord({
    required String title,
    required String mechanicName,
    required double partsCost,
    required double laborCost,
    required int odometer,
    String partsOemNumber = '',
  }) {
    final form = ManualEntryFormModel(
      proofClassification: proofClassification,
      title: title,
      category: selectedCategory,
      date: serviceDate,
      odometerKm: odometer,
      distanceUnit: selectedDistanceUnit,
      partsCost: partsCost,
      laborCost: laborCost,
      currency: selectedCurrency,
      mechanicName: mechanicName,
      partsOemNumber: partsOemNumber,
      proofImagePaths: proofImagePaths.toList(),
    );

    final record = form.toServiceRecord();
    final targetVehicleId =
        _vehicleRepository.activeVehicleId ??
        (_vehicleRepository.vehicles.isNotEmpty
            ? _vehicleRepository.vehicles.first.id
            : null);
    if (targetVehicleId != null) {
      _serviceRecordRepository.addRecord(targetVehicleId, record);
    }
    return record;
  }

  @action
  ServiceRecordModel updateRecord({
    required String recordId,
    String? vehicleId,
    required String title,
    required String mechanicName,
    required double partsCost,
    required double laborCost,
    required int odometer,
    String partsOemNumber = '',
  }) {
    final form = ManualEntryFormModel(
      id: recordId,
      proofClassification: proofClassification,
      title: title,
      category: selectedCategory,
      date: serviceDate,
      odometerKm: odometer,
      distanceUnit: selectedDistanceUnit,
      partsCost: partsCost,
      laborCost: laborCost,
      currency: selectedCurrency,
      mechanicName: mechanicName,
      partsOemNumber: partsOemNumber,
      proofImagePaths: proofImagePaths.toList(),
    );

    final targetVehicleId =
        vehicleId ??
        _vehicleRepository.activeVehicleId ??
        (_vehicleRepository.vehicles.isNotEmpty
            ? _vehicleRepository.vehicles.first.id
            : null);

    var updatedRecord = form.toServiceRecord();
    if (targetVehicleId != null) {
      final existingRecord = _serviceRecordRepository
          .getRecordsForVehicle(vehicleId: targetVehicleId)
          .where((r) => r.id == recordId)
          .firstOrNull;
      if (existingRecord != null) {
        updatedRecord = updatedRecord.copyWith(
          includeInDossier: existingRecord.includeInDossier,
        );
      }
      _serviceRecordRepository.updateRecord(targetVehicleId, updatedRecord);
    }
    return updatedRecord;
  }
}
