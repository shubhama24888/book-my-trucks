import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'bmt_booking_status_screen.dart';

class _VehicleOption {
  final String id;
  final String nameEn;
  final String nameHi;
  final String category;
  final String routeLabel;
  final int baseFare;
  final int perKm;
  final String eta;

  const _VehicleOption({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.category,
    required this.routeLabel,
    required this.baseFare,
    required this.perKm,
    required this.eta,
  });
}

class _LiveTruck {
  final String id;
  final Offset baseOffset;
  final String eta;

  const _LiveTruck({
    required this.id,
    required this.baseOffset,
    required this.eta,
  });
}

class BmtMapDashboardScreen extends StatefulWidget {
  final String roleTitle;
  final String profileLabel;

  const BmtMapDashboardScreen({
    super.key,
    this.roleTitle = 'BookMyTrucks',
    this.profileLabel = 'Customer',
  });

  @override
  State<BmtMapDashboardScreen> createState() => _BmtMapDashboardScreenState();
}

class _BmtMapDashboardScreenState extends State<BmtMapDashboardScreen> {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  bool _isHindi = true;
  double _mapZoom = 1.0;
  Offset _mapPan = Offset.zero;

  final _pickupCtrl = TextEditingController(text: 'Neem Ka Thana');
  final _dropCtrl = TextEditingController(text: 'Jaipur');
  final _multiDropCtrl = TextEditingController();
  final _tonCtrl = TextEditingController(text: '12');
  final _kmCtrl = TextEditingController(text: '120');

  String _selectedMaterial = 'TMT Sariya';
  int _selectedVehicleIndex = 3;

  final List<String> _materials = const [
    'TMT Sariya',
    'Cement',
    'MS Angles & Patti',
    'Round / Square Pipes',
    'MC Channels & Girders',
    'Stone & Aggregate',
    'Hardware & General',
  ];

  final List<_VehicleOption> _vehicles = const [
    _VehicleOption(
      id: '3w',
      nameEn: '3W Cargo',
      nameHi: '3W लोडर',
      category: 'Light',
      routeLabel: 'Driver',
      baseFare: 650,
      perKm: 18,
      eta: '6 min',
    ),
    _VehicleOption(
      id: 'mini',
      nameEn: 'Pickup 8ft',
      nameHi: 'पिकअप 8ft',
      category: 'Light',
      routeLabel: 'Driver',
      baseFare: 1200,
      perKm: 24,
      eta: '9 min',
    ),
    _VehicleOption(
      id: '14ft',
      nameEn: '14ft Truck',
      nameHi: '14ft ट्रक',
      category: 'Medium',
      routeLabel: 'Driver / Transporter',
      baseFare: 2800,
      perKm: 38,
      eta: '14 min',
    ),
    _VehicleOption(
      id: '17ft',
      nameEn: '17ft Truck',
      nameHi: '17ft ट्रक',
      category: 'Heavy',
      routeLabel: 'Transporter',
      baseFare: 4200,
      perKm: 50,
      eta: '18 min',
    ),
    _VehicleOption(
      id: '22ft',
      nameEn: '22ft Multi-Axle',
      nameHi: '22ft ट्राला',
      category: 'Heavy',
      routeLabel: 'Transporter',
      baseFare: 6500,
      perKm: 68,
      eta: '25 min',
    ),
  ];

