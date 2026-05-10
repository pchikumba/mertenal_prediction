class Mother {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dob;

  final int numberOfPregnancies;
  final int numberOfLiveBirths;
  final int numberOfMiscarriages;
  final bool previousCSection;
  final bool previousPregnancyComplications;

  Mother({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.numberOfPregnancies,
    required this.numberOfLiveBirths,
    required this.numberOfMiscarriages,
    required this.previousCSection,
    required this.previousPregnancyComplications,
  });

  String get fullName => '$firstName $lastName';

  int get age {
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
      'numberOfPregnancies': numberOfPregnancies,
      'numberOfLiveBirths': numberOfLiveBirths,
      'numberOfMiscarriages': numberOfMiscarriages,
      'previousCSection': previousCSection,
      'previousPregnancyComplications': previousPregnancyComplications,
    };
  }

  factory Mother.fromMap(Map data) {
    return Mother(
      id: data['id'],
      firstName: data['firstName'],
      lastName: data['lastName'],
      dob: DateTime.parse(data['dob']),
      numberOfPregnancies: data['numberOfPregnancies'] ?? 0,
      numberOfLiveBirths: data['numberOfLiveBirths'] ?? 0,
      numberOfMiscarriages: data['numberOfMiscarriages'] ?? 0,
      previousCSection: data['previousCSection'] ?? false,
      previousPregnancyComplications:
      data['previousPregnancyComplications'] ?? false,
    );
  }
}