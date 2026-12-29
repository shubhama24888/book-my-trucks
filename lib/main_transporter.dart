import 'package:flutter/material.dart';

import 'core/bmt_onboarding_flow.dart';
import 'core/bmt_suite_core.dart';
import 'screens/bmt_transporter_screen.dart';

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: BmtBrandTheme.lightTheme(),
        home: const BmtEntryGate(
          roleLabel: 'Transporter',
          accentColor: Color(0xFF4A154B),
          homeScreen: BmtTransporterScreen(),
        ),
      ),
    );
