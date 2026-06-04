class HomeVisit {
  final String id;
  final String motherId;
  final DateTime visitDate;

  // Model clinical fields
  final int gestationalAgeWeeks;
  final int systolicBp;
  final int diastolicBp;
  final double temperatureC;
  final double bloodSugarMmolL;

  // Model symptom fields
  final bool headache;
  final bool dizziness;
  final bool blurredVision;
  final bool swelling;
  final bool bleeding;
  final bool abdominalPain;
  final bool feverSymptoms;
  final bool convulsions;
  final bool vomiting;
  final bool reducedFetalMovement;

// Prediction result fields
  final String riskLevel;
  final double confidence;
  final String recommendation;

// Explanation fields
  final List<String> possibleCauses;
  final List<String> possibleRisks;
  final String actionMessage;

  HomeVisit({
    required this.id,
    required this.motherId,
    required this.visitDate,
    required this.gestationalAgeWeeks,
    required this.systolicBp,
    required this.diastolicBp,
    required this.temperatureC,
    required this.bloodSugarMmolL,
    //required this.hemoglobinGdl,
    required this.headache,
    required this.dizziness,
    required this.blurredVision,
    required this.swelling,
    required this.bleeding,
    required this.abdominalPain,
    required this.feverSymptoms,
    required this.convulsions,
    required this.vomiting,
    required this.reducedFetalMovement,
    required this.riskLevel,
    required this.confidence,
    required this.recommendation,
    required this.possibleCauses,
    required this.possibleRisks,
    required this.actionMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'motherId': motherId,
      'visitDate': visitDate.toIso8601String(),

      'gestationalAgeWeeks': gestationalAgeWeeks,
      'systolicBp': systolicBp,
      'diastolicBp': diastolicBp,
      'temperatureC': temperatureC,
      'bloodSugarMmolL': bloodSugarMmolL,

      'headache': headache,
      'dizziness': dizziness,
      'blurredVision': blurredVision,
      'swelling': swelling,
      'bleeding': bleeding,
      'abdominalPain': abdominalPain,
      'feverSymptoms': feverSymptoms,
      'convulsions': convulsions,
      'vomiting': vomiting,
      'reducedFetalMovement': reducedFetalMovement,

      'riskLevel': riskLevel,
      'confidence': confidence,
      'recommendation': recommendation,
      'possibleCauses': possibleCauses,
      'possibleRisks': possibleRisks,
      'actionMessage': actionMessage,
    };
  }

  factory HomeVisit.fromMap(Map data) {
    return HomeVisit(
      id: data['id'],
      motherId: data['motherId'],
      visitDate: DateTime.parse(data['visitDate']),

      gestationalAgeWeeks: data['gestationalAgeWeeks'] ?? 0,
      systolicBp: data['systolicBp'] ?? 0,
      diastolicBp: data['diastolicBp'] ?? 0,

      temperatureC: _toDouble(data['temperatureC'] ?? data['temperature']),
      bloodSugarMmolL:
      _toDouble(data['bloodSugarMmolL'] ?? data['bloodSugar']),
     // hemoglobinGdl: _toDouble(data['hemoglobinGdl']),

      headache: data['headache'] ?? false,
      dizziness: data['dizziness'] ?? false,
      blurredVision: data['blurredVision'] ?? false,
      swelling: data['swelling'] ?? false,
      bleeding: data['bleeding'] ?? false,
      abdominalPain: data['abdominalPain'] ?? false,
      feverSymptoms: data['feverSymptoms'] ?? false,
      convulsions: data['convulsions'] ?? false,
      vomiting: data['vomiting'] ?? false,
      reducedFetalMovement: data['reducedFetalMovement'] ?? false,

      riskLevel: data['riskLevel'] ?? 'UNKNOWN',
      confidence: _toDouble(data['confidence']),
      recommendation: data['recommendation'] ?? '',
      possibleCauses: _toStringList(data['possibleCauses']),
      possibleRisks: _toStringList(data['possibleRisks']),
      actionMessage: data['actionMessage'] ?? data['recommendation'] ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static List<String> _toStringList(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }

    return [];
  }
}