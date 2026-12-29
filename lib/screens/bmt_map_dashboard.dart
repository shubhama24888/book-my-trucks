import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'bmt_booking_status_screen.dart';

class _VehicleSpec {
  final String id;
  final String nameEn;
  final String nameHi;
  final bool isHeavy;
  final double maxTons;
  final double defaultTons;
  final List<String> bodyTypes;
  final int baseFare;
  final int perKm;
  final String eta;

  const _VehicleSpec({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.isHeavy,
    required this.maxTons,
    required this.defaultTons,
    required this.bodyTypes,
    required this.baseFare,
    required this.perKm,
    required this.eta,
  });

  String get routeLabel => isHeavy ? 'Transporter -> Driver' : 'Direct Driver';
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

  static const List<_VehicleSpec> _vehicles = [
    _VehicleSpec(
      id: 'ape_3w',
      nameEn: 'Ape (3 Wheeler)',
      nameHi: 'Ape (3 व्हीलर)',
      isHeavy: false,
      maxTons: 1.0,
      defaultTons: 1.0,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
      baseFare: 450,
      perKm: 16,
      eta: '4 min',
    ),
    _VehicleSpec(
      id: 'tata_ace',
      nameEn: 'TATA Ace / Tempo (4W)',
      nameHi: 'TATA Ace / टेम्पो',
      isHeavy: false,
      maxTons: 1.5,
      defaultTons: 1.5,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
      baseFare: 650,
      perKm: 20,
      eta: '6 min',
    ),
    _VehicleSpec(
      id: 'pickup',
      nameEn: 'Pickup (4 Wheeler)',
      nameHi: 'पिकअप (4 व्हीलर)',
      isHeavy: false,
      maxTons: 3.0,
      defaultTons: 3.0,
      bodyTypes: ['Full Body', 'Close Body'],
      baseFare: 1100,
      perKm: 24,
      eta: '8 min',
    ),
    _VehicleSpec(
      id: 'tata_407',
      nameEn: 'TATA 407 (4 Wheeler)',
      nameHi: 'TATA 407',
      isHeavy: false,
      maxTons: 5.0,
      defaultTons: 5.0,
      bodyTypes: ['Full Body', 'Close Body'],
      baseFare: 1600,
      perKm: 28,
      eta: '11 min',
    ),
    _VehicleSpec(
      id: 'eicher_14',
      nameEn: 'Eicher 14ft',
      nameHi: 'Eicher 14ft',
      isHeavy: true,
      maxTons: 8.0,
      defaultTons: 8.0,
      bodyTypes: ['Open Body', 'Close Body'],
      baseFare: 2600,
      perKm: 36,
      eta: '14 min',
    ),
    _VehicleSpec(
      id: 'eicher_17',
      nameEn: 'Eicher 17ft',
      nameHi: 'Eicher 17ft',
      isHeavy: true,
      maxTons: 10.0,
      defaultTons: 10.0,
      bodyTypes: ['Open Body', 'Close Body'],
      baseFare: 3200,
      perKm: 42,
      eta: '16 min',
    ),
    _VehicleSpec(
      id: 'eicher_19',
      nameEn: 'Eicher 19ft',
      nameHi: 'Eicher 19ft',
      isHeavy: true,
      maxTons: 14.0,
      defaultTons: 14.0,
      bodyTypes: ['Open Body', 'Close Body'],
      baseFare: 3900,
      perKm: 48,
      eta: '18 min',
    ),
    _VehicleSpec(
      id: 'truck_6w',
      nameEn: 'Truck (6 Wheel)',
      nameHi: 'ट्रक (6 चक्का)',
      isHeavy: true,
      maxTons: 18.0,
      defaultTons: 18.0,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 4500,
      perKm: 52,
      eta: '20 min',
    ),
    _VehicleSpec(
      id: 'truck_10w',
      nameEn: 'Truck (10 Wheel)',
      nameHi: 'ट्रक (10 चक्का)',
      isHeavy: true,
      maxTons: 32.0,
      defaultTons: 30.0,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 6200,
      perKm: 64,
      eta: '22 min',
    ),
    _VehicleSpec(
      id: 'truck_12w',
      nameEn: 'Truck (12 Wheel)',
      nameHi: 'ट्रक (12 चक्का)',
      isHeavy: true,
      maxTons: 42.0,
      defaultTons: 40.0,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 7600,
      perKm: 74,
      eta: '25 min',
    ),
    _VehicleSpec(
      id: 'truck_14w',
      nameEn: 'Truck (14 Wheel)',
      nameHi: 'ट्रक (14 चक्का)',
      isHeavy: true,
      maxTons: 50.0,
      defaultTons: 48.0,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 8800,
      perKm: 82,
      eta: '28 min',
    ),
    _VehicleSpec(
      id: 'truck_16w',
      nameEn: 'Truck (16 Wheel)',
      nameHi: 'ट्रक (16 चक्का)',
      isHeavy: true,
      maxTons: 62.0,
      defaultTons: 60.0,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 10200,
      perKm: 92,
      eta: '30 min',
    ),
    _VehicleSpec(
      id: 'trailer_14w',
      nameEn: 'Trailer (14 Wheel)',
      nameHi: 'ट्रेलर (14 चक्का)',
      isHeavy: true,
      maxTons: 52.0,
      defaultTons: 50.0,
      bodyTypes: ['Flat Bed', 'Half Body'],
      baseFare: 9500,
      perKm: 88,
      eta: '32 min',
    ),
    _VehicleSpec(
      id: 'trailer_18w',
      nameEn: 'Trailer (18 Wheel)',
      nameHi: 'ट्रेलर (18 चक्का)',
      isHeavy: true,
      maxTons: 64.0,
      defaultTons: 60.0,
      bodyTypes: ['Flat Bed', 'Half Body'],
      baseFare: 11200,
      perKm: 98,
      eta: '35 min',
    ),
    _VehicleSpec(
      id: 'trailer_22w',
      nameEn: 'Trailer (22 Wheel)',
      nameHi: 'ट्रेलर (22 चक्का)',
      isHeavy: true,
      maxTons: 80.0,
      defaultTons: 76.0,
      bodyTypes: ['Flat Bed', 'Half Body'],
      baseFare: 13500,
      perKm: 112,
      eta: '40 min',
    ),
    _VehicleSpec(
      id: 'container_20',
      nameEn: 'Container (20 feet)',
      nameHi: 'कंटेनर (20 फीट)',
      isHeavy: true,
      maxTons: 15.0,
      defaultTons: 14.0,
      bodyTypes: ['Close Body'],
      baseFare: 4400,
      perKm: 50,
      eta: '20 min',
    ),
    _VehicleSpec(
      id: 'container_32',
      nameEn: 'Container (32 feet)',
      nameHi: 'कंटेनर (32 फीट)',
      isHeavy: true,
      maxTons: 30.0,
      defaultTons: 28.0,
      bodyTypes: ['Close Body'],
      baseFare: 6800,
      perKm: 68,
      eta: '25 min',
    ),
    _VehicleSpec(
      id: 'container_40',
      nameEn: 'Container (40 feet)',
      nameHi: 'कंटेनर (40 फीट)',
      isHeavy: true,
      maxTons: 44.0,
      defaultTons: 40.0,
      bodyTypes: ['Close Body'],
      baseFare: 8900,
      perKm: 84,
      eta: '30 min',
    ),
    _VehicleSpec(
      id: 'dumper',
      nameEn: 'Dumper (6/10/12/14W)',
      nameHi: 'डम्पर',
      isHeavy: true,
      maxTons: 50.0,
      defaultTons: 36.0,
      bodyTypes: ['6 Wheel', '10 Wheel', '12 Wheel', '14 Wheel'],
      baseFare: 6000,
      perKm: 66,
      eta: '18 min',
    ),
    _VehicleSpec(
      id: 'reefer',
      nameEn: 'Refrigerated / AC Container',
      nameHi: 'रेफ्रिजरेटेड / AC कंटेनर',
      isHeavy: true,
      maxTons: 28.0,
      defaultTons: 24.0,
      bodyTypes: ['Close Body'],
      baseFare: 7800,
      perKm: 76,
      eta: '26 min',
    ),
    _VehicleSpec(
      id: 'low_bed',
      nameEn: 'Low Bed Trailer',
      nameHi: 'लो बेड ट्रेलर',
      isHeavy: true,
      maxTons: 70.0,
      defaultTons: 60.0,
      bodyTypes: ['Flat Bed'],
      baseFare: 14000,
      perKm: 118,
      eta: '45 min',
    ),
    _VehicleSpec(
      id: 'semi_low_bed',
      nameEn: 'Semi Low Bed Trailer',
      nameHi: 'सेमी लो बेड ट्रेलर',
      isHeavy: true,
      maxTons: 60.0,
      defaultTons: 52.0,
      bodyTypes: ['Flat Bed'],
      baseFare: 12500,
      perKm: 108,
      eta: '40 min',
    ),
  ];

