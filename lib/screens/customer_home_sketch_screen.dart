import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class VehicleSpec {
  final int id;
  final String name;
  final bool isHeavy;
  final List<String> bodyTypes;
  final List<String> subOptions;
  final double baseFare;
  final double perKmRate;

  const VehicleSpec({
    required this.id,
    required this.name,
    required this.isHeavy,
    required this.bodyTypes,
    this.subOptions = const [],
    required this.baseFare,
    required this.perKmRate,
  });
}

class BookMyTrucksCatalog {
  static const List<VehicleSpec> vehicles = [
    VehicleSpec(
      id: 1,
      name: 'APE (3 Wheeler)',
      isHeavy: false,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
      baseFare: 350,
      perKmRate: 14,
    ),
    VehicleSpec(
      id: 2,
      name: 'ACE / Tempo (4 Wheeler)',
      isHeavy: false,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
      baseFare: 500,
      perKmRate: 18,
    ),
    VehicleSpec(
      id: 3,
      name: 'Pick up',
      isHeavy: false,
      bodyTypes: ['Full Body', 'Close Body'],
      baseFare: 650,
      perKmRate: 22,
    ),
    VehicleSpec(
      id: 4,
      name: 'TATA 407',
      isHeavy: false,
      bodyTypes: ['Full Body', 'Close Body'],
      baseFare: 1100,
      perKmRate: 30,
    ),
    VehicleSpec(
      id: 5,
      name: 'Eicher / Canter (14 feet)',
      isHeavy: true,
      bodyTypes: ['Full Body', 'Open Body', 'Close Body'],
      baseFare: 1800,
      perKmRate: 42,
    ),
    VehicleSpec(
      id: 6,
      name: 'Eicher / Canter (17 feet)',
      isHeavy: true,
      bodyTypes: ['Open Body', 'Close Body'],
      baseFare: 2200,
      perKmRate: 48,
    ),
    VehicleSpec(
      id: 7,
      name: 'Eicher / Canter (19 feet)',
      isHeavy: true,
      bodyTypes: ['Open Body', 'Close Body'],
      baseFare: 2600,
      perKmRate: 54,
    ),
    VehicleSpec(
      id: 8,
      name: 'Truck (6 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 3200,
      perKmRate: 62,
    ),
    VehicleSpec(
      id: 9,
      name: 'Truck (10 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 4500,
      perKmRate: 78,
    ),
    VehicleSpec(
      id: 10,
      name: 'Truck (12 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 5500,
      perKmRate: 92,
    ),
    VehicleSpec(
      id: 11,
      name: 'Truck (14 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 6500,
      perKmRate: 105,
    ),
    VehicleSpec(
      id: 12,
      name: 'Truck (16 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
      baseFare: 7500,
      perKmRate: 118,
    ),
    VehicleSpec(
      id: 13,
      name: 'Trailer (14 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
      baseFare: 8000,
      perKmRate: 125,
    ),
    VehicleSpec(
      id: 14,
      name: 'Trailer (18 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
      baseFare: 9500,
      perKmRate: 145,
    ),
    VehicleSpec(
      id: 15,
      name: 'Trailer (22 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
      baseFare: 11500,
      perKmRate: 170,
    ),
    VehicleSpec(
      id: 16,
      name: 'Container (20 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
      baseFare: 7000,
      perKmRate: 110,
    ),
    VehicleSpec(
      id: 17,
      name: 'Container (32 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
      baseFare: 10500,
      perKmRate: 155,
    ),
    VehicleSpec(
      id: 18,
      name: 'Container (40 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
      baseFare: 13000,
      perKmRate: 185,
    ),
    VehicleSpec(
      id: 19,
      name: 'Dumper',
      isHeavy: true,
      bodyTypes: ['Dumper'],
      subOptions: ['6 Wheel', '10 Wheel', '12 Wheel', '14 Wheel'],
      baseFare: 3500,
      perKmRate: 68,
    ),
    VehicleSpec(
      id: 20,
      name: 'Refrigerated / A.C. Containers',
      isHeavy: true,
      bodyTypes: ['Close Body'],
      baseFare: 8500,
      perKmRate: 135,
    ),
    VehicleSpec(
      id: 21,
      name: 'Low Bed Trailer',
      isHeavy: true,
      bodyTypes: ['Low Bed'],
      baseFare: 11000,
      perKmRate: 165,
    ),
    VehicleSpec(
      id: 22,
      name: 'Semi Low Bed Trailer',
      isHeavy: true,
      bodyTypes: ['Semi Low Bed'],
      baseFare: 10000,
      perKmRate: 150,
    ),
  ];

