import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/transporter_app.dart';
import 'screens/bmt_welcome_screen.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Book My Trucks - Transporter',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const BmtWelcomeScreen(
        nextScreen: TransporterAppScreen(),
        appTagline: 'Book My Trucks - Transporter',
      ),
    ),
  );
}
