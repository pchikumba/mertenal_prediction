import 'package:hive_flutter/hive_flutter.dart';
import '../models/mother.dart';
import '../models/home_visit.dart';

class LocalStorageService {
  static const String mothersBox = 'mothers';
  static const String visitsBox = 'home_visits';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(mothersBox);
    await Hive.openBox(visitsBox);
  }

  static Box get _mothers => Hive.box(mothersBox);
  static Box get _visits => Hive.box(visitsBox);

  static Future<void> saveMother(Mother mother) async {
    await _mothers.put(mother.id, mother.toMap());
  }

  static List<Mother> getMothers() {
    return _mothers.values
        .map((data) => Mother.fromMap(Map<String, dynamic>.from(data)))
        .toList();
  }

  static Future<void> saveHomeVisit(HomeVisit visit) async {
    await _visits.put(visit.id, visit.toMap());
  }

  static List<HomeVisit> getVisitsByMother(String motherId) {
    return _visits.values
        .map((data) => HomeVisit.fromMap(Map<String, dynamic>.from(data)))
        .where((visit) => visit.motherId == motherId)
        .toList();
  }
}