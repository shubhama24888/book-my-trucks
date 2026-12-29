import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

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

class _LiveTruckMarker {
  final String id;
  final String truckNo;
  final String driverName;
  final LatLng point;
  final String eta;

  const _LiveTruckMarker({
    required this.id,
    required this.truckNo,
    required this.driverName,
    required this.point,
    required this.eta,
  });
}

class _CityPreset {
  final String name;
  final LatLng point;

  const _CityPreset(this.name, this.point);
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

  static const List<_CityPreset> _cities = [
    _CityPreset('Neem Ka Thana', LatLng(27.7347, 75.7850)),
    _CityPreset('Jaipur', LatLng(26.9124, 75.7873)),
    _CityPreset('Kotputli', LatLng(27.7036, 76.1992)),
    _CityPreset('Sikar', LatLng(27.6094, 75.1398)),
    _CityPreset('Delhi', LatLng(28.6139, 77.2090)),
    _CityPreset('Gurugram', LatLng(28.4595, 77.0266)),
  ];

  final MapController _mapController = MapController();
  double _currentZoom = 8.4;
  bool _isHindi = true;
  int _tileMode = 0; // 0 = Road (Voyager), 1 = Lite, 2 = OSM
  bool _loadingRoute = false;
  _LiveTruckMarker? _selectedTruck;

  LatLng _pickupPoint = const LatLng(27.7347, 75.7850);
  LatLng _dropPoint = const LatLng(26.9124, 75.7873);
  List<LatLng> _routePoints = const [];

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

  final List<_LiveTruckMarker> _liveTrucks = const [
    _LiveTruckMarker(
      id: 'T1',
      truckNo: 'RJ-23-GA-4412',
      driverName: 'Ramesh Gurjar',
      point: LatLng(27.61, 75.76),
      eta: '4 min',
    ),
    _LiveTruckMarker(
      id: 'T2',
      truckNo: 'RJ-14-GC-8891',
      driverName: 'Suresh Yadav',
      point: LatLng(27.42, 75.81),
      eta: '7 min',
    ),
    _LiveTruckMarker(
      id: 'T3',
      truckNo: 'RJ-23-GB-1120',
      driverName: 'Vikram Jat',
      point: LatLng(27.55, 75.62),
      eta: '12 min',
    ),
    _LiveTruckMarker(
      id: 'T4',
      truckNo: 'RJ-14-GD-5504',
      driverName: 'Mahesh Sharma',
      point: LatLng(27.20, 75.74),
      eta: '15 min',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _routePoints = _buildCurvedFallback(_pickupPoint, _dropPoint);
    _fetchRoadRoute();
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _dropCtrl.dispose();
    _multiDropCtrl.dispose();
    _tonCtrl.dispose();
    _kmCtrl.dispose();
    super.dispose();
  }

  List<LatLng> _buildCurvedFallback(LatLng start, LatLng end) {
    const int segments = 28;
    final List<LatLng> pts = [];
    final midLat = (start.latitude + end.latitude) / 2;
    final midLng = (start.longitude + end.longitude) / 2 + 0.12;
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final inv = 1 - t;
      final lat = inv * inv * start.latitude +
          2 * inv * t * midLat +
          t * t * end.latitude;
      final lng = inv * inv * start.longitude +
          2 * inv * t * midLng +
          t * t * end.longitude;
      pts.add(LatLng(lat, lng));
    }
    return pts;
  }

