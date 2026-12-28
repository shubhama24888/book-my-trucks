import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  final double angle;

  const _LiveTruck({
    required this.id,
    required this.baseOffset,
    required this.eta,
    required this.angle,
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
  int _selectedVehicleIndex = 3; // 17ft Truck default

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
    _LiveTruck(id: 'T1', baseOffset: Offset(110, 190), eta: '4 min', angle: 0.4),
    _LiveTruck(id: 'T2', baseOffset: Offset(180, 240), eta: '7 min', angle: -0.2),
    _LiveTruck(id: 'T3', baseOffset: Offset(290, 110), eta: '12 min', angle: 0.15),
    _LiveTruck(id: 'T4', baseOffset: Offset(230, 310), eta: '15 min', angle: 0.6),
  ];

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
    final pickup = _pickupCtrl.text.trim().isEmpty ? 'Neem Ka Thana' : _pickupCtrl.text.trim();
    final drop = _dropCtrl.text.trim().isEmpty ? 'Jaipur' : _dropCtrl.text.trim();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _isHindi ? 'लोड बुकिंग कन्फ़र्म' : 'Load Booking Confirmed',
              style: const TextStyle(
                color: _plum,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$pickup → $drop',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${_isHindi ? v.nameHi : v.nameEn} (${v.routeLabel}) · $_selectedMaterial · ${_tonCtrl.text}T · ${_kmCtrl.text} KM',
              style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _softPlum,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isHindi ? 'अनुमानित भाड़ा' : 'Estimated Fare',
                    style: const TextStyle(fontWeight: FontWeight.w700),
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
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _plum,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(_isHindi ? 'ठीक है' : 'Done'),
            ),
          ],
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
          // 1. Full-screen interactive map with truck markers
          Positioned.fill(
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() => _mapPan += details.delta);
              },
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
                        // Live Truck Markers on Map
                        ..._liveTrucks.map((t) {
                          return Positioned(
                            left: t.baseOffset.dx,
                            top: t.baseOffset.dy,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                  ),
                                  child: Text(
                                    t.eta,
                                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: _plum),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: _plum,
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                                  ),
                                  child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 16),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. Top floating header (Brand + Live badge + EN/हि + Role)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(
                children: [
                  Expanded(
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
                                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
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
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Map zoom & recenter controls
          Positioned(
            right: 14,
            top: 96,
            child: Column(
              children: [
                _MapCircleBtn(
                  icon: Icons.add,
                  onTap: () => setState(() => _mapZoom = (_mapZoom + 0.15).clamp(0.8, 1.8)),
                ),
                const SizedBox(height: 8),
                _MapCircleBtn(
                  icon: Icons.remove,
                  onTap: () => setState(() => _mapZoom = (_mapZoom - 0.15).clamp(0.8, 1.8)),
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

          // 4. Slide-up vehicle selector & load booking sheet
          DraggableScrollableSheet(
            initialChildSize: 0.46,
            minChildSize: 0.22,
            maxChildSize: 0.88,
            snap: true,
            snapSizes: const [0.22, 0.46, 0.88],
            builder: (context, scrollController) {
              return Container(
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
                          _isHindi ? 'वाहन चुनें (आसपास 4 ट्रक)' : 'Select Vehicle (4 Nearby)',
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
                            onTap: () => setState(() => _selectedVehicleIndex = index),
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
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(
                                        Icons.local_shipping_rounded,
                                        color: active ? _plum : const Color(0xFF4B5563),
                                        size: 22,
                                      ),
                                      Text(
                                        v.eta,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: active ? _plum : const Color(0xFF6B7280),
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
                                      fontWeight: FontWeight.w600,
                                      color: active ? _plum : const Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _CompactField(
                            controller: _pickupCtrl,
                            label: _isHindi ? 'पिकअप' : 'Pickup',
                            icon: Icons.radio_button_checked,
                            iconColor: _plum,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CompactField(
                            controller: _dropCtrl,
                            label: _isHindi ? 'ड्रॉप' : 'Drop',
                            icon: Icons.location_on,
                            iconColor: const Color(0xFFDC2626),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _CompactField(
                      controller: _multiDropCtrl,
                      label: _isHindi ? 'मल्टी-ड्रॉप (वैकल्पिक)' : 'Multi-drop (optional)',
                      icon: Icons.alt_route,
                      iconColor: const Color(0xFF6B7280),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            value: _selectedMaterial,
                            decoration: InputDecoration(
                              labelText: _isHindi ? 'मटेरियल' : 'Material',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            items: _materials
                                .map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedMaterial = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CompactField(
                            controller: _tonCtrl,
                            label: _isHindi ? 'टन' : 'Ton',
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CompactField(
                            controller: _kmCtrl,
                            label: 'KM',
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _bookLoad,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _plum,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        _isHindi
                            ? 'बुक लोड · ${selectedVehicle.nameHi} (₹$fare)'
                            : 'BOOK LOAD · ${selectedVehicle.nameEn} (₹$fare)',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Recent Loads Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _isHindi ? 'हालिया लोड (Recent Load)' : 'Recent Load',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF374151)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: _softPlum, borderRadius: BorderRadius.circular(6)),
                                child: const Text('BMT-501', style: TextStyle(color: _plum, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Neem Ka Thana → Jaipur (120 KM) · 17ft Truck · TMT Sariya · 12T',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('OTP: 4829', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: _plum)),
                              Text('₹10,240', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF111827))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MapCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: const Color(0xFF4A154B), size: 20),
        ),
      ),
    );
  }
}

class _CompactField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const _CompactField({
    required this.controller,
    required this.label,
    this.icon,
    this.iconColor,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        prefixIcon: icon == null ? null : Icon(icon, color: iconColor, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _BmtRoadMapPainter extends CustomPainter {
  final Color accent;
  const _BmtRoadMapPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFF3F4F6);
    canvas.drawRect(Offset.zero & size, bg);

    final blockPaint = Paint()..color = const Color(0xFFE5E7EB);
    for (double x = 24; x < size.width; x += 110) {
      for (double y = 120; y < size.height * 0.68; y += 95) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 76, 56),
            const Radius.circular(10),
          ),
          blockPaint,
        );
      }
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;
    for (double y = 110; y < size.height * 0.75; y += 95) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }
    for (double x = 96; x < size.width; x += 110) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * 0.75), roadPaint);
    }

    final p1 = Offset(size.width * 0.22, size.height * 0.42);
    final p2 = Offset(size.width * 0.78, size.height * 0.25);
    final routePath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.46,
        size.width * 0.56,
        size.height * 0.22,
        p2.dx,
        p2.dy,
      );

    final routePaint = Paint()
      ..color = accent
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(routePath, routePaint);

    canvas.drawCircle(p1, 9, Paint()..color = accent);
    canvas.drawCircle(p1, 4, Paint()..color = Colors.white);
    canvas.drawCircle(p2, 9, Paint()..color = const Color(0xFFDC2626));
    canvas.drawCircle(p2, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _BmtRoadMapPainter oldDelegate) => false;
}
