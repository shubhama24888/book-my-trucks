import 'package:flutter/material.dart';
import 'core/bmt_theme.dart';
import 'apps/customer_app.dart';
import 'apps/driver_app.dart';
import 'apps/transporter_app.dart';
import 'apps/admin_panel.dart';

void main() {
  runApp(const BookMyTrucksRootApp());
}

class BookMyTrucksRootApp extends StatelessWidget {
  const BookMyTrucksRootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book my Trucks',
      debugShowCheckedModeBanner: false,
      theme: bmtTheme(),
      home: const RoleSwitcherHome(),
    );
  }
}

class RoleSwitcherHome extends StatefulWidget {
  const RoleSwitcherHome({super.key});
  @override
  State<RoleSwitcherHome> createState() => _RoleSwitcherHomeState();
}

class _RoleSwitcherHomeState extends State<RoleSwitcherHome> {
  int _index = 0;

  final List<Widget> _pages = const [
    CustomerAppScreen(),
    DriverAppScreen(),
    TransporterAppScreen(),
    AdminPanelScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: 'Customer'),
          NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Driver'),
          NavigationDestination(icon: Icon(Icons.business), label: 'Transporter'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }
}
