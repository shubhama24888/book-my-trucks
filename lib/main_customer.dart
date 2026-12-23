import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/bmt_onboarding_flow.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  } catch (_) {}

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // अगर Firebase init में दिक्कत आए तो BmtEntryGate अपना fallback/चेक संभालेगा
  }

  runZonedGuarded(() {
    runApp(const BookMyTrucksCustomerApp());
  }, (_, __) {});
}

class BookMyTrucksCustomerApp extends StatelessWidget {
  const BookMyTrucksCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookMyTrucks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const BmtEntryGate(
        roleLabel: 'Customer',
        homeScreen: BmtRoleHomeScreen(
          title: 'Book My Trucks User',
          subtitle: 'Light vehicles to heavy trucks booking ready',
          accentColor: Color(0xFF2D1B4E),
        ),
      ),
    );
  }
}

class BmtRoleHomeScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;

  const BmtRoleHomeScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ValueListenableBuilder<String>(
              valueListenable: BmtLanguageController.lang,
              builder: (_, currentLang, __) {
                final isHindi = currentLang == 'hi';
                final localizedSubtitle = isHindi
                    ? 'हल्के वाहनों से भारी ट्रकों तक की बुकिंग तैयार'
                    : subtitle;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BmtLogoLangHeader(
                      accentColor: accentColor,
                      logoHeight: 46,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      localizedSubtitle,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