  static const List<String> _materials = [
    'Iron Sheets or Bars or Scrap (TMT Sariya)',
    'Building Materials',
    'Cement',
    'Granites / Marble',
    'Stones / Tiles',
    'Auto Parts',
    'Bardana Jute or Plastic',
    'Chemicals',
    'Coal & Ash',
    'Container Goods',
    'Cotton Seed',
    'Electronics Consumer Durables',
    'Fertilizers',
    'Fruits & Vegetables',
    'Furniture & Wood Products',
    'House Hold Goods',
    'Industrial Equipments',
    'Liquids in Drums or Paints',
    'Liquids / Oil',
    'Machinery New or Old',
    'Medicals',
    'Metals',
    'Mill Jute Oil',
    'Packed Food',
    'Plastic Pipes or Other Products',
    'Powder Bags',
    'Printed Books or Paper Rolls',
    'Refrigerated Goods',
    'Rice or Wheat or Agriculture Products',
    'Spices',
    'Textiles',
    'Tyres & Rubber Products',
    'Vehicles or Car',
    'Engineering Goods',
    'Solar Products',
    'Others',
  ];

  final MapController _mapController = MapController();
  double _currentZoom = 8.4;
  bool _isHindi = true;
  int _tileMode = 0; // 0 = Road, 1 = Lite, 2 = OSM
  bool _loadingRoute = false;
  _LiveTruckMarker? _selectedTruck;

