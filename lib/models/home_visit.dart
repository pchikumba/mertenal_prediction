class HomeVisit {
  final String id;
  final String motherId;
  final DateTime visitDate;

  final int systolicBp;
  final int diastolicBp;
  final double temperature;
  final double bloodSugar;
  final int gestationalAgeWeeks;

  final bool headache;
  final bool dizziness;
  final bool bleeding;
  final bool swelling;
  final bool abdominalPain;

  final String riskLevel;
  final String recommendation;

  HomeVisit({
    required this.id,
    required this.motherId,
    required this.visitDate,
    required this.systolicBp,
    required this.diastolicBp,
    required this.temperature,
    required this.bloodSugar,
    required this.gestationalAgeWeeks,
    required this.headache,
    required this.dizziness,
    required this.bleeding,
    required this.swelling,
    required this.abdominalPain,
    required this.riskLevel,
    required this.recommendation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'motherId': motherId,
      'visitDate': visitDate.toIso8601String(),
      'systolicBp': systolicBp,
      'diastolicBp': diastolicBp,
      'temperature': temperature,
      'bloodSugar': bloodSugar,
      'gestationalAgeWeeks': gestationalAgeWeeks,
      'headache': headache,
      'dizziness': dizziness,
      'bleeding': bleeding,
      'swelling': swelling,
      'abdominalPain': abdominalPain,
      'riskLevel': riskLevel,
      'recommendation': recommendation,
    };
  }

  factory HomeVisit.fromMap(Map data) {
    return HomeVisit(
      id: data['id'],
      motherId: data['motherId'],
      visitDate: DateTime.parse(data['visitDate']),
      systolicBp: data['systolicBp'],
      diastolicBp: data['diastolicBp'],
      temperature: data['temperature'],
      bloodSugar: data['bloodSugar'],
      gestationalAgeWeeks: data['gestationalAgeWeeks'],
      headache: data['headache'] ?? false,
      dizziness: data['dizziness'] ?? false,
      bleeding: data['bleeding'] ?? false,
      swelling: data['swelling'] ?? false,
      abdominalPain: data['abdominalPain'] ?? false,
      riskLevel: data['riskLevel'],
      recommendation: data['recommendation'],
    );
  }
}