  static const List<String> heavyMaterials = [
    'Others',
    'Auto Parts',
    'Bardana Jute or Plastic',
    'Building Materials',
    'Cement',
    'Chemicals',
    'Coal & Ash',
    'Container',
    'Cotton Seed',
    'Electronics Consumer Durables',
    'Fertilizer',
    'Fruits & Vegetables',
    'Furniture & Wood Products',
    'House Hold Goods',
    'Industrial Equipments',
    'Iron Sheets or Bars or Scraps',
    'Liquids in drums or Paints',
    'Liquids / oil',
    'Machinery new or old or Solar Products',
    'Medicals',
    'Metals',
    'Mill Jute oil',
    'Packed Food',
    'Plastic pipes or other products',
    'Powder Bags',
    'Printed Books or Paper rolls',
    'Refrigerated Goods',
    'Rice or Wheat or Agriculture Products',
    'Spices',
    'Textiles',
    'Tyres & Rubber Products',
    'Vehicles or Car',
    'Granites / Marble',
    'Engineering Goods',
    'Solar Products',
    'Stones / Tiles',
  ];

  static const Map<String, LatLng> knownPlaces = {
    'neem ka thana': LatLng(27.7376, 75.7867),
    'nim ka thana': LatLng(27.7376, 75.7867),
    'jaipur': LatLng(26.9124, 75.7873),
    'sikar': LatLng(27.6094, 75.1398),
    'kotputli': LatLng(27.7024, 76.1976),
    'delhi': LatLng(28.6139, 77.2090),
    'ajmer': LatLng(26.4499, 74.6399),
    'alwar': LatLng(27.5530, 76.6346),
    'jodhpur': LatLng(26.2389, 73.0243),
    'udaipur': LatLng(24.5854, 73.7125),
  };
}

class CustomerHomeSketchScreen extends StatefulWidget {
  const CustomerHomeSketchScreen({super.key});

  @override
  State<CustomerHomeSketchScreen> createState() =>
      _CustomerHomeSketchScreenState();
}

class _CustomerHomeSketchScreenState extends State<CustomerHomeSketchScreen> {
  final TextEditingController _pickupController =
      TextEditingController(text: 'neem ka thana');
  final List<TextEditingController> _dropControllers = [
    TextEditingController(text: 'Jaipur'),
  ];
  final TextEditingController _weightController =
      TextEditingController(text: '1500');
  final TextEditingController _businessController = TextEditingController();

  final MapController _mapController = MapController();
  String _weightUnit = 'kg';
  int _selectedVehicleIndex = 0;
  String? _selectedBodyType;
  String? _selectedSubOption;
  String? _selectedMaterial;
  String? _lastUsedMaterial;
  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;
  double _approxKm = 115.0;

  static const Color accentColor = Color(0xFF1565C0);
  static const LatLng _defaultCenter = LatLng(27.7376, 75.7867);

  @override
  void initState() {
    super.initState();
    _syncVehicleSelection(0);
    _recalculateKm();
  }

