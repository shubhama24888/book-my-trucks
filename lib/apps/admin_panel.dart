import 'package:flutter/material.dart';
import '../core/bmt_theme.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});
  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  String filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: BmtStore.instance,
      builder: (context, _) {
        final items = filter == 'ALL'
            ? BmtStore.instance.bookings
            : BmtStore.instance.bookings.where((b) => b.category == filter).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Book my Trucks — Admin', style: TextStyle(fontWeight: FontWeight.bold))),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'ALL', label: Text('All')),
                    ButtonSegment(value: 'Heavy', label: Text('Heavy')),
                    ButtonSegment(value: 'Light', label: Text('Light')),
                  ],
                  selected: {filter},
                  onSelectionChanged: (s) => setState(() => filter = s.first),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final b = items[i];
                    return ListTile(
                      title: Text('[${b.category}] ${b.id} • ${b.vehicleName} — ₹${b.fare}'),
                      subtitle: Text('Status: ${b.status} | Driver: ${b.driverName.isEmpty ? '-' : b.driverName}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.block, color: Colors.red),
                        onPressed: () => BmtStore.instance.updateBooking(b.id, status: 'Blocked'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
