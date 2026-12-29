import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BmtBookingStatusScreen extends StatelessWidget {
  static const Color _plum = Color(0xFF4A154B);
  static const Color _softPlum = Color(0xFFF5EEF6);

  final bool isHindi;
  final String bookingId;
  final String otpCode;
  final String pickup;
  final String drop;
  final String multiDrop;
  final String vehicleName;
  final String routeLabel;
  final String material;
  final String tons;
  final String km;
  final int fare;

  const BmtBookingStatusScreen({
    super.key,
    required this.isHindi,
    required this.bookingId,
    required this.otpCode,
    required this.pickup,
    required this.drop,
    this.multiDrop = '',
    required this.vehicleName,
    required this.routeLabel,
    required this.material,
    required this.tons,
    required this.km,
    required this.fare,
  });

  String _shareSummary() {
    final route = multiDrop.trim().isEmpty
        ? '$pickup -> $drop'
        : '$pickup -> $drop (Via: ${multiDrop.trim()})';
    return 'BookMyTrucks Booking $bookingId\n'
        'Route: $route ($km KM)\n'
        'Vehicle: $vehicleName ($routeLabel)\n'
        'Material: $material · ${tons}T\n'
        'Fare: Rs.$fare\n'
        'OTP: $otpCode';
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
          isHindi ? 'बुकिंग कन्फ़र्मेशन' : 'Booking Confirmation',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _softPlum,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD5BED8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: _plum,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isHindi
                              ? 'लोड बुकिंग कन्फ़र्म हो गई है'
                              : 'Your Load Booking is Confirmed',
                          style: const TextStyle(
                            color: _plum,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isHindi
                        ? 'ड्राइवर / ट्रांसपोर्टर को लोड अलर्ट भेज दिया गया है। अनलोडिंग के समय OTP साझा करें।'
                        : 'Load alert dispatched to driver/transporter. Share OTP at delivery.',
                    style: const TextStyle(
                      color: Color(0xFF374151),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID: $bookingId',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isHindi ? 'डिलीवरी OTP' : 'Delivery OTP',
                              style: const TextStyle(
                                color: _plum,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          otpCode,
                          style: const TextStyle(
                            color: _plum,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    label: isHindi ? 'रूट' : 'Route',
                    value: multiDrop.trim().isEmpty
                        ? '$pickup → $drop'
                        : '$pickup → $drop (${multiDrop.trim()})',
                  ),
                  _DetailRow(
                    label: isHindi ? 'वाहन' : 'Vehicle',
                    value: '$vehicleName · $routeLabel',
                  ),
                  _DetailRow(
                    label: isHindi ? 'मटेरियल' : 'Material',
                    value: '$material · ${tons}T · $km KM',
                  ),
                  _DetailRow(
                    label: isHindi ? 'अनुमानित भाड़ा' : 'Estimated Fare',
                    value: '₹$fare',
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _shareSummary()));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isHindi
                          ? 'बुकिंग डिटेल और OTP कॉपी हो गए।'
                          : 'Booking details and OTP copied.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, color: _plum),
              label: Text(
                isHindi
                    ? 'डिटेल कॉपी करें (WhatsApp के लिए)'
                    : 'Copy Details (for WhatsApp)',
                style: const TextStyle(
                  color: _plum,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _plum),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _plum,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isHindi
                    ? 'मैप डैशबोर्ड पर वापस जाएँ'
                    : 'Back to Map Dashboard',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: highlight
                    ? const Color(0xFF4A154B)
                    : const Color(0xFF111827),
                fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
                fontSize: highlight ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
