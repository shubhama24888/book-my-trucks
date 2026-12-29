import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _DriverVehicleProfile {
  final String name;
  final bool isHeavy;
  final double maxTons;

  const _DriverVehicleProfile({
    required this.name,
    required this.isHeavy,
    required this.maxTons,
  });
}

class _DriverLoadRequest {
  final String bookingId;
  final String route;
  final String corridor;
  final String vehicle;
  final String material;
  final String payout;
  final String otp;
  final bool isHeavy;
  String status;

  _DriverLoadRequest({
    required this.bookingId,
    required this.route,
    required this.corridor,
    required this.vehicle,
    required this.material,
    required this.payout,
    required this.otp,
    required this.isHeavy,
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

  static const List<_DriverVehicleProfile> _vehicleProfiles = [
    _DriverVehicleProfile(name: 'Ape (3 Wheeler)', isHeavy: false, maxTons: 1.0),
    _DriverVehicleProfile(name: 'TATA Ace / Tempo', isHeavy: false, maxTons: 1.5),
    _DriverVehicleProfile(name: 'Pickup (4W)', isHeavy: false, maxTons: 3.0),
    _DriverVehicleProfile(name: 'TATA 407', isHeavy: false, maxTons: 5.0),
    _DriverVehicleProfile(name: 'Eicher 14ft', isHeavy: true, maxTons: 8.0),
    _DriverVehicleProfile(name: 'Eicher 17ft', isHeavy: true, maxTons: 10.0),
    _DriverVehicleProfile(name: 'Eicher 19ft', isHeavy: true, maxTons: 14.0),
    _DriverVehicleProfile(name: 'Truck (6 Wheel)', isHeavy: true, maxTons: 18.0),
    _DriverVehicleProfile(name: 'Truck (10 Wheel)', isHeavy: true, maxTons: 32.0),
    _DriverVehicleProfile(name: 'Truck (12 Wheel)', isHeavy: true, maxTons: 42.0),
    _DriverVehicleProfile(name: 'Trailer (18 Wheel)', isHeavy: true, maxTons: 64.0),
  ];

  static const List<String> _upDownCorridors = [
    'Neem Ka Thana - Jaipur',
    'Neem Ka Thana - Sikar',
    'Kotputli - Delhi NCR',
    'Jaipur - Ajmer',
    'Jaipur - Alwar',
  ];

  bool _isHindi = true;
  bool _isOnline = true;
  bool _gpsSharing = true;
  bool _soundAlertEnabled = true;

  String _driverName = '';
  String _driverAddress = '';
  String _vehicleNumber = '';
  String _aadhaarNo = '';
  String _dlNumber = '';
  int _selectedVehicleIdx = 5; // Eicher 17ft
  double _capacityTons = 10.0;
  final Set<String> _selectedCorridors = {
    'Neem Ka Thana - Jaipur',
    'Neem Ka Thana - Sikar',
  };

  final _otpCtrl = TextEditingController();

  final List<_DriverLoadRequest> _loads = [
    _DriverLoadRequest(
      bookingId: 'BMT-501',
      route: 'Neem Ka Thana -> Jaipur',
      corridor: 'Neem Ka Thana - Jaipur',
      vehicle: 'Eicher 17ft',
      material: 'TMT Sariya',
      payout: '₹9,100',
      otp: '4829',
      isHeavy: true,
      status: 'New Request',
    ),
    _DriverLoadRequest(
      bookingId: 'BMT-504',
      route: 'Neem Ka Thana -> Sikar',
      corridor: 'Neem Ka Thana - Sikar',
      vehicle: 'Pickup (4W)',
      material: 'General Load',
      payout: '₹1,850',
      otp: '6194',
      isHeavy: false,
      status: 'New Request',
    ),
    _DriverLoadRequest(
      bookingId: 'BMT-509',
      route: 'Jodhpur -> Pali',
      corridor: 'Jodhpur - Pali',
      vehicle: 'Truck (10 Wheel)',
      material: 'Stone',
      payout: '₹12,400',
      otp: '3318',
      isHeavy: true,
      status: 'New Request',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _vehicleNumber.isEmpty) {
        _openDriverSetupPopup();
      }
    });
  }

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  String _fmtTons(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _triggerAlertSound() {
    if (!_soundAlertEnabled) return;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
  }

  Future<void> _openDriverSetupPopup() async {
    final nameCtrl = TextEditingController(text: _driverName);
    final addrCtrl = TextEditingController(text: _driverAddress);
    final vehNoCtrl = TextEditingController(text: _vehicleNumber);
    final aadhaarCtrl = TextEditingController(text: _aadhaarNo);
    final dlCtrl = TextEditingController(text: _dlNumber);
    int tempVehIdx = _selectedVehicleIdx;
    double tempCap = _capacityTons;
    final tempCorridors = Set<String>.from(_selectedCorridors);
    bool permissionGranted = _gpsSharing;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final spec = _vehicleProfiles[tempVehIdx];
            return AlertDialog(
              title: Text(
                _isHindi ? 'ड्राइवर प्रोफ़ाइल व वाहन सेटअप' : 'Driver & Vehicle Setup',
                style: const TextStyle(color: _plum, fontWeight: FontWeight.w900),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'पूरा नाम' : 'Full Name',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addrCtrl,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'पता (Address)' : 'Address',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: vehNoCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'गाड़ी नंबर (उदा. RJ23GA4412)' : 'Vehicle Number',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: tempVehIdx,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'वाहन प्रकार' : 'Vehicle Type',
                        border: const OutlineInputBorder(),
                      ),
                      items: List.generate(
                        _vehicleProfiles.length,
                        (i) => DropdownMenuItem(
                          value: i,
                          child: Text(_vehicleProfiles[i].name),
                        ),
                      ),
                      onChanged: (val) {
                        if (val == null) return;
                        setDialogState(() {
                          tempVehIdx = val;
                          tempCap = _vehicleProfiles[val].maxTons;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: TextEditingController(text: '${_fmtTons(tempCap)} Ton'),
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'लोड कैपेसिटी' : 'Load Capacity',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: aadhaarCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'आधार कार्ड नंबर' : 'Aadhaar Number',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: dlCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: _isHindi ? 'ड्राइविंग लाइसेंस नंबर' : 'Driving License No.',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (spec.isHeavy) ...[
                      const SizedBox(height: 12),
                      Text(
                        _isHindi
                            ? 'अप-डाउन एरिया चुनें (जहाँ जाना पसंद हो)'
                            : 'Select Up-Down Area',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _upDownCorridors.map((c) {
                          final active = tempCorridors.contains(c);
                          return FilterChip(
                            label: Text(c, style: const TextStyle(fontSize: 11)),
                            selected: active,
                            onSelected: (sel) {
                              setDialogState(() {
                                if (sel) {
                                  tempCorridors.add(c);
                                } else {
                                  tempCorridors.remove(c);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: permissionGranted,
                      activeColor: _plum,
                      title: Text(
                        _isHindi
                            ? 'लोकेशन व कॉन्टैक्ट परमिशन की अनुमति'
                            : 'Allow Location & Contacts permission',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      onChanged: (v) =>
                          setDialogState(() => permissionGranted = v ?? true),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(_isHindi ? 'बाद में' : 'Later'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _plum,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _driverName = nameCtrl.text.trim();
                      _driverAddress = addrCtrl.text.trim();
                      _vehicleNumber = vehNoCtrl.text.trim().toUpperCase();
                      _aadhaarNo = aadhaarCtrl.text.trim();
                      _dlNumber = dlCtrl.text.trim().toUpperCase();
                      _selectedVehicleIdx = tempVehIdx;
                      _capacityTons = tempCap;
                      _gpsSharing = permissionGranted;
                      if (tempCorridors.isNotEmpty) {
                        _selectedCorridors
                          ..clear()
                          ..addAll(tempCorridors);
                      }
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: Text(_isHindi ? 'सेव करें' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    addrCtrl.dispose();
    vehNoCtrl.dispose();
    aadhaarCtrl.dispose();
    dlCtrl.dispose();
  }

  void _acceptLoad(int index) {
    _triggerAlertSound();
    setState(() => _loads[index].status = 'Accepted');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isHindi
              ? '${_loads[index].bookingId} लोड स्वीकार किया गया।'
              : '${_loads[index].bookingId} accepted.',
        ),
      ),
    );
  }

  void _verifyDeliveryOtp(int index) {
    if (_otpCtrl.text.trim() == _loads[index].otp) {
      setState(() => _loads[index].status = 'Delivered');
      _otpCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi ? 'OTP वेरिफाई — डिलीवरी पूर्ण।' : 'OTP verified — Delivered.',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isHindi
                ? 'OTP सही नहीं है (${_loads[index].otp})'
                : 'Invalid OTP (${_loads[index].otp})',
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

    final spec = _vehicleProfiles[_selectedVehicleIdx];
    final visibleLoads = _loads.where((load) {
      if (!load.isHeavy) return true;
      if (_selectedCorridors.isEmpty) return true;
      return _selectedCorridors.contains(load.corridor);
    }).toList();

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
          IconButton(
            icon: const Icon(Icons.edit_note_rounded),
            tooltip: 'Setup',
            onPressed: _openDriverSetupPopup,
          ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _driverName.isEmpty
                                ? (_isHindi ? 'ड्राइवर प्रोफ़ाइल' : 'Driver Profile')
                                : _driverName,
                            style: const TextStyle(
                              color: _plum,
                              fontWeight: FontWeight.w900,
                              fontSize: 15.5,
                            ),
                          ),
                          Text(
                            '${_vehicleNumber.isEmpty ? "No Truck Set" : _vehicleNumber} · ${spec.name} · Max ${_fmtTons(_capacityTons)} Ton',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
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
                      _isHindi ? 'रिक्वेस्ट साउंड अलर्ट' : 'Request Sound Alert',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    Switch(
                      value: _soundAlertEnabled,
                      activeColor: _plum,
                      onChanged: (v) => setState(() => _soundAlertEnabled = v),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isHindi ? 'लाइव GPS शेयरिंग' : 'Live GPS Sharing',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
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
          if (spec.isHeavy) ...[
            const SizedBox(height: 12),
            Text(
              _isHindi ? 'पसंदीदा अप-डाउन एरिया' : 'Preferred Up-Down Area',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _upDownCorridors.map((c) {
                final active = _selectedCorridors.contains(c);
                return FilterChip(
                  label: Text(c, style: const TextStyle(fontSize: 11.5)),
                  selected: active,
                  selectedColor: _softPlum,
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        _selectedCorridors.add(c);
                      } else {
                        _selectedCorridors.remove(c);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              counterText: '',
              labelText: _isHindi ? 'डिलीवरी OTP दर्ज करें' : 'Enter Delivery OTP',
              prefixIcon: const Icon(Icons.verified_user_rounded, color: _plum),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(visibleLoads.length, (i) {
            final item = visibleLoads[i];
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
                  const SizedBox(height: 4),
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
                        onPressed: () => _acceptLoad(i),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _plum,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_isHindi ? 'स्वीकार करें' : 'Accept'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          _triggerAlertSound();
                          setState(() => item.status = 'In Transit');
                        },
                        child: Text(_isHindi ? 'ट्रांज़िट शुरू' : 'Start Transit'),
                      ),
                      ElevatedButton(
                        onPressed: () => _verifyDeliveryOtp(i),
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