  LatLng _pickupPoint = const LatLng(27.7347, 75.7850);
  LatLng _dropPoint = const LatLng(26.9124, 75.7873);
  List<LatLng> _routePoints = const [];

  final _pickupCtrl = TextEditingController(text: 'Neem Ka Thana');
  final _dropCtrl = TextEditingController(text: 'Jaipur');
  final List<TextEditingController> _extraDropCtrls = [];
  final _weightCtrl = TextEditingController(text: '10');
  final _kmCtrl = TextEditingController(text: '120');
  final _gstNameCtrl = TextEditingController();
  final _gstNoCtrl = TextEditingController();

  int _selectedVehicleIndex = 5; // Eicher 17ft
  String _selectedBodyType = 'Open Body';
  String _weightUnit = 'Ton'; // 'Kg' | 'Quintal' | 'Ton'
  String _selectedMaterial = 'Iron Sheets or Bars or Scrap (TMT Sariya)';
  bool _isBusinessUse = false;
  String? _capacityWarning;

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
    _applyVehicleDefaults(_selectedVehicleIndex, initial: true);
    _routePoints = _buildCurvedFallback(_pickupPoint, _dropPoint);
    _fetchRoadRoute();
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _dropCtrl.dispose();
    for (final c in _extraDropCtrls) {
      c.dispose();
    }
    _weightCtrl.dispose();
    _kmCtrl.dispose();
    _gstNameCtrl.dispose();
    _gstNoCtrl.dispose();
    super.dispose();
  }

  String _formatTons(double tons) {
    if (tons == tons.roundToDouble()) return tons.toInt().toString();
    return tons.toString();
  }

  double _maxWeightInUnit(_VehicleSpec v, String unit) {
    if (unit == 'Kg') return v.maxTons * 1000;
    if (unit == 'Quintal') return v.maxTons * 10;
    return v.maxTons;
  }

  double _weightInTons() {
    final raw = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    if (_weightUnit == 'Kg') return raw / 1000.0;
    if (_weightUnit == 'Quintal') return raw / 10.0;
    return raw;
  }

  void _applyVehicleDefaults(int index, {bool initial = false}) {
    final v = _vehicles[index];
    _selectedVehicleIndex = index;
    _selectedBodyType = v.bodyTypes.first;
    _capacityWarning = null;

    if (!v.isHeavy) {
      _weightUnit = 'Kg';
      _weightCtrl.text = (v.defaultTons * 1000).round().toString();
      _isBusinessUse = false;
    } else {
      _weightUnit = 'Ton';
      _weightCtrl.text = _formatTons(v.defaultTons);
    }

    if (!initial) setState(() {});
  }

  void _onWeightChanged(String value) {
    final v = _vehicles[_selectedVehicleIndex];
    final entered = double.tryParse(value.trim());
    if (entered == null) {
      setState(() => _capacityWarning = null);
      return;
    }
    final maxAllowed = _maxWeightInUnit(v, _weightUnit);
    if (entered > maxAllowed) {
      final cappedText = _formatTons(maxAllowed);
      _weightCtrl.text = cappedText;
      _weightCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _weightCtrl.text.length),
      );
      setState(() {
        _capacityWarning = _isHindi
            ? '${v.nameHi} की अधिकतम क्षमता $cappedText $_weightUnit है।'
            : 'Max load for ${v.nameEn} is $cappedText $_weightUnit.';
      });
    } else {
      setState(() => _capacityWarning = null);
    }
  }

  void _onUnitChanged(String newUnit) {
    final currentTons = _weightInTons();
    final v = _vehicles[_selectedVehicleIndex];
    final cappedTons = currentTons.clamp(0.0, v.maxTons);
    _weightUnit = newUnit;
    if (newUnit == 'Kg') {
      _weightCtrl.text = (cappedTons * 1000).round().toString();
    } else if (newUnit == 'Quintal') {
      _weightCtrl.text = _formatTons(cappedTons * 10);
    } else {
      _weightCtrl.text = _formatTons(cappedTons);
    }
    setState(() => _capacityWarning = null);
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
    final tons = _weightInTons();
    final v = _vehicles[_selectedVehicleIndex];
    final extraDrops =
        _extraDropCtrls.where((c) => c.text.trim().isNotEmpty).length;
    final loadPremium = (tons * 85).round();
    return v.baseFare +
        (km.clamp(1, 2500) * v.perKm) +
        loadPremium +
        (extraDrops * 350);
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

  void _bookLoad({required bool preBook}) {
    final v = _vehicles[_selectedVehicleIndex];
    final fare = _estimatedFare();
    final pickup =
        _pickupCtrl.text.trim().isEmpty ? 'Neem Ka Thana' : _pickupCtrl.text.trim();
    final drop =
        _dropCtrl.text.trim().isEmpty ? 'Jaipur' : _dropCtrl.text.trim();
    final multiDrops = _extraDropCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .join(' -> ');
    final codeNum = (DateTime.now().millisecondsSinceEpoch % 8999) + 1000;

    final materialLabel = v.isHeavy
        ? _selectedMaterial
        : (_isHindi ? 'सामान्य माल' : 'General Goods');
    final routeFlow =
        '${v.routeLabel} · $_selectedBodyType${preBook ? " · Pre-Book" : ""}';

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BmtBookingStatusScreen(
          isHindi: _isHindi,
          bookingId: 'BMT-${(codeNum % 900) + 100}',
          otpCode: '$codeNum',
          pickup: pickup,
          drop: drop,
          multiDrop: multiDrops,
          vehicleName: _isHindi ? v.nameHi : v.nameEn,
          isHeavy: v.isHeavy,
          isPreBook: preBook,
          routeLabel: routeFlow,
          material: materialLabel,
          tons: '${_weightCtrl.text.trim()} $_weightUnit',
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
    final maxCapDisplay =
        '${_formatTons(_maxWeightInUnit(selectedVehicle, _weightUnit))} $_weightUnit';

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
            initialChildSize: 0.48,
            minChildSize: 0.22,
            maxChildSize: 0.90,
            snap: true,
            snapSizes: const [0.22, 0.48, 0.90],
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
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _isHindi
                              ? 'वाहन चुनें (Max ${_formatTons(selectedVehicle.maxTons)} Ton)'
                              : 'Select Vehicle (Max ${_formatTons(selectedVehicle.maxTons)} Ton)',
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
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
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 106,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _vehicles.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final v = _vehicles[index];
                        final active = index == _selectedVehicleIndex;
                        return InkWell(
                          onTap: () => _applyVehicleDefaults(index),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 132,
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
                                      size: 20,
                                    ),
                                    Text(
                                      'Max ${_formatTons(v.maxTons)}T',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: active
                                            ? _plum
                                            : const Color(0xFF374151),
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
                                    fontSize: 12.5,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                                Text(
                                  v.isHeavy ? 'Heavy Fleet' : 'Light Driver',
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
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: selectedVehicle.bodyTypes.map((body) {
                      final isSelected = _selectedBodyType == body;
                      return ChoiceChip(
                        label: Text(
                          body,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : _plum,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: _plum,
                        backgroundColor: _softPlum,
                        onSelected: (_) =>
                            setState(() => _selectedBodyType = body),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 8),
                  ...List.generate(_extraDropCtrls.length, (idx) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: _CompactField(
                              controller: _extraDropCtrls[idx],
                              label: _isHindi
                                  ? 'अतिरिक्त ड्रॉप पॉइंट ${idx + 2}'
                                  : 'Extra Drop Point ${idx + 2}',
                              icon: Icons.alt_route,
                              iconColor: _plum,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: Colors.red),
                            onPressed: () => setState(() {
                              _extraDropCtrls[idx].dispose();
                              _extraDropCtrls.removeAt(idx);
                            }),
                          ),
                        ],
                      ),
                    );
                  }),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => _extraDropCtrls.add(TextEditingController()),
                      ),
                      icon: const Icon(Icons.add_location_alt_outlined,
                          size: 18, color: _plum),
                      label: Text(
                        _isHindi
                            ? 'मल्टी-ड्रॉप जोड़ें (1+2+3...)'
                            : 'Add Multi-Drop Point (1+2+3...)',
                        style: const TextStyle(
                          color: _plum,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _CompactField(
                          controller: _weightCtrl,
                          label: _isHindi
                              ? 'वज़न (Max $maxCapDisplay)'
                              : 'Load (Max $maxCapDisplay)',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: _onWeightChanged,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _weightUnit,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _isHindi ? 'इकाई' : 'Unit',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: const ['Kg', 'Quintal', 'Ton']
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(u),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) _onUnitChanged(val);
                          },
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
                  if (_capacityWarning != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _capacityWarning!,
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (selectedVehicle.isHeavy) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedMaterial,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: _isHindi
                            ? 'मटेरियल चुनें (36 श्रेणियाँ)'
                            : 'Select Material (36 Categories)',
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
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(_isHindi ? 'Personal Use' : 'Personal'),
                          selected: !_isBusinessUse,
                          onSelected: (_) =>
                              setState(() => _isBusinessUse = false),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(
                              _isHindi ? 'Business (GST)' : 'Business (GST)'),
                          selected: _isBusinessUse,
                          onSelected: (_) =>
                              setState(() => _isBusinessUse = true),
                        ),
                      ],
                    ),
                    if (_isBusinessUse) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _CompactField(
                              controller: _gstNameCtrl,
                              label: _isHindi ? 'फ़र्म का नाम' : 'Business Name',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _CompactField(
                              controller: _gstNoCtrl,
                              label: 'GST No.',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _softPlum,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: _plum),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            selectedVehicle.isHeavy
                                ? (_isHindi
                                    ? 'नियम: Heavy Vehicle में टोल चार्ज ड्राइवर द्वारा देय होगा।'
                                    : 'Rule: Toll charge paid by Driver in Heavy vehicles.')
                                : (_isHindi
                                    ? 'नियम: Light Vehicle में टोल व पार्किंग चार्ज कस्टमर द्वारा देय होंगे।'
                                    : 'Rule: Toll & parking paid by Customer in Light vehicles.'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _plum,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _bookLoad(preBook: true),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _plum),
                            foregroundColor: _plum,
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Book Later',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => _bookLoad(preBook: false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _plum,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Book Now · ₹$fare',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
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
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on, size: 13, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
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
  final bool compactText;
  final ValueChanged<String>? onChanged;

  const _CompactField({
    required this.controller,
    required this.label,
    this.icon,
    this.iconColor,
    this.keyboardType,
    this.compactText = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(fontSize: compactText ? 12.5 : 14),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 6, right: 2),
                child: Icon(icon, color: iconColor, size: 16),
              ),
        prefixIconConstraints: icon == null
            ? null
            : const BoxConstraints(minWidth: 26, minHeight: 26),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 12,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
