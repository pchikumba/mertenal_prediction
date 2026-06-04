class HomeVisitValidators {
  static String? requiredNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = double.tryParse(value.trim());
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < 0) {
      return 'Value cannot be negative';
    }

    return null;
  }

  static String? requiredIntRange({
    required String? value,
    required String fieldName,
    required int min,
    required int max,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = int.tryParse(value.trim());
    if (number == null) {
      return 'Enter a valid whole number';
    }

    if (number < min || number > max) {
      return 'Enter $fieldName between $min and $max';
    }

    return null;
  }

  static String? requiredDoubleRange({
    required String? value,
    required String fieldName,
    required double min,
    required double max,
    required String unit,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = double.tryParse(value.trim());
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < min || number > max) {
      return 'Enter $fieldName between $min and $max $unit';
    }

    return null;
  }

  static String? gestationalAge(String? value) {
    return requiredIntRange(
      value: value,
      fieldName: 'gestational age',
      min: 1,
      max: 45,
    );
  }

  static String? systolicBp(String? value) {
    return requiredIntRange(
      value: value,
      fieldName: 'systolic BP',
      min: 70,
      max: 250,
    );
  }

  static String? diastolicBp({
    required String? value,
    required String systolicValue,
  }) {
    final rangeValidation = requiredIntRange(
      value: value,
      fieldName: 'diastolic BP',
      min: 40,
      max: 150,
    );

    if (rangeValidation != null) return rangeValidation;

    final systolic = int.tryParse(systolicValue.trim());
    final diastolic = int.tryParse(value!.trim());

    if (systolic != null && diastolic != null && diastolic >= systolic) {
      return 'Diastolic BP must be lower than systolic BP';
    }

    return null;
  }

  static String? temperature(String? value) {
    return requiredDoubleRange(
      value: value,
      fieldName: 'temperature',
      min: 34.0,
      max: 42.0,
      unit: '°C',
    );
  }

  static String? bloodSugar(String? value) {
    return requiredDoubleRange(
      value: value,
      fieldName: 'blood sugar',
      min: 2.0,
      max: 30.0,
      unit: 'mmol/L',
    );
  }
}