  void _syncVehicleSelection(int index) {
    final vehicle = BookMyTrucksCatalog.vehicles[index];
    setState(() {
      _selectedVehicleIndex = index;
      _selectedBodyType =
          vehicle.bodyTypes.isNotEmpty ? vehicle.bodyTypes.first : null;
      _selectedSubOption =
          vehicle.subOptions.isNotEmpty ? vehicle.subOptions.first : null;

      if (vehicle.isHeavy) {
        _selectedMaterial ??= _lastUsedMaterial;
      }
    });
  }

  LatLng? _resolvePlace(String input) {
    final key = input.trim().toLowerCase();
    if (key.isEmpty) return null;
    if (BookMyTrucksCatalog.knownPlaces.containsKey(key)) {
      return BookMyTrucksCatalog.knownPlaces[key];
    }
    for (final entry in BookMyTrucksCatalog.knownPlaces.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value;
      }
    }
    return null;
  }

  double _haversineKm(LatLng a, LatLng b) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(b.latitude - a.latitude);
    final dLng = _degToRad(b.longitude - a.longitude);
    final lat1 = _degToRad(a.latitude);
    final lat2 = _degToRad(b.latitude);

    final h = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLng / 2) * sin(dLng / 2) * cos(lat1) * cos(lat2);
    final c = 2 * atan2(sqrt(h), sqrt(1 - h));
    return earthRadiusKm * c * 1.25;
  }

  double _degToRad(double deg) => deg * (pi / 180.0);

  void _recalculateKm() {
    LatLng currentPoint =
        _resolvePlace(_pickupController.text) ?? _defaultCenter;
    double totalKm = 0.0;
    bool matchedAny = false;

    for (final dropCtrl in _dropControllers) {
      final dropPoint = _resolvePlace(dropCtrl.text);
      if (dropPoint != null) {
        totalKm += _haversineKm(currentPoint, dropPoint);
        currentPoint = dropPoint;
        matchedAny = true;
      } else if (dropCtrl.text.trim().isNotEmpty) {
        totalKm += 15.0;
        matchedAny = true;
      }
    }

    setState(() {
      _approxKm = matchedAny ? totalKm.clamp(1.0, 5000.0) : 10.0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mapController.move(currentPoint, 8.0);
      }
    });
  }

  double _getWeightInKg() {
    final val = double.tryParse(_weightController.text.trim()) ?? 0;
    switch (_weightUnit) {
      case 'Quintal':
        return val * 100;
      case 'Ton':
        return val * 1000;
      default:
        return val;
    }
  }

  double _calculateEstimatedFare() {
    final vehicle = BookMyTrucksCatalog.vehicles[_selectedVehicleIndex];
    final weightTons = _getWeightInKg() / 1000.0;
    final extraStops = max(0, _dropControllers.length - 1);

    double fare = vehicle.baseFare + (_approxKm * vehicle.perKmRate);
    fare += weightTons * (vehicle.isHeavy ? 180.0 : 80.0);
    fare += extraStops * (vehicle.isHeavy ? 500.0 : 200.0);

    return (fare / 10).round() * 10.0;
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];
    final pickupLatLng = _resolvePlace(_pickupController.text) ?? _defaultCenter;

    markers.add(
      Marker(
        point: pickupLatLng,
        width: 36,
        height: 36,
        child: const Icon(Icons.my_location, color: Colors.green, size: 30),
      ),
    );

    for (final dropCtrl in _dropControllers) {
      final dropLatLng = _resolvePlace(dropCtrl.text);
      if (dropLatLng != null) {
        markers.add(
          Marker(
            point: dropLatLng,
            width: 36,
            height: 36,
            child: const Icon(Icons.location_on, color: Colors.red, size: 32),
          ),
        );
      }
    }
    return markers;
  }

  List<LatLng> _buildRoutePoints() {
    final points = <LatLng>[];
    final pickupLatLng = _resolvePlace(_pickupController.text) ?? _defaultCenter;
    points.add(pickupLatLng);

    for (final dropCtrl in _dropControllers) {
      final p = _resolvePlace(dropCtrl.text);
      if (p != null) {
        points.add(p);
      }
    }
    return points;
  }

  @override
  void dispose() {
    _pickupController.dispose();
    for (final c in _dropControllers) {
      c.dispose();
    }
    _weightController.dispose();
    _businessController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _addDropPoint() {
    setState(() {
      _dropControllers.add(TextEditingController());
    });
    _recalculateKm();
  }

  void _removeDropPoint(int index) {
    if (_dropControllers.length <= 1) return;
    setState(() {
      _dropControllers[index].dispose();
      _dropControllers.removeAt(index);
    });
    _recalculateKm();
  }

  void _openVoiceTyping(
      TextEditingController targetController, String fieldName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Voice typing ready for $fieldName')),
    );
  }

  Future<void> _pickScheduleAndBook() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _scheduledDate = pickedDate;
      _scheduledTime = pickedTime;
    });

    final formattedDate =
        '${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}';
    final formattedTime = pickedTime.format(context);

    _finalizeBooking('Book Later ($formattedDate, $formattedTime)');
  }

  void _onBookAction(String mode) {
    final vehicle = BookMyTrucksCatalog.vehicles[_selectedVehicleIndex];

    if (vehicle.isHeavy && _selectedMaterial == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Heavy vehicle ke liye Material select karein.'),
        ),
      );
      return;
    }

    if (mode == 'Book Later') {
      _pickScheduleAndBook();
      return;
    }

    _finalizeBooking('Book Now');
  }

  void _finalizeBooking(String modeLabel) {
    final vehicle = BookMyTrucksCatalog.vehicles[_selectedVehicleIndex];
    final estFare = _calculateEstimatedFare().toStringAsFixed(0);

    if (vehicle.isHeavy && _selectedMaterial != null) {
      setState(() {
        _lastUsedMaterial = _selectedMaterial;
      });
    }

    final subInfo = _selectedSubOption != null ? ' ($_selectedSubOption)' : '';
    final matInfo = vehicle.isHeavy && _selectedMaterial != null
        ? ' | Material: $_selectedMaterial'
        : '';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$modeLabel: ${vehicle.name}$subInfo | Est. Fare: ₹$estFare | ~${_approxKm.toStringAsFixed(1)} KM | ${_weightController.text} $_weightUnit$matInfo',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = BookMyTrucksCatalog.vehicles[_selectedVehicleIndex];
    final kg = _getWeightInKg();
    final quintal = kg / 100;
    final ton = kg / 1000;
    final estFare = _calculateEstimatedFare();
    final initialPin = _resolvePlace(_pickupController.text) ?? _defaultCenter;
    final routePoints = _buildRoutePoints();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialPin,
                initialZoom: 8.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.bookmytrucks.app',
                ),
                if (routePoints.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: routePoints,
                        color: accentColor,
                        strokeWidth: 4,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: _buildMarkers(),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 4,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Menu clicked')),
                        );
                      },
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(Icons.menu, color: Colors.black87),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.my_location,
                                  size: 18, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _pickupController,
                                  onChanged: (_) => _recalculateKm(),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Pickup Point',
                                  ),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.mic, size: 19),
                                onPressed: () => _openVoiceTyping(
                                    _pickupController, 'Pickup Point'),
                              ),
                            ],
                          ),
                          const Divider(height: 8),
                          ...List.generate(_dropControllers.length, (i) {
                            final label = _dropControllers.length == 1
                                ? 'Drop Point'
                                : 'Drop Point ${i + 1}';
                            return Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 18, color: Colors.red),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _dropControllers[i],
                                    onChanged: (_) => _recalculateKm(),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      hintText: label,
                                    ),
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.mic, size: 19),
                                  onPressed: () => _openVoiceTyping(
                                      _dropControllers[i], label),
                                ),
                                if (_dropControllers.length > 1)
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.close,
                                        size: 17, color: Colors.grey),
                                    onPressed: () => _removeDropPoint(i),
                                  ),
                              ],
                            );
                          }),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton.icon(
                                onPressed: _addDropPoint,
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 18),
                                label: const Text(
                                  'Add Point (1+2+3...)',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F4FA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Approx: ${_approxKm.toStringAsFixed(1)} KM',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: accentColor,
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
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.58,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 14,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Vehicle Type',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: BookMyTrucksCatalog.vehicles.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final v = BookMyTrucksCatalog.vehicles[index];
                          final isSelected = index == _selectedVehicleIndex;
                          return GestureDetector(
                            onTap: () => _syncVehicleSelection(index),
                            child: Container(
                              width: 106,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? accentColor.withOpacity(0.10)
                                    : const Color(0xFFF5F6F8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? accentColor
                                      : Colors.transparent,
                                  width: 1.8,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    v.isHeavy
                                        ? Icons.fire_truck_outlined
                                        : Icons.local_shipping_outlined,
                                    size: 26,
                                    color: isSelected
                                        ? accentColor
                                        : Colors.black87,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    v.name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    v.isHeavy ? 'Heavy' : 'Light',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: v.isHeavy
                                          ? Colors.deepOrange
                                          : Colors.green.shade700,
                                      fontWeight: FontWeight.bold,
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
                    const Text(
                      'Select Body Type',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: vehicle.bodyTypes.map((body) {
                        final active = _selectedBodyType == body;
                        return ChoiceChip(
                          label: Text(
                            body,
                            style: TextStyle(
                              fontSize: 12,
                              color: active ? Colors.white : Colors.black87,
                            ),
                          ),
                          selected: active,
                          selectedColor: accentColor,
                          onSelected: (_) {
                            setState(() => _selectedBodyType = body);
                          },
                        );
                      }).toList(),
                    ),
                    if (vehicle.subOptions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Select Wheel / Variant',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: vehicle.subOptions.map((sub) {
                          final active = _selectedSubOption == sub;
                          return ChoiceChip(
                            label: Text(
                              sub,
                              style: TextStyle(
                                fontSize: 11,
                                color: active ? Colors.white : Colors.black87,
                              ),
                            ),
                            selected: active,
                            selectedColor: Colors.teal,
                            onSelected: (_) {
                              setState(() => _selectedSubOption = sub);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    const Text(
                      'Goods Weight / Load',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Weight',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: _weightUnit,
                          items: const [
                            DropdownMenuItem(value: 'kg', child: Text('kg')),
                            DropdownMenuItem(
                                value: 'Quintal', child: Text('Quintal')),
                            DropdownMenuItem(value: 'Ton', child: Text('Ton')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _weightUnit = val);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${kg.toStringAsFixed(0)} kg  |  ${quintal.toStringAsFixed(2)} Quintal  |  ${ton.toStringAsFixed(2)} Ton',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (vehicle.isHeavy) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E7),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.shade700),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lastUsedMaterial != null
                                  ? 'Heavy Vehicle: Material (Auto-selected last used)'
                                  : 'Heavy Vehicle: Select Material (Required)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _selectedMaterial,
                              isDense: true,
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: 'Select Material',
                                border: OutlineInputBorder(),
                              ),
                              items: BookMyTrucksCatalog.heavyMaterials
                                  .map((m) => DropdownMenuItem(
                                        value: m,
                                        child: Text(
                                          m,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedMaterial = val;
                                  if (val != null) {
                                    _lastUsedMaterial = val;
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _businessController,
                              decoration: const InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: Colors.white,
                                hintText:
                                    'Customer / Business Details (One-time save)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Light Vehicle: Material / Business Details not required.',
                          style: TextStyle(fontSize: 11, color: Colors.green),
                        ),
                      ),
                    ],
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accentColor.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Estimated Fare',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                'Approx. distance & load based',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '₹${estFare.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _onBookAction('Book Later'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              side: const BorderSide(color: accentColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Book Later',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _onBookAction('Book Now'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Book Now',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