  Future<void> _fetchRoadRoute() async {
    setState(() => _loadingRoute = true);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${_pickupPoint.longitude},${_pickupPoint.latitude};'
        '${_dropPoint.longitude},${_dropPoint.latitude}'
        '?overview=full&geometries=geojson',
      );
      final req = await client.getUrl(uri);
      final res = await req.close();
      if (res.statusCode == 200) {
        final raw = await res.transform(utf8.decoder).join();
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final first = routes.first as Map<String, dynamic>;
          final distMeters = (first['distance'] as num?)?.toDouble() ?? 120000;
          final geom = first['geometry'] as Map<String, dynamic>;
          final coords = geom['coordinates'] as List<dynamic>;
          final parsed = coords
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();
          if (mounted && parsed.isNotEmpty) {
            setState(() {
              _routePoints = parsed;
              _kmCtrl.text = (distMeters / 1000).round().clamp(1, 3000).toString();
            });
            _fitRouteBounds();
            return;
          }
        }
      }
    } catch (_) {
      // Fallback curve remains active if offline or router is busy
    } finally {
      client.close();
      if (mounted) setState(() => _loadingRoute = false);
    }

    if (mounted) {
      setState(() => _routePoints = _buildCurvedFallback(_pickupPoint, _dropPoint));
      _fitRouteBounds();
    }
  }

  void _selectCityPreset(_CityPreset city, {required bool isPickup}) {
    setState(() {
      if (isPickup) {
        _pickupCtrl.text = city.name;
        _pickupPoint = city.point;
      } else {
        _dropCtrl.text = city.name;
        _dropPoint = city.point;
      }
    });
    _fetchRoadRoute();
  }

  int _estimatedFare() {
    final km = int.tryParse(_kmCtrl.text.trim()) ?? 120;
    final tons = double.tryParse(_tonCtrl.text.trim()) ?? 1;
    final v = _vehicles[_selectedVehicleIndex];
    final weightFactor = tons > 10 ? ((tons - 10) * 140).round() : 0;
    return v.baseFare + (km.clamp(1, 2500) * v.perKm) + weightFactor;
  }

  void _zoomBy(double delta) {
    _currentZoom = (_currentZoom + delta).clamp(5.0, 17.0);
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _fitRouteBounds() {
    final pts = _routePoints.isEmpty ? [_pickupPoint, _dropPoint] : _routePoints;
    final bounds = LatLngBounds.fromPoints(pts);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(36, 118, 66, 330),
      ),
    );
  }

  String _tileUrl() {
    switch (_tileMode) {
      case 1:
        return 'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png';
      case 2:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      default:
        return 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
    }
  }

  String _tileLabel() {
    switch (_tileMode) {
      case 1:
        return 'Lite';
      case 2:
        return 'OSM';
      default:
        return 'Road';
    }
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
      backgroundColor: const Color(0xFFEAF0F6),
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(27.32, 75.78),
                initialZoom: _currentZoom,
                onTap: (_, __) => setState(() => _selectedTruck = null),
                onPositionChanged: (pos, _) {
                  _currentZoom = pos.zoom;
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: _tileUrl(),
                  userAgentPackageName: 'com.bookmytrucks.app.customer',
                  fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 10,
                      color: _plum.withValues(alpha: 0.18),
                    ),
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5,
                      color: _plum,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pickupPoint,
                      width: 132,
                      height: 44,
                      child: _CityPin(
                        label: _pickupCtrl.text.isEmpty
                            ? 'Neem Ka Thana'
                            : _pickupCtrl.text,
                        color: _plum,
                      ),
                    ),
                    Marker(
                      point: _dropPoint,
                      width: 110,
                      height: 44,
                      child: _CityPin(
                        label: _dropCtrl.text.isEmpty ? 'Jaipur' : _dropCtrl.text,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                    ..._liveTrucks.map(
                      (t) => Marker(
                        point: t.point,
                        width: 72,
                        height: 66,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTruck = t),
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
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: _selectedTruck?.id == t.id
                                      ? const Color(0xFF15803D)
                                      : _plum,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 5,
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
                    ),
                  ],
                ),
              ],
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
                                decoration: BoxDecoration(
                                  color: _loadingRoute ? Colors.orange : Colors.green,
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
                      onTap: () => setState(() => _tileMode = (_tileMode + 1) % 3),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _tileLabel(),
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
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
            top: 106,
            child: Column(
              children: [
                _MapCircleBtn(icon: Icons.add, onTap: () => _zoomBy(0.8)),
                const SizedBox(height: 8),
                _MapCircleBtn(icon: Icons.remove, onTap: () => _zoomBy(-0.8)),
                const SizedBox(height: 8),
                _MapCircleBtn(icon: Icons.my_location, onTap: _fitRouteBounds),
              ],
            ),
          ),
          if (_selectedTruck != null)
            Positioned(
              left: 14,
              right: 68,
              top: 106,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping_rounded, color: _plum),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedTruck!.truckNo,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '${_selectedTruck!.driverName} · ETA ${_selectedTruck!.eta}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _selectedTruck = null),
                    ),
                  ],
                ),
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
                            ? 'वाहन चुनें (आसपास ${_liveTrucks.length} ट्रक)'
                            : 'Select Vehicle (${_liveTrucks.length} Nearby)',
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
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? _plum
                                        : const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _cities.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, idx) {
                        final city = _cities[idx];
                        return ActionChip(
                          label: Text(
                            city.name,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          onPressed: () =>
                              _selectCityPreset(city, isPickup: idx == 0),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _CompactField(
                          controller: _pickupCtrl,
                          label: _isHindi ? 'पिकअप' : 'Pickup',
                          icon: Icons.radio_button_checked,
                          iconColor: _plum,
                          compactText: true,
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
                          compactText: true,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _CompactField(
                    controller: _multiDropCtrl,
                    label: _isHindi
                        ? 'मल्टी-ड्रॉप (वैकल्पिक)'
                        : 'Multi-drop (optional)',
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
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _isHindi ? 'मटेरियल' : 'Material',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: _materials
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m, overflow: TextOverflow.ellipsis),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedMaterial = val);
                            }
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _isHindi
                          ? 'बुक लोड · ${selectedVehicle.nameHi} (₹$fare)'
                          : 'BOOK LOAD · ${selectedVehicle.nameEn} (₹$fare)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: Color(0xFF374151),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _softPlum,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'BMT-501',
                                style: TextStyle(
                                  color: _plum,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Neem Ka Thana → Jaipur (120 KM) · 17ft Truck · TMT Sariya · 12T',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'OTP: 4829',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: _plum,
                              ),
                            ),
                            Text(
                              '₹10,240',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityPin extends StatelessWidget {
  final String label;
  final Color color;

  const _CityPin({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1.5),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
