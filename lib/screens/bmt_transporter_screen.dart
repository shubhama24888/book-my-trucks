import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _HeavyFleetRecord {
  final String truckNo;
  final String type;
  final String maxCapacityLabel;
  String assignedDriver;
  String? lockedByTransporter;
  String verificationOtp;
  bool otpVerified;

  _HeavyFleetRecord({
    required this.truckNo,
    required this.type,
    required this.maxCapacityLabel,
    required this.assignedDriver,
    required this.verificationOtp,
    this.lockedByTransporter,
    this.otpVerified = false,
  });
}

class _TransporterBooking {
  final String id;
  final String truckNo;
  final String route;
  final String material;
  final int fare;
  final int commission;
  final String source; // 'Direct Fleet' (₹0) | 'Customer App' (Commission)
  String status;

  _TransporterBooking({
    required this.id,
    required this.truckNo,
    required this.route,
    required this.material,
    required this.fare,
    required this.commission,
    required this.source,
    required this.status,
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
  static const String _adminUpiId = 'bookmytrucks@upi';

  bool _isHindi = true;
  final _firmNameCtrl = TextEditingController(text: 'Shekhawati Fleet Co.');
  final _gstCtrl = TextEditingController(text: '08AABCM1234F1Z5');
  final _otpVerifyCtrl = TextEditingController();

  final List<_HeavyFleetRecord> _fleet = [
    _HeavyFleetRecord(
      truckNo: 'RJ23GA4412',
      type: 'Eicher 17ft',
      maxCapacityLabel: '10 Ton',
      assignedDriver: 'Ramesh Gurjar',
      verificationOtp: '4829',
      lockedByTransporter: 'Shekhawati Fleet Co.',
      otpVerified: true,
    ),
    _HeavyFleetRecord(
      truckNo: 'RJ14GC8891',
      type: 'Truck (10 Wheel)',
      maxCapacityLabel: '32 Ton',
      assignedDriver: 'Suresh Yadav',
      verificationOtp: '7314',
      lockedByTransporter: 'Other Transporter',
    ),
    _HeavyFleetRecord(
      truckNo: 'RJ23GE9021',
      type: 'Eicher 19ft',
      maxCapacityLabel: '14 Ton',
      assignedDriver: 'Vikram Jat',
      verificationOtp: '5512',
    ),
  ];

  final List<_TransporterBooking> _bookings = [
    _TransporterBooking(
      id: 'BMT-601',
      truckNo: 'RJ23GA4412',
      route: 'Neem Ka Thana -> Jaipur',
      material: 'TMT Sariya',
      fare: 10500,
      commission: 500,
      source: 'Customer App',
      status: 'Approved',
    ),
  ];

  @override
  void dispose() {
    _firmNameCtrl.dispose();
    _gstCtrl.dispose();
    _otpVerifyCtrl.dispose();
    super.dispose();
  }

  int _commissionDue() {
    return _bookings
        .where((b) => b.source == 'Customer App')
        .fold(0, (sum, b) => sum + b.commission);
  }

  String _truckQrRef(String truckNo) => 'BMT-TRP-${truckNo.toUpperCase()}';

  Future<void> _showPersonalQrDialog(String truckNo) async {
    final due = _commissionDue();
    final ref = _truckQrRef(truckNo);
    final upiLink =
        'upi://pay?pa=$_adminUpiId&pn=BookMyTrucks&am=$due&cu=INR&tn=$ref';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _isHindi ? 'ट्रक कमीशन QR ($truckNo)' : 'Truck Commission QR ($truckNo)',
          style: const TextStyle(color: _plum, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 164,
              height: 164,
              decoration: BoxDecoration(
                color: _softPlum,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _plum, width: 2),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.qr_code_2_rounded, size: 102, color: _plum),
            ),
            const SizedBox(height: 10),
            Text('Ref: $ref', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              _isHindi
                  ? 'सिर्फ़ Customer App लोड्स का कमीशन: ₹$due (Direct Fleet बुकिंग: ₹0)'
                  : 'Customer App Commission Due: ₹$due (Direct Fleet: ₹0)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _plum, fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: upiLink));
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isHindi ? 'UPI लिंक कॉपी हो गया।' : 'UPI link copied.'),
                ),
              );
            },
            child: Text(_isHindi ? 'लिंक कॉपी' : 'Copy Link'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _plum,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_isHindi ? 'बंद करें' : 'Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openDirectFleetBookingDialog() async {
    final firm = _firmNameCtrl.text.trim();
    final ownTrucks = _fleet
        .where((t) => t.lockedByTransporter == firm)
        .map((t) => t.truckNo)
        .toList();

    if (ownTrucks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? 'पहले अपनी किसी गाड़ी को लॉक/फ़ाइनल करें।'
                : 'Lock at least one truck first.',
          ),
        ),
      );
      return;
    }

    String selectedTruck = ownTrucks.first;
    final pickupCtrl = TextEditingController(text: 'Neem Ka Thana');
    final dropCtrl = TextEditingController(text: 'Jaipur');
    final materialCtrl = TextEditingController(text: 'TMT Sariya');
    final fareCtrl = TextEditingController(text: '9800');

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            _isHindi
                ? 'डायरेक्ट फ़ोन बुकिंग (₹0 कमीशन)'
                : 'Direct Fleet Booking (₹0 Comm.)',
            style: const TextStyle(color: _plum, fontWeight: FontWeight.w900),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedTruck,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'अपनी गाड़ी चुनें' : 'Select Own Truck',
                    border: const OutlineInputBorder(),
                  ),
                  items: ownTrucks
                      .map((tr) => DropdownMenuItem(value: tr, child: Text(tr)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedTruck = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pickupCtrl,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'पिकअप' : 'Pickup',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dropCtrl,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'ड्रॉप' : 'Drop',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: materialCtrl,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'मटेरियल' : 'Material',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: fareCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'भाड़ा (₹)' : 'Fare (₹)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _softPlum,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _isHindi
                        ? 'यह आपकी खुद की फ़ोन बुकिंग है — कमीशन: ₹0।'
                        : 'Direct transporter booking — Commission: ₹0.',
                    style: const TextStyle(
                      color: _plum,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(_isHindi ? 'रद्द करें' : 'Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _plum,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final fareVal = int.tryParse(fareCtrl.text.trim()) ?? 0;
                final newId = 'DIR-${100 + _bookings.length}';
                setState(() {
                  _bookings.insert(
                    0,
                    _TransporterBooking(
                      id: newId,
                      truckNo: selectedTruck,
                      route: '${pickupCtrl.text.trim()} -> ${dropCtrl.text.trim()}',
                      material: materialCtrl.text.trim(),
                      fare: fareVal,
                      commission: 0,
                      source: 'Direct Fleet',
                      status: 'Booked',
                    ),
                  );
                });
                Navigator.of(ctx).pop();
              },
              child: Text(_isHindi ? 'बुक करें (₹0 कमीशन)' : 'Book (₹0 Comm.)'),
            ),
          ],
        ),
      ),
    );

    pickupCtrl.dispose();
    dropCtrl.dispose();
    materialCtrl.dispose();
    fareCtrl.dispose();
  }

  void _lockTruck(int index) {
    final firm = _firmNameCtrl.text.trim().isEmpty
        ? 'Active Transporter'
        : _firmNameCtrl.text.trim();
    final truck = _fleet[index];

    if (truck.lockedByTransporter != null &&
        truck.lockedByTransporter != firm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? '${truck.truckNo} पहले से दूसरे ट्रांसपोर्टर से लॉक है।'
                : '${truck.truckNo} is already locked by another transporter.',
          ),
        ),
      );
      return;
    }

    setState(() => truck.lockedByTransporter = firm);
  }

  void _verifyDriverOtp(int index) {
    final truck = _fleet[index];
    if (_otpVerifyCtrl.text.trim() == truck.verificationOtp) {
      setState(() => truck.otpVerified = true);
      _otpVerifyCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? 'गलत OTP (सही OTP: ${truck.verificationOtp})'
                : 'Wrong OTP (${truck.verificationOtp})',
          ),
        ),
      );
    }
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

    final firm = _firmNameCtrl.text.trim().isEmpty
        ? 'Active Transporter'
        : _firmNameCtrl.text.trim();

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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _plum,
        foregroundColor: Colors.white,
        onPressed: _openDirectFleetBookingDialog,
        icon: const Icon(Icons.add_road_rounded),
        label: Text(_isHindi ? 'डायरेक्ट बुकिंग (₹0)' : 'Direct Book (₹0)'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _softPlum,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD5BED8)),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _firmNameCtrl,
                  decoration: InputDecoration(
                    labelText: _isHindi ? 'ट्रांसपोर्टर फ़र्म का नाम' : 'Firm Name',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _gstCtrl,
                  decoration: InputDecoration(
                    labelText: 'GSTIN',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _otpVerifyCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              counterText: '',
              labelText: _isHindi
                  ? 'ड्राइवर वेरिफ़िकेशन OTP दर्ज करें'
                  : 'Enter Driver Verification OTP',
              prefixIcon: const Icon(Icons.lock_person_rounded, color: _plum),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _isHindi ? 'मेरी गाड़ियाँ (1 ट्रक = 1 ट्रांसपोर्टर)' : 'Heavy Fleet Trucks',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const SizedBox(height: 8),
          ...List.generate(_fleet.length, (i) {
            final t = _fleet[i];
            final lockedByOther =
                t.lockedByTransporter != null && t.lockedByTransporter != firm;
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
                      Text(
                        '${t.truckNo} · ${t.type}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                      ),
                      Text(
                        lockedByOther
                            ? 'Locked'
                            : (t.lockedByTransporter == null ? 'Open' : 'Yours'),
                        style: TextStyle(
                          color: lockedByOther ? Colors.red : _plum,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Capacity: ${t.maxCapacityLabel} · Driver: ${t.assignedDriver} · OTP: ${t.verificationOtp}',
                    style: const TextStyle(color: Color(0xFF4B5563), fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: lockedByOther ? null : () => _lockTruck(i),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _plum,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_isHindi ? 'ट्रक फ़ाइनल' : 'Lock Truck'),
                      ),
                      OutlinedButton(
                        onPressed: () => _verifyDriverOtp(i),
                        child: Text(t.otpVerified ? 'OTP Verified' : 'Verify OTP'),
                      ),
                      if (t.lockedByTransporter == firm)
                        OutlinedButton.icon(
                          onPressed: () => _showPersonalQrDialog(t.truckNo),
                          icon: const Icon(Icons.qr_code_rounded, size: 16),
                          label: const Text('Personal QR'),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          Text(
            _isHindi ? 'बुकिंग व कमीशन स्टेटमेंट' : 'Bookings & Commission Ledger',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          const SizedBox(height: 8),
          ..._bookings.map((b) {
            final isDirect = b.source == 'Direct Fleet';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDirect ? const Color(0xFFF0FDF4) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDirect ? const Color(0xFFBBF7D0) : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${b.id} · ${b.truckNo} · ${b.source}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                        Text(
                          '${b.route} (${b.material})',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('₹${b.fare}', style: const TextStyle(fontWeight: FontWeight.w900)),
                      Text(
                        isDirect ? 'Comm: ₹0' : 'Comm: ₹${b.commission}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDirect ? const Color(0xFF15803D) : _plum,
                        ),
                      ),
                    ],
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
