import 'package:flutter/material.dart';
import '../core/bmt_theme.dart';

class CustomerAppScreen extends StatefulWidget {
  const CustomerAppScreen({super.key});
  @override
  State<CustomerAppScreen> createState() => _CustomerAppScreenState();
}

class _CustomerAppScreenState extends State<CustomerAppScreen> {
  String category = 'Heavy';
  String selectedVehicle = 'Eicher / Canter (19 feet)';
  String selectedBody = 'Open Body';
  String selectedMaterial = 'Iron Sheets or Bars or Scraps';
  final pickupCtrl = TextEditingController(text: 'शाहपुरा रोड, नीम का थाना');
  final List<TextEditingController> dropCtrls = [
    TextEditingController(text: 'विश्वकर्मा इंडस्ट्रियल एरिया, जयपुर')
  ];
  final kmCtrl = TextEditingController(text: '112');
  final weightCtrl = TextEditingController(text: '7 Tons');
  final gstCtrl = TextEditingController(text: '08AABCM1234F1Z5');

  final List<String> lightVehicles = [
    'APE (3 Wheeler)',
    'Tata ACE / Tempo (4W)',
    'Pickup (4 Wheeler)',
    'Tata 407 (4 Wheeler)',
  ];

  final List<String> heavyVehicles = [
    'Eicher / Canter (14 feet)',
    'Eicher / Canter (17 feet)',
    'Eicher / Canter (19 feet)',
    'Truck (6 Wheel)',
    'Truck (10 Wheel)',
    'Truck (12 Wheel)',
    'Truck (14 Wheel)',
    'Truck (16 Wheel)',
    'Trailer (14 Wheel)',
    'Trailer (18 Wheel)',
    'Trailer (22 Wheel)',
    'Container (20 feet)',
    'Container (32 feet)',
    'Container (40 feet)',
    'Dumper',
    'Refrigerated / AC Container',
    'Low Bed Trailer',
    'Semi Low Bed Trailer',
  ];

  final List<String> materials = [
    'Iron Sheets or Bars or Scraps',
    'Building Materials',
    'Cement',
    'Granites / Marbles',
    'Stones / Tiles',
    'Solar Products',
    'Engineering Goods',
    'Auto Parts',
    'Chemicals',
    'Coal & Ash',
    'Rice or Wheat or Agriculture Products',
    'Machinery New or Old',
    'Others',
  ];

  void _bookTruck() {
    final km = double.tryParse(kmCtrl.text) ?? 100;
    final fare = (km * (category == 'Heavy' ? 60 : 25) + 400).round();
    final otp = (1000 + (DateTime.now().millisecondsSinceEpoch % 8999)).toString();

    BmtStore.instance.addBooking(
      BmtBooking(
        id: 'BMT-${1000 + BmtStore.instance.bookings.length + 43}',
        pickup: pickupCtrl.text.trim(),
        drops: dropCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList(),
        approxKm: km,
        category: category,
        vehicleName: selectedVehicle,
        bodyType: selectedBody,
        material: category == 'Heavy' ? selectedMaterial : 'Light Load',
        weight: weightCtrl.text.trim(),
        gstNo: category == 'Heavy' ? gstCtrl.text.trim() : '',
        tollRule: category == 'Heavy'
            ? 'Toll Paid by Driver (Heavy Vehicle)'
            : 'Toll & Parking Paid by Customer (Light Vehicle)',
        fare: fare,
        otp: otp,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('बुकिंग हो गई! किराया: ₹$fare | OTP: $otp')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = category == 'Heavy' ? heavyVehicles : lightVehicles;
    if (!list.contains(selectedVehicle)) selectedVehicle = list.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Book my Trucks — Customer', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextField(controller: pickupCtrl, decoration: const InputDecoration(labelText: 'Pickup Point', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          ...dropCtrls.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: e.value,
                  decoration: InputDecoration(labelText: 'Drop Point ${e.key + 1}', border: const OutlineInputBorder()),
                ),
              )),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => dropCtrls.add(TextEditingController())),
                icon: const Icon(Icons.add),
                label: const Text('Add Drop'),
              ),
              const Spacer(),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'KM', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Light', label: Text('Light (1-4)')),
              ButtonSegment(value: 'Heavy', label: Text('Heavy (5-25)')),
            ],
            selected: {category},
            onSelectionChanged: (s) => setState(() => category = s.first),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedVehicle,
            items: list.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => selectedVehicle = v!),
            decoration: const InputDecoration(labelText: 'Vehicle Type', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedBody,
            items: const ['Half Body', 'Full Body', 'Close Body', 'Open Body', 'Flat Bed']
                .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                .toList(),
            onChanged: (v) => setState(() => selectedBody = v!),
            decoration: const InputDecoration(labelText: 'Body Type', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight', border: OutlineInputBorder())),
          if (category == 'Heavy') ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedMaterial,
              items: materials.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => selectedMaterial = v!),
              decoration: const InputDecoration(labelText: 'Material (Heavy Only)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(controller: gstCtrl, decoration: const InputDecoration(labelText: 'GST No. (Business)', border: OutlineInputBorder())),
          ],
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BmtColors.primaryPlum,
              foregroundColor: BmtColors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _bookTruck,
            child: const Text('BOOK TRUCK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
