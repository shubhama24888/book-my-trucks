import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _DriverLoad {
  final String bookingId;
  final String route;
  final String vehicle;
  final String material;
  final String payout;
  final String otp;
  final String status;

  const _DriverLoad({
    required this.bookingId,
    required this.route,
    required this.vehicle,
    required this.material,
    required this.payout,
    required this.otp,
    required this.status,
  });
}

class BmtDriverScreen extends StatefulWidget {
  const BmtDriverScreen({super.key});

  @override
  State<BmtDriverScreen> createState() => _BmtDriverScreenState();
}

class _BmtDriverScreenState extends State<BmtDriverScreen> {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  bool _isHindi = true;
  bool _isOnline = true;
  bool _gpsSharing = true;
  final _otpCtrl = TextEditingController();

  final List<_DriverLoad> _loads = [
    const _DriverLoad(
      bookingId: 'BMT-501',
      route: 'Neem Ka Thana -> Jaipur',
      vehicle: '17ft Truck',
      material: 'TMT Sariya · 12T',
      payout: '₹9,100',
      otp: '4829',
      status: 'Assigned',
    ),
    const _DriverLoad(
      bookingId: 'BMT-504',
      route: 'Neem Ka Thana -> Sikar',
      vehicle: '3W Cargo',
      material: 'Cement · 1.5T',
      payout: '₹1,850',
      otp: '6194',
      status: 'New Request',
    ),
  ];

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  void _setStatus(int index, String status) {
    setState(() {
      final old = _loads[index];
      _loads[index] = _DriverLoad(
        bookingId: old.bookingId,
        route: old.route,
        vehicle: old.vehicle,
        material: old.material,
        payout: old.payout,
        otp: old.otp,
        status: status,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_loads[index].bookingId}: $status')),
    );
  }

  void _verifyOtp(int index) {
    if (_otpCtrl.text.trim() == _loads[index].otp) {
      _setStatus(index, 'Delivered');
      _otpCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? 'गलत OTP (सही OTP: ${_loads[index].otp})'
                : 'Wrong OTP (Expected: ${_loads[index].otp})',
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _plum,
        elevation: 0.5,
        title: Text(
          _isHindi ? 'BMT ड्राइवर' : 'BMT Driver',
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
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isOnline
                                ? (_isHindi ? 'ड्यूटी ON · लोड तैयार' : 'Duty ON · Ready')
                                : (_isHindi ? 'ड्यूटी OFF' : 'Duty OFF'),
                            style: const TextStyle(
                              color: _plum,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isHindi
                                ? 'लाइव GPS: ${_gpsSharing ? "चालू" : "बंद"}'
                                : 'Live GPS: ${_gpsSharing ? "Active" : "Paused"}',
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF374151)),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isOnline,
                      activeColor: _plum,
                      onChanged: (v) => setState(() => _isOnline = v),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isHindi ? 'ट्रिप के दौरान GPS शेयर करें' : 'Share GPS during trip',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Switch(
                      value: _gpsSharing,
                      activeColor: _plum,
                      onChanged: (v) => setState(() => _gpsSharing = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              counterText: '',
              labelText: _isHindi
                  ? 'अनलोडिंग OTP दर्ज करें (उदा. 4829)'
                  : 'Enter Delivery OTP (e.g. 4829)',
              prefixIcon: const Icon(Icons.verified_user_rounded, color: _plum),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_loads.length, (i) {
            final item = _loads[i];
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
                        '${item.bookingId} · ${item.status}',
                        style: const TextStyle(color: _plum, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        item.payout,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(item.route, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    '${item.vehicle} · ${item.material} · OTP ${item.otp}',
                    style: const TextStyle(color: Color(0xFF4B5563), fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () => _setStatus(i, 'Accepted'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _plum,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_isHindi ? 'स्वीकार करें' : 'Accept'),
                      ),
                      OutlinedButton(
                        onPressed: () => _setStatus(i, 'In Transit'),
                        child: Text(_isHindi ? 'पिकअप / ट्रांज़िट' : 'In Transit'),
                      ),
                      ElevatedButton(
                        onPressed: () => _verifyOtp(i),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_isHindi ? 'OTP डिलीवर' : 'Verify OTP'),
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
