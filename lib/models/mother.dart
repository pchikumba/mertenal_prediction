class Mother {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dob;

  // Model-related pregnancy history fields
  final int gravidity; // number of pregnancies
  final int parity; // number of live births

  final int numberOfMiscarriages;

  final bool previousPregnancyComplications;
  final bool previousPreeclampsia;
  final bool previousGestationalDiabetes;
  final bool previousStillbirth;
  final bool previousPretermBirth;
  final bool previousCSection;

  Mother({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.gravidity,
    required this.parity,
    required this.numberOfMiscarriages,
    required this.previousPregnancyComplications,
    required this.previousPreeclampsia,
    required this.previousGestationalDiabetes,
    required this.previousStillbirth,
    required this.previousPretermBirth,
    required this.previousCSection,
  });

  String get fullName => '$firstName $lastName';

  int get maternalAge {
    final today = DateTime.now();
    int calculatedAge = today.year - dob.year;

    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      calculatedAge--;
    }

    return calculatedAge;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dob': dob.toIso8601String(),

      'gravidity': gravidity,
      'parity': parity,
      'numberOfMiscarriages': numberOfMiscarriages,

      'previousPregnancyComplications': previousPregnancyComplications,
      'previousPreeclampsia': previousPreeclampsia,
      'previousGestationalDiabetes': previousGestationalDiabetes,
      'previousStillbirth': previousStillbirth,
      'previousPretermBirth': previousPretermBirth,
      'previousCSection': previousCSection,
    };
  }

  factory Mother.fromMap(Map data) {
    return Mother(
      id: data['id'],
      firstName: data['firstName'],
      lastName: data['lastName'],
      dob: DateTime.parse(data['dob']),

      gravidity: data['gravidity'] ?? data['numberOfPregnancies'] ?? 0,
      parity: data['parity'] ?? data['numberOfLiveBirths'] ?? 0,
      numberOfMiscarriages: data['numberOfMiscarriages'] ?? 0,

      previousPregnancyComplications:
      data['previousPregnancyComplications'] ?? false,
      previousPreeclampsia: data['previousPreeclampsia'] ?? false,
      previousGestationalDiabetes:
      data['previousGestationalDiabetes'] ?? false,
      previousStillbirth: data['previousStillbirth'] ?? false,
      previousPretermBirth: data['previousPretermBirth'] ?? false,
      previousCSection: data['previousCSection'] ?? false,
    );
  }
}