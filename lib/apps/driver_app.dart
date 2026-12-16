import 'package:flutter/material.dart';
import '../core/bmt_theme.dart';

class DriverAppScreen extends StatefulWidget {
  const DriverAppScreen({super.key});
  @override
  State<DriverAppScreen> createState() => _DriverAppScreenState();
}

class _DriverAppScreenState extends State<DriverAppScreen> {
  bool onDuty = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: BmtStore.instance,
      builder: (context, _) {
        final list = BmtStore.instance.bookings;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Book my Trucks — Driver', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              Switch(value: onDuty, onChanged: (v) => setState(() => onDuty = v)),
            ],
          ),
          body: ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final b = list[i];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text('${b.id} • ${b.vehicleName} • ₹${b.fare}'),
                  subtitle: Text('${b.pickup} → ${b.drops.join(', ')}\nStatus: ${b.status} | OTP: ${b.otp}\n${b.tollRule}'),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: BmtColors.primaryPlum, foregroundColor: Colors.white),
                    onPressed: () => BmtStore.instance.updateBooking(
                      b.id,
                      status: b.status == 'Pending' ? 'Accepted' : 'In Transit',
                      driverName: 'रामसिंह यादव',
                    ),
                    child: Text(b.status == 'Pending' ? 'Accept' : 'Start Trip'),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
