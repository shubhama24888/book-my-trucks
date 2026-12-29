import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _FleetTruck {
  final String truckNo;
  final String type;
  final String driverName;
  final String status;
  final String rateCard;

  const _FleetTruck({
    required this.truckNo,
    required this.type,
    required this.driverName,
    required this.status,
    required this.rateCard,
  });
}

class BmtTransporterScreen extends StatefulWidget {
  const BmtTransporterScreen({super.key});

  @override
  State<BmtTransporterScreen> createState() => _BmtTransporterScreenState();
}

class _BmtTransporterScreenState extends State<BmtTransporterScreen> {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  bool _isHindi = true;
  final _quoteCtrl = TextEditingController(text: '10480');
  final _gstCtrl = TextEditingController(text: '08AABCM1234F1Z5');

  final List<_FleetTruck> _fleet = [
    const _FleetTruck(
      truckNo: 'RJ-23-GA-4412',
      type: '17ft Truck (Heavy)',
      driverName: 'Ramesh Gurjar',
      status: 'Assigned · BMT-501',
      rateCard: '₹4,200 + ₹50/KM',
    ),
    const _FleetTruck(
      truckNo: 'RJ-14-GC-8891',
      type: '22ft Multi-Axle',
      driverName: 'Suresh Yadav',
      status: 'Available',
      rateCard: '₹6,500 + ₹68/KM',
    ),
  ];

  @override
  void dispose() {
    _quoteCtrl.dispose();
    _gstCtrl.dispose();
    super.dispose();
  }

  void _assignDriver(int index) {
    setState(() {
      final old = _fleet[index];
      _fleet[index] = _FleetTruck(
        truckNo: old.truckNo,
        type: old.type,
        driverName: old.driverName,
        status: 'Dispatched · Quote ₹${_quoteCtrl.text}',
        rateCard: old.rateCard,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isHindi
              ? '${_fleet[index].truckNo} के लिए कोट/ड्राइवर अपडेट हुआ।'
              : 'Quote & driver updated for ${_fleet[index].truckNo}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        elevation: 0.5,
        title: Text(
          _isHindi ? 'BMT ट्रांसपोर्टर' : 'BMT Transporter',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => setState(() => _isHindi = !_isHindi),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _softPlum,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD5BED8)),
                ),
                child: Text(
                  _isHindi ? 'हि / EN' : 'EN / हि',
                  style: const TextStyle(
                    color: _plum,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _softPlum,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD5BED8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isHindi ? 'फ़्लीट और भाड़ा कोटेशन' : 'Fleet & Fare Quote',
                  style: const TextStyle(color: _plum, fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _quoteCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: _isHindi ? 'भाड़ा कोट (₹)' : 'Quote (₹)',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _gstCtrl,
                        decoration: InputDecoration(
                          labelText: 'GSTIN',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_fleet.length, (i) {
            final t = _fleet[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.truckNo, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      Text(t.status, style: const TextStyle(color: _plum, fontWeight: FontWeight.w700, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${t.type} · ${t.rateCard}', style: const TextStyle(color: Color(0xFF4B5563))),
                  Text('Driver: ${t.driverName}', style: const TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => _assignDriver(i),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _plum,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_isHindi ? 'ड्राइवर व कोट भेजें' : 'Dispatch Driver & Quote'),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
