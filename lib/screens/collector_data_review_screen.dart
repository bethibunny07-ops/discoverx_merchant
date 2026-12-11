import 'dart:io';
import 'package:flutter/material.dart';

class CollectorDataReviewScreen extends StatefulWidget {
  final String shopName;
  final String address;
  final String ownerName;
  final String mobile;
  final String category;
  final double lat;
  final double lng;
  final String? bannerPath;
  final File ownerPhoto;

  const CollectorDataReviewScreen({
    super.key,
    required this.shopName,
    required this.lat,
    required this.lng,
    required this.address,
    required this.ownerName,
    required this.mobile,
    this.bannerPath,
    required this.category,
    required this.ownerPhoto,
  });

  @override
  State<CollectorDataReviewScreen> createState() => _CollectorDataReviewScreenState();
}

class _CollectorDataReviewScreenState extends State<CollectorDataReviewScreen> {
  bool isSubmitting = false;

  final Map<String, String> collectorData = {
    'shopPhotos': '3 Photos (Front, Inside, Banner)',
    'timings': '9:00 AM - 10:00 PM (All Days)',
    'services': 'Dining, Takeaway, Home Delivery',
    'description': 'Famous local restaurant with authentic taste',
    'addedBy': 'Normal User ID: user_12839 (For Reward)',
  };

  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color lightGreenBg = Color(0xFFF0FDF4);
  static const Color lightGreenCard = Color(0xFFDCFCE7);
  static const Color borderGreen = Color(0xFFBBF7D0);

  Future<void> directVerifyAndMakeLive() async {
    if (isSubmitting) return;
    setState(() => isSubmitting = true);
    try {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      setState(() => isSubmitting = false);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: lightGreenBg, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.verified_rounded, color: primaryGreen, size: 24)),
              const SizedBox(width: 10),
              const Expanded(child: Text('Demo Complete', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
            ],
          ),
          content: Text('${widget.shopName} has completed the demonstration flow. The shop has NOT been published to DiscoverX yet.', style: const TextStyle(fontSize: 13, color: Colors.black87)),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('DONE - GO TO HOME', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: darkGreen, content: Text('Something went wrong: $e', style: const TextStyle(color: Colors.white))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Collector Data Found', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF111827), fontSize: 17)),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: primaryGreen),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: lightGreenBg)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: lightGreenBg, border: Border.all(color: borderGreen, width: 1.4), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: lightGreenCard, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.auto_awesome_rounded, color: darkGreen, size: 22)),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'hasCollectorData = TRUE\nSample community data is displayed below.\nLive collector data has not been connected.',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: darkGreen, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Auto-Imported Data (Demo)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
            const SizedBox(height: 12),
            _buildDataCard('Shop Photos', collectorData['shopPhotos']!, Icons.photo_library_rounded),
            _buildDataCard('Shop Timings', collectorData['timings']!, Icons.access_time_rounded),
            _buildDataCard('Services', collectorData['services']!, Icons.room_service_rounded),
            _buildDataCard('Description', collectorData['description']!, Icons.description_rounded),
            _buildDataCard('Collected By', collectorData['addedBy']!, Icons.person_rounded),
            const SizedBox(height: 20),
            Container(height: 1, color: lightGreenBg),
            const SizedBox(height: 16),
            const Text('Owner Verification (Current Merchant)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderGreen, width: 1.3)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 92, width: 92,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: borderGreen, width: 1.5)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.file(widget.ownerPhoto, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.person_rounded, size: 40, color: primaryGreen))),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.ownerName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827))),
                        const SizedBox(height: 4),
                        Text(widget.mobile, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        const SizedBox(height: 3),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: lightGreenBg, borderRadius: BorderRadius.circular(20)), child: Text(widget.category, style: const TextStyle(color: darkGreen, fontSize: 11, fontWeight: FontWeight.w700))),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: lightGreenBg, shape: BoxShape.circle), child: const Icon(Icons.check_circle_rounded, size: 14, color: primaryGreen)),
                            const SizedBox(width: 5),
                            const Text('Selfie Captured', style: TextStyle(fontSize: 12, color: primaryGreen, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: isSubmitting ? null : directVerifyAndMakeLive,
                icon: isSubmitting ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.verified_rounded),
                label: Text(isSubmitting ? 'PLEASE WAIT...' : 'DIRECT VERIFY & CONTINUE', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.5)),
              ),
            ),
            const SizedBox(height: 12),
            const Center(child: Text('Demo flow only — database publishing and reward notifications are not connected.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black45, fontWeight: FontWeight.w500))),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: borderGreen, width: 1.2)),
      child: ListTile(
        leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: lightGreenBg, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: darkGreen, size: 20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF111827))),
        subtitle: Text(value, style: const TextStyle(fontSize: 12.5, color: Colors.black87, height: 1.3)),
        trailing: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: lightGreenBg, shape: BoxShape.circle), child: const Icon(Icons.verified_rounded, color: primaryGreen, size: 16)),
      ),
    );
  }
}