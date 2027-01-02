import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/bmt_suite_core.dart';

class _VehicleSpec {
  final String name;
  final String capacityLabel;
  final double maxTons;
  final bool isHeavy;
  final List<String> bodyOptions;

  const _VehicleSpec({
    required this.name,
    required this.capacityLabel,
    required this.maxTons,
    required this.isHeavy,
    required this.bodyOptions,
  });
}

class BmtCustomerMapScreen extends StatefulWidget {
  const BmtCustomerMapScreen({super.key});

  @override
  State<BmtCustomerMapScreen> createState() => _BmtCustomerMapScreenState();
}

class _BmtCustomerMapScreenState extends State<BmtCustomerMapScreen>
    with TickerProviderStateMixin {
  static const Color _purple = Color(0xFF4A154B);
  static const Color _purpleSoft = Color(0xFFF5EFF6);
  static const Color _ink = Color(0xFF0F172A);

  static const String _businessPrefsKey = 'bmt_heavy_business_details_v1';

  final DraggableScrollableController _sheetCtrl =
      DraggableScrollableController();

  bool _isHindi = true;
  bool _peekDone = false;

  String _pickup = 'Neem Ka Thana';
  String _drop = 'Jaipur';
  final List<String> _extraStops = <String>[];

  int _selectedVehicleIndex = 2;
  String _selectedBody = 'Full Body';
  String _selectedMaterial = 'TMT Sariya';
  double _weightTon = 12;
  double _distanceKm = 117;
  bool _isBusinessMode = false;

  String _businessName = '';
  String _gstNumber = '';
  String _businessAddress = '';

  final List<_VehicleSpec> _vehicles = const [
    _VehicleSpec(
      name: 'Ape (3 Wheeler)',
      capacityLabel: 'Max 1T',
      maxTons: 1,
      isHeavy: false,
      bodyOptions: ['Half Body', 'Close Body'],
    ),
    _VehicleSpec(
      name: 'Pickup 8ft',
      capacityLabel: 'Max 1.5T',
      maxTons: 1.5,
      isHeavy: false,
      bodyOptions: ['Half Body', 'Full Body', 'Close Body'],
    ),
    _VehicleSpec(
      name: 'Eicher 17ft',
      capacityLabel: 'Max 12T',
      maxTons: 12,
      isHeavy: true,
      bodyOptions: ['Half Body', 'Full Body', 'Semi Body', 'Close Body'],
    ),
    _VehicleSpec(
      name: 'Truck 10 Wheel',
      capacityLabel: 'Max 28T',
      maxTons: 28,
      isHeavy: true,
      bodyOptions: ['Half Body', 'Full Body', 'Semi Body'],
    ),
    _VehicleSpec(
      name: 'Low Bed Trailer',
      capacityLabel: 'Max 70T',
      maxTons: 70,
      isHeavy: true,
      bodyOptions: ['Semi Body', 'Flat Bed'],
    ),
  ];

  final List<String> _cityPresets = const [
    'Neem Ka Thana',
    'Jaipur',
    'Kotputli',
    'Sikar',
    'Delhi',
  ];

  @override
  void initState() {
    super.initState();
    _loadBusinessDetails();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runOpeningPeek());
  }

  @override
  void dispose() {
    _sheetCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBusinessDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_businessPrefsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _businessName = (map['name'] ?? '').toString();
        _gstNumber = (map['gst'] ?? '').toString();
        _businessAddress = (map['address'] ?? '').toString();
      });
    } catch (_) {}
  }

  Future<void> _saveBusinessDetails({
    required String name,
    required String gst,
    required String address,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'name': name.trim(),
      'gst': gst.trim().toUpperCase(),
      'address': address.trim(),
    };
    await prefs.setString(_businessPrefsKey, jsonEncode(payload));
    if (!mounted) return;
    setState(() {
      _businessName = payload['name']!;
      _gstNumber = payload['gst']!;
      _businessAddress = payload['address']!;
    });
  }

  Future<void> _runOpeningPeek() async {
    if (_peekDone) return;
    _peekDone = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || !_sheetCtrl.isAttached) return;
    try {
      await _sheetCtrl.animateTo(
        0.72,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted || !_sheetCtrl.isAttached) return;
      await _sheetCtrl.animateTo(
        0.40,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    } catch (_) {}
  }

  int get _estimatedFare {
    final spec = _vehicles[_selectedVehicleIndex];
    final store = BmtStore.instance;
    final base = _distanceKm * store.baseRatePerKm + _weightTon * 180;
    final comm = spec.isHeavy ? base * (store.commissionPct / 100) : base * 0.05;
    return (base + comm).round();
  }

  Future<void> _openMultiDropDialog() async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            _isHindi ? 'मल्टी-ड्रॉप / पिकअप पॉइंट जोड़ें' : 'Add Multi-Drop Points',
            style: const TextStyle(color: _purple, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                decoration: InputDecoration(
                  hintText: _isHindi
                      ? 'जैसे: Shahpura, Behror'
                      : 'e.g. Shahpura, Behror',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ..._extraStops.asMap().entries.map(
                    (entry) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on, color: _purple),
                      title: Text(entry.value),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          setState(() => _extraStops.removeAt(entry.key));
                          setDialogState(() {});
                        },
                      ),
                    ),
                  ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(_isHindi ? 'बंद करें' : 'Done'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _purple),
              onPressed: () {
                final val = ctrl.text.trim();
                if (val.isEmpty) return;
                setState(() => _extraStops.add(val));
                ctrl.clear();
                setDialogState(() {});
              },
              child: Text(_isHindi ? 'जोड़ें' : 'Add'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  Future<void> _onVehicleTapped(int index) async {
    final spec = _vehicles[index];
    setState(() {
      _selectedVehicleIndex = index;
      if (!spec.bodyOptions.contains(_selectedBody)) {
        _selectedBody = spec.bodyOptions.first;
      }
      if (_weightTon > spec.maxTons) {
        _weightTon = spec.maxTons;
      }
    });

    final chosenBody = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          _isHindi
              ? '${spec.name} — बॉडी चुनें'
              : '${spec.name} — Select Body',
          style: const TextStyle(color: _purple, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: spec.bodyOptions
              .map(
                (body) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: body == _selectedBody
                            ? _purple
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    tileColor:
                        body == _selectedBody ? _purpleSoft : Colors.white,
                    title: Text(
                      body,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(ctx).pop(body),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );

    if (chosenBody == null || !mounted) return;
    setState(() => _selectedBody = chosenBody);

    await _openMaterialPopup();

    if (spec.isHeavy && mounted) {
      await _ensureHeavyBusinessDetails();
    }
  }

  Future<void> _openMaterialPopup() async {
    final store = BmtStore.instance;
    final customCtrl = TextEditingController(text: _selectedMaterial);

    final picked = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          _isHindi ? 'मटेरियल चुनें या लिखें' : 'Select or Type Material',
          style: const TextStyle(color: _purple, fontWeight: FontWeight.w900),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: customCtrl,
                decoration: InputDecoration(
                  labelText: _isHindi
                      ? 'अपना मटेरियल लिखें'
                      : 'Custom material name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: store.materials36.length,
                  itemBuilder: (_, i) {
                    final mat = store.materials36[i];
                    return ListTile(
                      dense: true,
                      title: Text(mat),
                      trailing: mat == _selectedMaterial
                          ? const Icon(Icons.check_circle, color: _purple)
                          : null,
                      onTap: () => Navigator.of(ctx).pop(mat),
                    );
                  },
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _purple),
            onPressed: () {
              final text = customCtrl.text.trim();
              Navigator.of(ctx).pop(text.isEmpty ? _selectedMaterial : text);
            },
            child: Text(_isHindi ? 'सेव करें' : 'Use Material'),
          ),
        ],
      ),
    );

    customCtrl.dispose();
    if (picked != null && picked.trim().isNotEmpty && mounted) {
      setState(() => _selectedMaterial = picked.trim());
    }
  }

  Future<void> _ensureHeavyBusinessDetails() async {
    final hasSaved = _businessName.trim().isNotEmpty &&
        _gstNumber.trim().isNotEmpty &&
        _businessAddress.trim().isNotEmpty;
    if (hasSaved) return;

    final nameCtrl = TextEditingController(text: _businessName);
    final gstCtrl = TextEditingController(text: _gstNumber);
    final addrCtrl = TextEditingController(text: _businessAddress);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.70),
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          _isHindi
              ? 'हैवी व्हीकल बिज़नेस डिटेल (एक बार सेव होगी)'
              : 'Heavy Vehicle Business Details',
          style: const TextStyle(color: _purple, fontWeight: FontWeight.w900),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'बिज़नेस / फ़र्म का नाम' : 'Business Name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gstCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'GST Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addrCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: _isHindi ? 'पता (कहाँ पर है)' : 'Business Address',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _purple),
            onPressed: () async {
              await _saveBusinessDetails(
                name: nameCtrl.text,
                gst: gstCtrl.text,
                address: addrCtrl.text,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(_isHindi ? 'सेव करें' : 'Save & Continue'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    gstCtrl.dispose();
    addrCtrl.dispose();
  }

  Future<void> _submitBooking({required bool isLater}) async {
    final spec = _vehicles[_selectedVehicleIndex];
    if (spec.isHeavy) {
      await _ensureHeavyBusinessDetails();
    }

    final stopSummary =
        _extraStops.isEmpty ? '' : _extraStops.join(' -> ');

    await BmtStore.instance.addLoad(
      pickup: _pickup,
      drop: _drop,
      stop2: stopSummary,
      vehicleType: '${spec.name} ($_selectedBody)',
      isHeavy: spec.isHeavy,
      isDirectFleet: false,
      material: _selectedMaterial,
      weightTon: _weightTon,
      distanceKm: _distanceKm,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isLater
              ? (_isHindi
                  ? 'प्री-बुक लोड सेव हो गया (केवल बिल्टी/कमीशन फ़्लो)'
                  : 'Pre-booked load saved')
              : (_isHindi
                  ? 'लोड बुक हो गया · $_selectedBody · $_selectedMaterial'
                  : 'Load booked · $_selectedBody · $_selectedMaterial'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    final spec = _vehicles[_selectedVehicleIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(27.3815, 75.7920),
                initialZoom: 8.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: BmtBrandTheme.osmTileUrl,
                  userAgentPackageName: BmtBrandTheme.osmUserAgent,
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: const [
                        LatLng(27.7420, 75.7880),
                        LatLng(27.3912, 75.9618),
                        LatLng(26.9124, 75.7873),
                      ],
                      strokeWidth: 5,
                      color: _purple,
                    ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/bmt_logo.png',
                        width: 38,
                        height: 38,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _purple,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'BMT',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: _openMultiDropDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _purpleSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '$_pickup → $_drop${_extraStops.isEmpty ? '' : ' (+${_extraStops.length})'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _ink,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.add_circle_rounded,
                                color: _purple,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => setState(() => _isHindi = !_isHindi),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: _purpleSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFD8B4FE)),
                        ),
                        child: Text(
                          _isHindi ? 'हि / EN' : 'EN / हि',
                          style: const TextStyle(
                            color: _purple,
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
          DraggableScrollableSheet(
            controller: _sheetCtrl,
            initialChildSize: 0.40,
            minChildSize: 0.22,
            maxChildSize: 0.84,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(color: Colors.black26, blurRadius: 16),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1D5DB),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isHindi
                              ? 'वाहन चुनें (Max ${spec.maxTons.toStringAsFixed(0)}T)'
                              : 'Select Vehicle (Max ${spec.maxTons.toStringAsFixed(0)}T)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: _ink,
                          ),
                        ),
                        Text(
                          '₹$_estimatedFare',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: _purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 98,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _vehicles.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final v = _vehicles[i];
                          final active = i == _selectedVehicleIndex;
                          return InkWell(
                            onTap: () => _onVehicleTapped(i),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 138,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: active ? _purpleSoft : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: active
                                      ? _purple
                                      : const Color(0xFFE5E7EB),
                                  width: active ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Icon(
                                        Icons.local_shipping_rounded,
                                        color: _purple,
                                        size: 20,
                                      ),
                                      Text(
                                        v.capacityLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    v.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    v.isHeavy ? 'Heavy Fleet' : 'Light Driver',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _cityPresets
                          .map(
                            (city) => ActionChip(
                              label: Text(city),
                              onPressed: () => setState(() => _drop = city),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _onVehicleTapped(
                              _selectedVehicleIndex,
                            ),
                            icon: const Icon(Icons.rv_hookup_rounded, size: 18),
                            label: Text(_selectedBody),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openMaterialPopup,
                            icon: const Icon(Icons.inventory_2_rounded, size: 18),
                            label: Text(
                              _selectedMaterial,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Personal'),
                            selected: !_isBusinessMode,
                            onSelected: (_) =>
                                setState(() => _isBusinessMode = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Business (GST)'),
                            selected: _isBusinessMode,
                            onSelected: (_) async {
                              setState(() => _isBusinessMode = true);
                              if (spec.isHeavy) {
                                await _ensureHeavyBusinessDetails();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    if (spec.isHeavy && _businessName.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _purpleSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_businessName · GST: $_gstNumber · $_businessAddress',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _purple,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _submitBooking(isLater: true),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(_isHindi ? 'Book Later' : 'Book Later'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: () => _submitBooking(isLater: false),
                            style: FilledButton.styleFrom(
                              backgroundColor: _purple,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _isHindi
                                  ? 'Book Now · ₹$_estimatedFare'
                                  : 'Book Now · ₹$_estimatedFare',
                            ),
                          ),
                        ),
                      ],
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
