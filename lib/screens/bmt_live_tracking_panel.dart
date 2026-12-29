import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class BmtLiveEntityLocation {
  final String id;
  final String vehicleNo;
  final String vehicleType;
  final String driverName;
  final String transporterName;
  final String roleSource; // 'Customer App' | 'Direct Fleet'
  final String areaLabel;
  final double lat;
  final double lng;
  final String etaText;
  final String statusText;

  const BmtLiveEntityLocation({
    required this.id,
    required this.vehicleNo,
    required this.vehicleType,
    required this.driverName,
    required this.transporterName,
    required this.roleSource,
    required this.areaLabel,
    required this.lat,
    required this.lng,
    required this.etaText,
    required this.statusText,
  });

  String get mapsUrl =>
      'https://maps.google.com/?q=${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';
}

class BmtLiveTrackingPanel extends StatefulWidget {
  final bool isHindi;

  const BmtLiveTrackingPanel({
    super.key,
    required this.isHindi,
  });

  @override
  State<BmtLiveTrackingPanel> createState() => _BmtLiveTrackingPanelState();
}

class _BmtLiveTrackingPanelState extends State<BmtLiveTrackingPanel> {
  static const Color _headerBlue = Color(0xFF437EC6);
  static const Color _plum = Color(0xFF4A154B);
  static const Color _whatsappGreen = Color(0xFF16A34A);

  String _filterRole = 'All'; // 'All' | 'Customer App' | 'Direct Fleet'
  BmtLiveEntityLocation? _selected;

  final List<BmtLiveEntityLocation> _entities = const [
    BmtLiveEntityLocation(
      id: 'TR0138',
      vehicleNo: 'RJ23GA4412',
      vehicleType: 'Eicher 17ft',
      driverName: 'Ramesh Gurjar',
      transporterName: 'Shekhawati Fleet Co.',
      roleSource: 'Customer App',
      areaLabel: 'NH-52 near Shahpura (Neem Ka Thana -> Jaipur)',
      lat: 27.3912,
      lng: 75.9618,
      etaText: '38 min',
      statusText: 'In-Transit',
    ),
    BmtLiveEntityLocation(
      id: 'TR0139',
      vehicleNo: 'RJ14GC8891',
      vehicleType: 'Truck (10 Wheel)',
      driverName: 'Suresh Yadav',
      transporterName: 'Aravali Cargo Movers',
      roleSource: 'Direct Fleet',
      areaLabel: 'Behror Highway (Kotputli -> Delhi)',
      lat: 27.8876,
      lng: 76.2834,
      etaText: '1h 45m',
      statusText: 'Direct Fleet (0% Comm.)',
    ),
    BmtLiveEntityLocation(
      id: 'TR0140',
      vehicleNo: 'RJ23GB1120',
      vehicleType: 'Ape (3 Wheeler)',
      driverName: 'Vikram Jat',
      transporterName: 'Direct Driver',
      roleSource: 'Customer App',
      areaLabel: 'Near Ringus Bypass (Neem Ka Thana -> Sikar)',
      lat: 27.3654,
      lng: 75.5682,
      etaText: '22 min',
      statusText: 'Loading / Moving',
    ),
    BmtLiveEntityLocation(
      id: 'TR0141',
      vehicleNo: 'RJ23GE9021',
      vehicleType: 'Eicher 19ft',
      driverName: 'Mahesh Sharma',
      transporterName: 'Shekhawati Fleet Co.',
      roleSource: 'Customer App',
      areaLabel: 'Jaipur Bypass',
      lat: 26.9821,
      lng: 75.7920,
      etaText: '3h 10m',
      statusText: 'Assigned',
    ),
  ];

  String _buildWhatsAppMessage(BmtLiveEntityLocation item) {
    return 'BookMyTrucks Live Location\n'
        'Trip: ${item.id}\n'
        'Vehicle: ${item.vehicleNo} (${item.vehicleType})\n'
        'Driver: ${item.driverName}\n'
        'Transporter: ${item.transporterName}\n'
        'Mode: ${item.roleSource}\n'
        'Area: ${item.areaLabel}\n'
        'Status: ${item.statusText} (ETA ${item.etaText})\n'
        'Map: ${item.mapsUrl}';
  }

  Future<void> _sendDirectWhatsApp(BmtLiveEntityLocation item) async {
    final text = _buildWhatsAppMessage(item);
    final encoded = Uri.encodeComponent(text);
    final appUri = Uri.parse('whatsapp://send?text=$encoded');
    final webUri = Uri.parse('https://wa.me/?text=$encoded');

    try {
      final launched = await launchUrl(
        appUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isHindi
                ? 'WhatsApp नहीं खुला — लोकेशन मैसेज कॉपी हो गया।'
                : 'WhatsApp unavailable — location text copied.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _entities.where((e) {
      if (_filterRole == 'All') return true;
      return e.roleSource == _filterRole;
    }).toList();

    final active = _selected ?? (filtered.isNotEmpty ? filtered.first : null);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.my_location_rounded, color: _headerBlue, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.isHindi
                      ? 'लाइव लोकेशन (गाड़ी / ड्राइवर / ट्रांसपोर्टर)'
                      : 'Live Location (Vehicle / Driver / Transporter)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Wrap(
                spacing: 6,
                children: ['All', 'Customer App', 'Direct Fleet'].map((tag) {
                  final sel = _filterRole == tag;
                  return ChoiceChip(
                    label: Text(tag, style: const TextStyle(fontSize: 11)),
                    selected: sel,
                    selectedColor: _headerBlue,
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : const Color(0xFF1F2937),
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _filterRole = tag),
                  );
                }).toList(),
              ),
            ],
          ),
          if (active != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${active.vehicleNo} · ${active.driverName} (${active.transporterName})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: _plum,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${active.areaLabel} · GPS ${active.lat.toStringAsFixed(4)}, ${active.lng.toStringAsFixed(4)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _sendDirectWhatsApp(active),
                    icon: const Icon(Icons.share_rounded, size: 16),
                    label: const Text('WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _whatsappGreen,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...filtered.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: active?.id == item.id
                    ? const Color(0xFFEAF2FC)
                    : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selected = item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.vehicleNo} (${item.vehicleType}) · ${item.roleSource}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${item.driverName} · ${item.transporterName}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          Text(
                            '${item.areaLabel} · ETA ${item.etaText}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _headerBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _sendDirectWhatsApp(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _whatsappGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'WhatsApp',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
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