  final List<_LiveTruck> _liveTrucks = const [
    _LiveTruck(id: 'T1', baseOffset: Offset(96, 195), eta: '4 min'),
    _LiveTruck(id: 'T2', baseOffset: Offset(172, 245), eta: '7 min'),
    _LiveTruck(id: 'T3', baseOffset: Offset(228, 132), eta: '12 min'),
    _LiveTruck(id: 'T4', baseOffset: Offset(222, 305), eta: '15 min'),
  ];

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _dropCtrl.dispose();
    _multiDropCtrl.dispose();
    _tonCtrl.dispose();
    _kmCtrl.dispose();
    super.dispose();
  }

  int _estimatedFare() {
    final km = int.tryParse(_kmCtrl.text.trim()) ?? 120;
    final tons = double.tryParse(_tonCtrl.text.trim()) ?? 1;
    final v = _vehicles[_selectedVehicleIndex];
    final weightFactor = tons > 10 ? ((tons - 10) * 140).round() : 0;
    return v.baseFare + (km.clamp(1, 2500) * v.perKm) + weightFactor;
  }

  void _bookLoad() {
    final v = _vehicles[_selectedVehicleIndex];
    final fare = _estimatedFare();
    final pickup =
        _pickupCtrl.text.trim().isEmpty ? 'Neem Ka Thana' : _pickupCtrl.text.trim();
    final drop =
        _dropCtrl.text.trim().isEmpty ? 'Jaipur' : _dropCtrl.text.trim();
    final codeNum = (DateTime.now().millisecondsSinceEpoch % 8999) + 1000;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BmtBookingStatusScreen(
          isHindi: _isHindi,
          bookingId: 'BMT-${(codeNum % 900) + 100}',
          otpCode: '$codeNum',
          pickup: pickup,
          drop: drop,
          multiDrop: _multiDropCtrl.text,
          vehicleName: _isHindi ? v.nameHi : v.nameEn,
          routeLabel: v.routeLabel,
          material: _selectedMaterial,
          tons: _tonCtrl.text.trim().isEmpty ? '12' : _tonCtrl.text.trim(),
          km: _kmCtrl.text.trim().isEmpty ? '120' : _kmCtrl.text.trim(),
          fare: fare,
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

    final selectedVehicle = _vehicles[_selectedVehicleIndex];
    final fare = _estimatedFare();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onPanUpdate: (details) => setState(() => _mapPan += details.delta),
              child: ClipRect(
                child: Transform.translate(
                  offset: _mapPan,
                  child: Transform.scale(
                    scale: _mapZoom.clamp(0.8, 1.8),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _BmtRoadMapPainter(accent: _plum),
                          ),
                        ),
                        ..._liveTrucks.map(
                          (t) => Positioned(
                            left: t.baseOffset.dx,
                            top: t.baseOffset.dy,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    t.eta,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: _plum,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: _plum,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.local_shipping_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _plum,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'my',
                        style: TextStyle(
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.roleTitle,
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${_pickupCtrl.text.isEmpty ? "Neem Ka Thana" : _pickupCtrl.text} → ${_dropCtrl.text.isEmpty ? "Jaipur" : _dropCtrl.text} · ₹$fare',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _plum,
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _isHindi = !_isHindi),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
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
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 96,
            child: Column(
              children: [
                _MapCircleBtn(
                  icon: Icons.add,
                  onTap: () => setState(
                    () => _mapZoom = (_mapZoom + 0.15).clamp(0.8, 1.8),
                  ),
                ),
                const SizedBox(height: 8),
                _MapCircleBtn(
                  icon: Icons.remove,
                  onTap: () => setState(
                    () => _mapZoom = (_mapZoom - 0.15).clamp(0.8, 1.8),
                  ),
                ),
                const SizedBox(height: 8),
                _MapCircleBtn(
                  icon: Icons.my_location,
                  onTap: () => setState(() {
                    _mapZoom = 1.0;
                    _mapPan = Offset.zero;
                  }),
                ),
              ],
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.46,
            minChildSize: 0.22,
            maxChildSize: 0.88,
            snap: true,
            snapSizes: const [0.22, 0.46, 0.88],
            builder: (context, scrollController) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 18,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isHindi
                            ? 'वाहन चुनें (आसपास 4 ट्रक)'
                            : 'Select Vehicle (4 Nearby)',
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '₹$fare',
                        style: const TextStyle(
                          color: _plum,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 102,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _vehicles.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final v = _vehicles[index];
                        final active = index == _selectedVehicleIndex;
                        return InkWell(
                          onTap: () =>
                              setState(() => _selectedVehicleIndex = index),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 118,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: active ? _softPlum : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: active ? _plum : const Color(0xFFE5E7EB),
                                width: active ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(
                                      Icons.local_shipping_rounded,
                                      color: active
                                          ? _plum
                                          : const Color(0xFF4B5563),
                                      size: 22,
                                    ),
                                    Text(
                                      v.eta,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? _plum
                                            : const Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  _isHindi ? v.nameHi : v.nameEn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                Text(
                                  v.routeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
         
