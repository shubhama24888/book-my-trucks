import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/admin_panel.dart';
import 'screens/bmt_welcome_screen.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Book My Trucks - Admin',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const BmtWelcomeScreen(
        nextScreen: AdminPanelScreen(),
        appTagline: 'Book My Trucks - Admin',
      ),
    ),
  );
}
