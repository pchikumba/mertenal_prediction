import 'package:flutter/material.dart';
import 'screens/landing_page.dart';
import 'services/local_storage_service.dart';
import 'services/maternal_health_ai_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalStorageService.init();
  await MaternalHealthAiService().loadModel();

  runApp(const MaternalRiskApp());
}

class MaternalRiskApp extends StatelessWidget {
  const MaternalRiskApp({super.key});

  @override

  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maternal Risk App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const LandingPage(),
    );
  }
}