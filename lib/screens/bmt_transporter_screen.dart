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

class BmtTransporterScreen extends StatefulWidget {
  const BmtTransporterScreen({super.key});

  @override
  State<BmtTransporterScreen> createState() => _BmtTransporterScreenState();
}

class _BmtTransporterScreenState extends State<BmtTransporterScreen> {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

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

  @override
  void dispose() {
    _firmNameCtrl.dispose();
    _gstCtrl.dispose();
    _otpVerifyCtrl.dispose();
    super.dispose();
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isHindi
              ? '${truck.truckNo} आपके फ़र्म के लिए लॉक हो गया।'
              : '${truck.truckNo} locked for $firm.',
        ),
      ),
    );
  }

  void _verifyDriverOtp(int index) {
    final truck = _fleet[index];
    if (_otpVerifyCtrl.text.trim() == truck.verificationOtp) {
      setState(() => truck.otpVerified = true);
      _otpVerifyCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? '${truck.assignedDriver} का OTP वेरिफ़िकेशन पूरा।'
                : 'Driver OTP verified.',
          ),
        ),
      );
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
          _isHindi ? 'BMT ट्रांसपोर्टर (Heavy Fleet)' : 'BMT Transporter',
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
          const SizedBox(height: 12),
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
                        child: Text(
                          _isHindi ? 'ट्रक फ़ाइनल करें' : 'Finalize Truck',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _verifyDriverOtp(i),
                        child: Text(
                          t.otpVerified
                              ? (_isHindi ? 'OTP वेरिफ़ाइड' : 'OTP Verified')
                              : (_isHindi ? 'OTP वेरिफ़ाई करें' : 'Verify OTP'),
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
