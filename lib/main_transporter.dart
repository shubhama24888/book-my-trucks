import 'dart:async';
import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';
import 'screens/transporter_home_sketch_screen.dart';

void main() {
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const BookMyTrucksTransporterApp());
  }, (_, __) {});
}

class BookMyTrucksTransporterApp extends StatelessWidget {
  const BookMyTrucksTransporterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book My Trucks Transporter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      home: const BmtEntryGate(
        roleLabel: 'Transporter',
        homeScreen: TransporterHomeSketchScreen(),
      ),
    );
  }
}
