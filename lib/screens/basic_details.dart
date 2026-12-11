import 'package:flutter/material.dart';
import 'owner_verification_screen.dart';

class BasicDetailsScreen extends StatefulWidget {
  final String? selectedCategory;
  final String shopName;
  final double lat;
  final double lng;
  final String address;

  const BasicDetailsScreen({
    super.key,
    this.selectedCategory,
    this.shopName = '',
    this.lat = 0.0,
    this.lng = 0.0,
    this.address = '',
  });

  @override
  State<BasicDetailsScreen> createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen> {
  final ownerNameController = TextEditingController();
  final mobileController = TextEditingController();
  final bannerNameController = TextEditingController();
  final gstController = TextEditingController();
  final descriptionController = TextEditingController();
  final shopNameController = TextEditingController();

  // Discovery Green & White
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color lightGreenBg = Color(0xFFF0FDF4);
  static const Color lightGreenCard = Color(0xFFDCFCE7);
  static const Color borderGreen = Color(0xFFBBF7D0);

  @override
  void initState() {
    super.initState();
    shopNameController.text = widget.shopName;
  }

  @override
  void dispose() {
    ownerNameController.dispose();
    mobileController.dispose();
    bannerNameController.dispose();
    gstController.dispose();
    descriptionController.dispose();
    shopNameController.dispose();
    super.dispose();
  }

  void continueToVerification() {
    final shopName = shopNameController.text.trim();
    final ownerName = ownerNameController.text.trim();
    final mobile = mobileController.text.trim();

    if (shopName.isEmpty || ownerName.isEmpty || mobile.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: darkGreen,
          content: Text('Please fill in all required fields.', style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerVerificationScreen(
          shopName: shopName,
          lat: widget.lat,
          lng: widget.lng,
          address: widget.address,
          ownerName: ownerName,
          mobile: mobile,
          bannerPath: bannerNameController.text.trim().isEmpty ? null : bannerNameController.text.trim(),
          category: widget.selectedCategory ?? 'General',
          gst: gstController.text.trim().isEmpty ? null : gstController.text.trim(),
          description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
        ),
      ),
    );
  }

  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
      floatingLabelStyle: const TextStyle(color: primaryGreen, fontWeight: FontWeight.w600),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderGreen, width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryGreen, width: 1.8),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: primaryGreen),
        title: Text(
          widget.selectedCategory ?? 'Basic Details',
          style: const TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.w700, fontSize: 19),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: lightGreenBg),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            if (widget.selectedCategory != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: lightGreenBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderGreen, width: 1.4),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: lightGreenCard, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.category_rounded, color: darkGreen, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Category: ${widget.selectedCategory}',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: darkGreen, fontSize: 14),
                      ),
                    ),
                    const Icon(Icons.check_circle, color: primaryGreen, size: 20),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            TextField(
              controller: shopNameController,
              textCapitalization: TextCapitalization.words,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('Shop Name *'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ownerNameController,
              textCapitalization: TextCapitalization.words,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('Owner Name *'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.phone,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('Mobile Number *'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: bannerNameController,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('Banner Name'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: gstController,
              textCapitalization: TextCapitalization.characters,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('GST (Optional)'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              cursorColor: primaryGreen,
              decoration: fieldDecoration('Description'),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: primaryGreen.withOpacity(0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: continueToVerification,
                child: const Text('NEXT', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.2)),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Discovery • Green & White Secure',
              style: TextStyle(fontSize: 11, color: darkGreen, fontWeight: FontWeight.w600, letterSpacing: 0.4),
            )
          ],
        ),
      ),
    );
  }
}