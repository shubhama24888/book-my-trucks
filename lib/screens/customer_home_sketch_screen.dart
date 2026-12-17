import 'package:flutter/material.dart';

class VehicleSpec {
  final int id;
  final String name;
  final bool isHeavy;
  final List<String> bodyTypes;
  final List<String> subOptions;

  const VehicleSpec({
    required this.id,
    required this.name,
    required this.isHeavy,
    required this.bodyTypes,
    this.subOptions = const [],
  });
}

class BookMyTrucksCatalog {
  static const List<VehicleSpec> vehicles = [
    VehicleSpec(
      id: 1,
      name: 'APE (3 Wheeler)',
      isHeavy: false,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 2,
      name: 'ACE / Tempo (4 Wheeler)',
      isHeavy: false,
      bodyTypes: ['Half Body', 'Full Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 3,
      name: 'Pick up',
      isHeavy: false,
      bodyTypes: ['Full Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 4,
      name: 'TATA 407',
      isHeavy: false,
      bodyTypes: ['Full Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 5,
      name: 'Eicher / Canter (14 feet)',
      isHeavy: true,
      bodyTypes: ['Full Body', 'Open Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 6,
      name: 'Eicher / Canter (17 feet)',
      isHeavy: true,
      bodyTypes: ['Open Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 7,
      name: 'Eicher / Canter (19 feet)',
      isHeavy: true,
      bodyTypes: ['Open Body', 'Close Body'],
    ),
    VehicleSpec(
      id: 8,
      name: 'Truck (6 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
    ),
    VehicleSpec(
      id: 9,
      name: 'Truck (10 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
    ),
    VehicleSpec(
      id: 10,
      name: 'Truck (12 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
    ),
    VehicleSpec(
      id: 11,
      name: 'Truck (14 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
    ),
    VehicleSpec(
      id: 12,
      name: 'Truck (16 Wheel)',
      isHeavy: true,
      bodyTypes: ['Half Body', 'Full Body'],
    ),
    VehicleSpec(
      id: 13,
      name: 'Trailer (14 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
    ),
    VehicleSpec(
      id: 14,
      name: 'Trailer (18 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
    ),
    VehicleSpec(
      id: 15,
      name: 'Trailer (22 Wheel)',
      isHeavy: true,
      bodyTypes: ['Flat Bed', 'Open Body'],
    ),
    VehicleSpec(
      id: 16,
      name: 'Container (20 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
    ),
    VehicleSpec(
      id: 17,
      name: 'Container (32 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
    ),
    VehicleSpec(
      id: 18,
      name: 'Container (40 Feet)',
      isHeavy: true,
      bodyTypes: ['Container'],
    ),
    VehicleSpec(
      id: 19,
      name: 'Dumper',
      isHeavy: true,
      bodyTypes: ['Dumper'],
      subOptions: ['6 Wheel', '10 Wheel', '12 Wheel', '14 Wheel'],
    ),
    VehicleSpec(
      id: 20,
      name: 'Refrigerated / A.C. Containers',
      isHeavy: true,
      bodyTypes: ['Close Body'],
    ),
    VehicleSpec(
      id: 21,
      name: 'Low Bed Trailer',
      isHeavy: true,
      bodyTypes: ['Low Bed'],
    ),
    VehicleSpec(
      id: 22,
      name: 'Semi Low Bed Trailer',
      isHeavy: true,
      bodyTypes: ['Semi Low Bed'],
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
}

class CustomerHomeSketchScreen extends StatefulWidget {
  const CustomerHomeSketchScreen({super.key});

  @override
  State<CustomerHomeSketchScreen> createState() =>
      _CustomerHomeSketchScreenState();
}

class _CustomerHomeSketchScreenState extends State<CustomerHomeSketchScreen> {
  final TextEditingController _pickupController =
      TextEditingController(text: 'Current Pickup Location');
  final List<TextEditingController> _dropControllers = [
    TextEditingController(),
  ];
  final TextEditingController _weightController =
      TextEditingController(text: '1500');
  final TextEditingController _businessController = TextEditingController();

  String _weightUnit = 'kg'; // 'kg', 'Quintal', 'Ton'
  int _selectedVehicleIndex = 0;
  String? _selectedBodyType;
  String? _selectedSubOption;
  String? _selectedMaterial;
  String? _lastUsedMaterial;
  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;
  double _approxKm = 24.5;

  static const Color accentColor = Color(0xFF1565C0);

  @override
  void initState() {
    super.initState();
    _syncVehicleSelection(0);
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

  @override
  void dispose() {
    _pickupController.dispose();
    for (final c in _dropControllers) {
      c.dispose();
    }
    _weightController.dispose();
    _businessController.dispose();
    super.dispose();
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

  void _addDropPoint() {
    setState(() {
      _dropControllers.add(TextEditingController());
      _approxKm += 8.0;
    });
  }

  void _removeDropPoint(int index) {
    if (_dropControllers.length <= 1) return;
    setState(() {
      _dropControllers[index].dispose();
      _dropControllers.removeAt(index);
      _approxKm = (_approxKm - 8.0).clamp(1.0, 9999.0);
    });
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
          '$modeLabel: ${vehicle.name}$subInfo | ${_selectedBodyType ?? "-"} | ${_weightController.text} $_weightUnit$matInfo',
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

    return Scaffold(
      body: Stack(
        children: [
          // 1. Full Screen Map Background
          Positioned.fill(
            child: Container(
              color: const Color(0xFFE8EEF5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.map, size: 54, color: accentColor),
                  SizedBox(height: 8),
                  Text(
                    'Full Screen Live Map',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Top Floating Menu + Pickup / Drop / Multi-point + Approx KM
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

          // 3. Bottom Sheet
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

                    // Body Type options for selected vehicle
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

                    // Sub-options (e.g., Dumper 6/10/12/14 wheel)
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

                    // Goods Weight / Load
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

                    // Heavy vs Light rule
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

                    // Book Later & Book Now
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
