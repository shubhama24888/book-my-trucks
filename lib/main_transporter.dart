import 'package:flutter/material.dart';
import 'core/bmt_onboarding_flow.dart';
import 'core/bmt_suite_core.dart';

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: BmtBrandTheme.lightTheme(),
        home: BmtEntryGate(
          roleLabel: 'Transporter',
          accentColor: BmtBrandTheme.green,
          homeScreen: const BmtRoleShell(
            role: BmtRole.transporter,
            title: 'BMT Transporter',
          ),
        ),
      ),
    );
