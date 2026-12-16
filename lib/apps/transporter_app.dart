import 'package:flutter/material.dart';
import '../core/bmt_theme.dart';

class TransporterAppScreen extends StatelessWidget {
  const TransporterAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: BmtStore.instance,
      builder: (context, _) {
        final heavyList = BmtStore.instance.bookings.where((b) => b.category == 'Heavy').toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Book my Trucks — Transporter', style: TextStyle(fontWeight: FontWeight.bold))),
          body: ListView.builder(
            itemCount: heavyList.length,
            itemBuilder: (context, i) {
              final b = heavyList[i];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text('${b.id} • ${b.vehicleName} • ₹${b.fare}'),
                  subtitle: Text('Material: ${b.material} | Weight: ${b.weight}\nBill No.: ${b.invoiceNo.isEmpty ? 'Not Set' : b.invoiceNo}'),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: BmtColors.primaryPlum, foregroundColor: Colors.white),
                    onPressed: () => BmtStore.instance.updateBooking(
                      b.id,
                      transporterName: 'शेखावाटी रोडलाइंस',
                      invoiceNo: 'INV-${200 + i}',
                      status: 'Transporter Assigned',
                    ),
                    child: const Text('Set Bill'),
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
