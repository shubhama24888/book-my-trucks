import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/admin_panel.dart';

void main() {
  runApp(MaterialApp(
    title: 'Book my Trucks - Admin',
    debugShowCheckedModeBanner: false,
    theme: bmtTheme(),
    home: const AdminPanelScreen(),
  ));
}
