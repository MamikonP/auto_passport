// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_entry_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ManualEntryController on _ManualEntryControllerBase, Store {
  late final _$proofClassificationAtom = Atom(
    name: '_ManualEntryControllerBase.proofClassification',
    context: context,
  );

  @override
  ProofClassification get proofClassification {
    _$proofClassificationAtom.reportRead();
    return super.proofClassification;
  }

  @override
  set proofClassification(ProofClassification value) {
    _$proofClassificationAtom.reportWrite(value, super.proofClassification, () {
      super.proofClassification = value;
    });
  }

  late final _$selectedCategoryAtom = Atom(
    name: '_ManualEntryControllerBase.selectedCategory',
    context: context,
  );

  @override
  ServiceCategory get selectedCategory {
    _$selectedCategoryAtom.reportRead();
    return super.selectedCategory;
  }

  @override
  set selectedCategory(ServiceCategory value) {
    _$selectedCategoryAtom.reportWrite(value, super.selectedCategory, () {
      super.selectedCategory = value;
    });
  }

  late final _$serviceDateAtom = Atom(
    name: '_ManualEntryControllerBase.serviceDate',
    context: context,
  );

  @override
  DateTime get serviceDate {
    _$serviceDateAtom.reportRead();
    return super.serviceDate;
  }

  @override
  set serviceDate(DateTime value) {
    _$serviceDateAtom.reportWrite(value, super.serviceDate, () {
      super.serviceDate = value;
    });
  }

  late final _$selectedCurrencyAtom = Atom(
    name: '_ManualEntryControllerBase.selectedCurrency',
    context: context,
  );

  @override
  Currency get selectedCurrency {
    _$selectedCurrencyAtom.reportRead();
    return super.selectedCurrency;
  }

  @override
  set selectedCurrency(Currency value) {
    _$selectedCurrencyAtom.reportWrite(value, super.selectedCurrency, () {
      super.selectedCurrency = value;
    });
  }

  late final _$selectedDistanceUnitAtom = Atom(
    name: '_ManualEntryControllerBase.selectedDistanceUnit',
    context: context,
  );

  @override
  DistanceUnit get selectedDistanceUnit {
    _$selectedDistanceUnitAtom.reportRead();
    return super.selectedDistanceUnit;
  }

  @override
  set selectedDistanceUnit(DistanceUnit value) {
    _$selectedDistanceUnitAtom.reportWrite(
      value,
      super.selectedDistanceUnit,
      () {
        super.selectedDistanceUnit = value;
      },
    );
  }

  late final _$proofImagePathsAtom = Atom(
    name: '_ManualEntryControllerBase.proofImagePaths',
    context: context,
  );

  @override
  ObservableList<String> get proofImagePaths {
    _$proofImagePathsAtom.reportRead();
    return super.proofImagePaths;
  }

  @override
  set proofImagePaths(ObservableList<String> value) {
    _$proofImagePathsAtom.reportWrite(value, super.proofImagePaths, () {
      super.proofImagePaths = value;
    });
  }

  late final _$_ManualEntryControllerBaseActionController = ActionController(
    name: '_ManualEntryControllerBase',
    context: context,
  );

  @override
  void initializeWithProofType(String? proofType) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(
          name: '_ManualEntryControllerBase.initializeWithProofType',
        );
    try {
      return super.initializeWithProofType(proofType);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void initializeForEdit(ServiceRecordModel record, {String? vehicleId}) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.initializeForEdit');
    try {
      return super.initializeForEdit(record, vehicleId: vehicleId);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setClassification(ProofClassification val) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.setClassification');
    try {
      return super.setClassification(val);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setCategory(ServiceCategory val) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.setCategory');
    try {
      return super.setCategory(val);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setDate(DateTime val) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.setDate');
    try {
      return super.setDate(val);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setCurrency(Currency val) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.setCurrency');
    try {
      return super.setCurrency(val);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setDistanceUnit(DistanceUnit val) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.setDistanceUnit');
    try {
      return super.setDistanceUnit(val);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void addProofImage(String imagePath) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.addProofImage');
    try {
      return super.addProofImage(imagePath);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeProofImage(String imagePath) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.removeProofImage');
    try {
      return super.removeProofImage(imagePath);
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  ServiceRecordModel saveRecord({
    required String title,
    required String mechanicName,
    required double partsCost,
    required double laborCost,
    required int odometer,
    String partsOemNumber = '',
  }) {
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.saveRecord');
    try {
      return super.saveRecord(
        title: title,
        mechanicName: mechanicName,
        partsCost: partsCost,
        laborCost: laborCost,
        odometer: odometer,
        partsOemNumber: partsOemNumber,
      );
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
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
    final _$actionInfo = _$_ManualEntryControllerBaseActionController
        .startAction(name: '_ManualEntryControllerBase.updateRecord');
    try {
      return super.updateRecord(
        recordId: recordId,
        vehicleId: vehicleId,
        title: title,
        mechanicName: mechanicName,
        partsCost: partsCost,
        laborCost: laborCost,
        odometer: odometer,
        partsOemNumber: partsOemNumber,
      );
    } finally {
      _$_ManualEntryControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
proofClassification: ${proofClassification},
selectedCategory: ${selectedCategory},
serviceDate: ${serviceDate},
selectedCurrency: ${selectedCurrency},
selectedDistanceUnit: ${selectedDistanceUnit},
proofImagePaths: ${proofImagePaths}
    ''';
  }
}
