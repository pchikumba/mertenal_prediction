import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class MaternalPredictionResult {
  final String riskLevel;
  final double confidence;
  final String recommendation;
  final List<double> probabilities;

  final List<String> possibleCauses;
  final List<String> possibleRisks;
  final String actionMessage;

  MaternalPredictionResult({
    required this.riskLevel,
    required this.confidence,
    required this.recommendation,
    required this.probabilities,
    required this.possibleCauses,
    required this.possibleRisks,
    required this.actionMessage,
  });
}
class MaternalHealthAiService {
  static final MaternalHealthAiService _instance =
  MaternalHealthAiService._internal();

  factory MaternalHealthAiService() => _instance;

  MaternalHealthAiService._internal();

  Interpreter? _interpreter;
  List<String> _featureColumns = [];
  List<double> _scalerMean = [];
  List<double> _scalerScale = [];
  List<String> _targetClasses = [];

  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/maternal_health_model.tflite',
    );

    final metadataString = await rootBundle.loadString(
      'assets/models/maternal_model_metadata.json',
    );

    final Map<String, dynamic> metadata = jsonDecode(metadataString);

    _featureColumns = List<String>.from(metadata['feature_columns']);

    _scalerMean = List<double>.from(
      metadata['mean'].map((value) => (value as num).toDouble()),
    );

    _scalerScale = List<double>.from(
      metadata['scale'].map((value) => (value as num).toDouble()),
    );

    _targetClasses = List<String>.from(metadata['target_classes']);

    print('Maternal health TFLite model loaded successfully');
    print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
    print('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
    print('Feature count from metadata: ${_featureColumns.length}');
    print('Scaler mean count: ${_scalerMean.length}');
    print('Scaler scale count: ${_scalerScale.length}');
    print('Target classes: $_targetClasses');
  }

  MaternalPredictionResult predict({
    required int maternalAge,
    required int gestationalAgeWeeks,
    required int gravidity,
    required int parity,

    required bool previousPregnancyComplications,
    required bool previousPreeclampsia,
    required bool previousGestationalDiabetes,
    required bool previousStillbirth,
    required bool previousPretermBirth,
    required bool previousCSection,

    required double systolicBp,
    required double diastolicBp,
    required double temperatureC,
    required double bloodSugarMmolL,


    required bool headache,
    required bool dizziness,
    required bool blurredVision,
    required bool swelling,
    required bool bleeding,
    required bool abdominalPain,
    required bool feverSymptoms,
    required bool convulsions,
    required bool vomiting,
    required bool reducedFetalMovement,
  }) {
    if (_interpreter == null) {
      throw Exception('Model is not loaded. Call loadModel() first.');
    }


    final double previousPregnancyComplicationsValue =
    previousPregnancyComplications ? 1.0 : 0.0;
    final double previousPreeclampsiaValue = previousPreeclampsia ? 1.0 : 0.0;
    final double previousGestationalDiabetesValue =
    previousGestationalDiabetes ? 1.0 : 0.0;
    final double previousStillbirthValue = previousStillbirth ? 1.0 : 0.0;
    final double previousPretermBirthValue =
    previousPretermBirth ? 1.0 : 0.0;
    final double previousCSectionValue = previousCSection ? 1.0 : 0.0;

    final double headacheValue = headache ? 1.0 : 0.0;
    final double dizzinessValue = dizziness ? 1.0 : 0.0;
    final double blurredVisionValue = blurredVision ? 1.0 : 0.0;
    final double swellingFaceHandsValue = swelling ? 1.0 : 0.0;
    final double bleedingValue = bleeding ? 1.0 : 0.0;
    final double abdominalPainValue = abdominalPain ? 1.0 : 0.0;
    final double feverSymptomsValue = feverSymptoms ? 1.0 : 0.0;
    final double convulsionsValue = convulsions ? 1.0 : 0.0;
    final double vomitingValue = vomiting ? 1.0 : 0.0;
    final double reducedFetalMovementValue =
    reducedFetalMovement ? 1.0 : 0.0;

    // Engineered features used during training
    final double pulsePressure = systolicBp - diastolicBp;

    final double meanArterialPressure =
        diastolicBp + ((systolicBp - diastolicBp) / 3);

    final double highBp =
    systolicBp >= 140 || diastolicBp >= 90 ? 1.0 : 0.0;

    final double severeBp =
    systolicBp >= 160 || diastolicBp >= 110 ? 1.0 : 0.0;

    final double fever = temperatureC >= 38.0 ? 1.0 : 0.0;

    final double severeFever = temperatureC >= 39.0 ? 1.0 : 0.0;

    final double highBloodSugar = bloodSugarMmolL >= 11.1 ? 1.0 : 0.0;

    final double severeBloodSugar = bloodSugarMmolL >= 13.9 ? 1.0 : 0.0;

    final double dangerSymptomCount = headacheValue +
        dizzinessValue +
        blurredVisionValue +
        swellingFaceHandsValue +
        bleedingValue +
        abdominalPainValue +
        feverSymptomsValue +
        convulsionsValue +
        vomitingValue +
        reducedFetalMovementValue;

    final double preeclampsiaPattern =
    highBp == 1.0 &&
        (headache || swelling || blurredVision || dizziness)
        ? 1.0
        : 0.0;

    final double bleedingPainPattern =
    bleeding && abdominalPain ? 1.0 : 0.0;

    final double infectionPattern =
    fever == 1.0 || (feverSymptoms && vomiting) ? 1.0 : 0.0;

    final double reducedMovementLatePregnancy =
    reducedFetalMovement && gestationalAgeWeeks >= 20 ? 1.0 : 0.0;

    final double highRiskHistoryCount = previousPregnancyComplicationsValue +
        previousPreeclampsiaValue +
        previousGestationalDiabetesValue +
        previousStillbirthValue +
        previousPretermBirthValue +
        previousCSectionValue;

    final List<double> inputValues = [
      maternalAge.toDouble(),
      gestationalAgeWeeks.toDouble(),
      gravidity.toDouble(),
      parity.toDouble(),

      previousPregnancyComplicationsValue,
      previousPreeclampsiaValue,
      previousGestationalDiabetesValue,
      previousStillbirthValue,
      previousPretermBirthValue,
      previousCSectionValue,

      systolicBp,
      diastolicBp,
      temperatureC,
      bloodSugarMmolL,


      headacheValue,
      dizzinessValue,
      blurredVisionValue,
      swellingFaceHandsValue,
      bleedingValue,
      abdominalPainValue,
      feverSymptomsValue,
      convulsionsValue,
      vomitingValue,
      reducedFetalMovementValue,

      pulsePressure,
      meanArterialPressure,
      highBp,
      severeBp,
      fever,
      severeFever,
      highBloodSugar,
      severeBloodSugar,
      dangerSymptomCount,
      preeclampsiaPattern,
      bleedingPainPattern,
      infectionPattern,
      reducedMovementLatePregnancy,
      highRiskHistoryCount,
    ];

    if (inputValues.length != _featureColumns.length) {
      throw Exception(
        'Invalid model input length. Expected ${_featureColumns.length} but got ${inputValues.length}',
      );
    }

    if (_scalerMean.length != inputValues.length ||
        _scalerScale.length != inputValues.length) {
      throw Exception(
        'Scaler metadata does not match input length. '
            'Input: ${inputValues.length}, '
            'Mean: ${_scalerMean.length}, '
            'Scale: ${_scalerScale.length}',
      );
    }

    final List<double> scaledInputValues = List<double>.generate(
      inputValues.length,
          (index) {
        return (inputValues[index] - _scalerMean[index]) / _scalerScale[index];
      },
    );

    final input = [scaledInputValues];

    final output = [
      [0.0, 0.0, 0.0]
    ];

    print('Raw input values: $inputValues');
    print('Scaled input values: $scaledInputValues');

    _interpreter!.run(input, output);

    final probabilities = List<double>.from(output[0]);
    final maxIndex = _getMaxIndex(probabilities);
    final confidence = probabilities[maxIndex];
    final riskLevel = _mapIndexToRiskLevel(maxIndex);

    final explanation = _buildRiskExplanation(
      riskLevel: riskLevel,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      temperatureC: temperatureC,
      bloodSugarMmolL: bloodSugarMmolL,
      gestationalAgeWeeks: gestationalAgeWeeks,
      previousPregnancyComplications: previousPregnancyComplications,
      previousPreeclampsia: previousPreeclampsia,
      previousGestationalDiabetes: previousGestationalDiabetes,
      previousStillbirth: previousStillbirth,
      previousPretermBirth: previousPretermBirth,
      previousCSection: previousCSection,
      headache: headache,
      dizziness: dizziness,
      blurredVision: blurredVision,
      swelling: swelling,
      bleeding: bleeding,
      abdominalPain: abdominalPain,
      feverSymptoms: feverSymptoms,
      convulsions: convulsions,
      vomiting: vomiting,
      reducedFetalMovement: reducedFetalMovement,
    );

    return MaternalPredictionResult(
      riskLevel: riskLevel,
      confidence: confidence,
      probabilities: probabilities,
      recommendation: _getRecommendation(riskLevel),
      possibleCauses: List<String>.from(explanation['possibleCauses']),
      possibleRisks: List<String>.from(explanation['possibleRisks']),
      actionMessage: explanation['actionMessage'],
    );
  }

  int _getMaxIndex(List<double> values) {
    int maxIndex = 0;
    double maxValue = values[0];

    for (int i = 1; i < values.length; i++) {
      if (values[i] > maxValue) {
        maxValue = values[i];
        maxIndex = i;
      }
    }

    return maxIndex;
  }

  String _mapIndexToRiskLevel(int index) {
    if (_targetClasses.isEmpty) {
      throw Exception('Target classes not loaded from metadata.');
    }

    if (index < 0 || index >= _targetClasses.length) {
      return 'UNKNOWN';
    }

    return _targetClasses[index];
  }

  String _getRecommendation(String riskLevel) {
    switch (riskLevel) {
      case 'HIGH_RISK':
        return 'High risk detected. Refer the mother to the nearest health facility urgently for further assessment.';
      case 'MEDIUM_RISK':
        return 'Moderate risk detected. Monitor closely and advise clinic review if symptoms persist or worsen.';
      case 'LOW_RISK':
        return 'Low risk detected. Continue routine home visit monitoring and health education.';
      default:
        return 'Unable to determine recommendation.';
    }
  }
  Map<String, dynamic> _buildRiskExplanation({
    required String riskLevel,
    required double systolicBp,
    required double diastolicBp,
    required double temperatureC,
    required double bloodSugarMmolL,
    required int gestationalAgeWeeks,
    required bool previousPregnancyComplications,
    required bool previousPreeclampsia,
    required bool previousGestationalDiabetes,
    required bool previousStillbirth,
    required bool previousPretermBirth,
    required bool previousCSection,
    required bool headache,
    required bool dizziness,
    required bool blurredVision,
    required bool swelling,
    required bool bleeding,
    required bool abdominalPain,
    required bool feverSymptoms,
    required bool convulsions,
    required bool vomiting,
    required bool reducedFetalMovement,
  }) {
    final List<String> possibleCauses = [];
    final List<String> possibleRisks = [];

    final bool highBp = systolicBp >= 140 || diastolicBp >= 90;
    final bool severeBp = systolicBp >= 160 || diastolicBp >= 110;
    final bool fever = temperatureC >= 38.0;
    final bool highBloodSugar = bloodSugarMmolL >= 11.1;

    if (severeBp) {
      possibleCauses.add('Very high blood pressure recorded.');
      possibleRisks.add('Possible severe hypertension in pregnancy.');
    } else if (highBp) {
      possibleCauses.add('High blood pressure recorded.');
      possibleRisks.add('Possible hypertension in pregnancy.');
    }

    if (highBp && (headache || blurredVision || swelling || dizziness)) {
      possibleCauses.add(
        'High blood pressure with symptoms such as headache, blurred vision, dizziness, or swelling.',
      );
      possibleRisks.add('Possible pre-eclampsia risk.');
    }

    if (convulsions) {
      possibleCauses.add('Convulsions were reported.');
      possibleRisks.add('Possible severe pregnancy danger sign.');
    }

    if (bleeding) {
      possibleCauses.add('Bleeding was reported.');
      possibleRisks.add('Possible pregnancy complication.');
    }

    if (abdominalPain && bleeding) {
      possibleCauses.add('Bleeding together with abdominal pain was reported.');
      possibleRisks.add('Possible serious pregnancy complication.');
    } else if (abdominalPain) {
      possibleCauses.add('Abdominal pain was reported.');
      possibleRisks.add('Possible pregnancy-related complication.');
    }

    if (fever || feverSymptoms) {
      possibleCauses.add('High temperature or fever symptoms were recorded.');
      possibleRisks.add('Possible maternal infection or fever-related risk.');
    }

    if (vomiting && feverSymptoms) {
      possibleCauses.add('Vomiting together with fever symptoms was reported.');
      possibleRisks.add('Possible infection or dehydration risk.');
    }

    if (highBloodSugar) {
      possibleCauses.add('High blood sugar level recorded.');
      possibleRisks.add('Possible gestational diabetes risk.');
    }

    if (reducedFetalMovement && gestationalAgeWeeks >= 20) {
      possibleCauses.add('Reduced fetal movement was reported.');
      possibleRisks.add('Possible fetal wellbeing concern.');
    }

    if (previousPreeclampsia) {
      possibleCauses.add('Previous history of pre-eclampsia.');
      possibleRisks.add('Increased risk of pre-eclampsia recurrence.');
    }

    if (previousGestationalDiabetes) {
      possibleCauses.add('Previous history of gestational diabetes.');
      possibleRisks.add('Increased risk of diabetes-related pregnancy complications.');
    }

    if (previousStillbirth) {
      possibleCauses.add('Previous history of stillbirth.');
      possibleRisks.add('Increased risk pregnancy history.');
    }

    if (previousPretermBirth) {
      possibleCauses.add('Previous history of preterm birth.');
      possibleRisks.add('Possible risk of another preterm birth.');
    }

    if (previousPregnancyComplications || previousCSection) {
      possibleCauses.add('Previous pregnancy complications or previous C-section recorded.');
      possibleRisks.add('Pregnancy may require closer monitoring.');
    }

    if (possibleCauses.isEmpty) {
      if (riskLevel == 'LOW_RISK') {
        possibleCauses.add('No major warning signs were detected from the information entered.');
        possibleRisks.add('No immediate major risk indicated by the entered data.');
      } else {
        possibleCauses.add('The model detected a risk pattern from the combined health indicators.');
        possibleRisks.add('Further clinical assessment may be needed.');
      }
    }

    String actionMessage;

    switch (riskLevel) {
      case 'HIGH_RISK':
        actionMessage = 'Refer the mother to the nearest clinic or health facility urgently.';
        break;
      case 'MEDIUM_RISK':
        actionMessage = 'Monitor closely and advise clinic review if symptoms persist or worsen.';
        break;
      case 'LOW_RISK':
        actionMessage = 'Continue routine monitoring and remind the mother to attend scheduled clinic visits.';
        break;
      default:
        actionMessage = 'Ask a healthcare professional to review this case.';
    }

    return {
      'possibleCauses': possibleCauses.toSet().toList(),
      'possibleRisks': possibleRisks.toSet().toList(),
      'actionMessage': actionMessage,
    };
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}