import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/driver_app.dart';
import 'screens/bmt_welcome_screen.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Book My Trucks - Driver',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const BmtWelcomeScreen(
        nextScreen: DriverAppScreen(),
        appTagline: 'Book My Trucks - Driver',
      ),
    ),
  );
}
