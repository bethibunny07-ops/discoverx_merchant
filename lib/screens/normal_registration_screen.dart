import 'dart:io';
 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
 
import 'add_products_screen.dart';
 
// DiscoverX green and white palette.
// Tip: once every screen uses these, move them into one shared file
// (for example lib/theme/app_colors.dart) so the whole app changes together.
const Color _kGreen = Color(0xFF1E8E3E); // main green: app bar, primary buttons
const Color _kDarkGreen = Color(0xFF136B2C); // headings and emphasis
const Color _kLightGreen = Color(0xFFE8F5E9); // soft green card backgrounds
const Color _kBorderGreen = Color(0xFFA5D6A7); // empty/inactive borders
const Color _kWhite = Colors.white;
 
class NormalRegistrationScreen extends StatefulWidget {
  final String shopName;
  final double lat;
  final double lng;
  final String address;
  final String ownerName;
  final String mobile;
  final String? bannerPath;
  final String category;
  final File ownerPhoto;
  final String? gst;
  final String? description;
 
  const NormalRegistrationScreen({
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
    this.gst,
    this.description,
  });
 
  @override
  State<NormalRegistrationScreen> createState() =>
      _NormalRegistrationScreenState();
}
 
class _NormalRegistrationScreenState
    extends State<NormalRegistrationScreen> {
  final ImagePicker _picker = ImagePicker();
 
  File? shopFrontPhoto;
  File? shopRightPhoto;
  File? shopLeftPhoto;
 
  bool isSubmitting = false;
 
  Future<void> pickPhoto(String side) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
 
      if (picked == null || !mounted) return;
 
      setState(() {
        final photo = File(picked.path);
 
        if (side == 'front') {
          shopFrontPhoto = photo;
        } else if (side == 'right') {
          shopRightPhoto = photo;
        } else if (side == 'left') {
          shopLeftPhoto = photo;
        }
      });
    } catch (e) {
      if (!mounted) return;
 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not capture photo: $e')),
      );
    }
  }
 
  String get firestoreCategory {
    final value = widget.category.trim().toLowerCase();
 
    switch (value) {
      case 'restaurant':
        return 'restaurant';
      case 'cafe / bakery':
      case 'cafe':
      case 'bakery':
        return 'cafe';
      default:
        return value;
    }
  }
 
  String? validateRegistration() {
    if (widget.shopName.trim().isEmpty ||
        widget.ownerName.trim().isEmpty ||
        widget.mobile.trim().isEmpty) {
      return 'Shop name, owner name, and mobile number are required.';
    }
 
    if (shopFrontPhoto == null ||
        shopRightPhoto == null ||
        shopLeftPhoto == null) {
      return 'Please capture all three shop photos.';
    }
 
    if (!widget.lat.isFinite ||
        !widget.lng.isFinite ||
        widget.lat < -90 ||
        widget.lat > 90 ||
        widget.lng < -180 ||
        widget.lng > 180) {
      return 'Invalid GPS coordinates. Please capture the shop location again.';
    }
 
    // For shop registration, 0,0 is treated as a likely missing
    // location. It is geographically valid, but unlikely to be a
    // real shop location. Verify it before saving.
    if (widget.lat == 0 && widget.lng == 0) {
      return 'Shop location is missing. Please go back and capture the real GPS location.';
    }
 
    final address = widget.address.trim();
 
    if (address.isEmpty ||
        address.toLowerCase().contains('address fetch failed')) {
      return 'Shop address is missing. Please go back and retry address detection.';
    }
 
    return null;
  }
 
  Future<void> submitRegistration() async {
    if (isSubmitting) return;
 
    final validationError = validateRegistration();
 
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationError),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }
 
    setState(() => isSubmitting = true);
 
    try {
      final businessRef = await FirebaseFirestore.instance
          .collection('businesses')
          .add({
        'name': widget.shopName.trim(),
        'category': firestoreCategory,
        'address': widget.address.trim(),
        'location': GeoPoint(widget.lat, widget.lng),
        'latitude': widget.lat,
        'longitude': widget.lng,
        'ownerName': widget.ownerName.trim(),
        'phone': widget.mobile.trim(),
        'gst': widget.gst?.trim() ?? '',
        'description': widget.description?.trim() ?? '',
        'images': <String>[],
        'stock': <Map<String, dynamic>>[],
        'rating': 0.0,
        'noOfReviews': 0,
        'isOpen': true,
        'registrationStatus': 'draft',
        'photoUploadPending': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
 
      if (!mounted) return;
 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _kGreen,
          content: Text(
            'Shop details saved! Document ID: ${businessRef.id}',
            style: const TextStyle(color: _kWhite),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
 
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddProductsScreen(
            businessId: businessRef.id,
            shopName: widget.shopName.trim(),
            category: widget.category,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save shop: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWhite,
      appBar: AppBar(
        title: const Text(
          'TASK 5 - New Shop Final',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: _kGreen,
        foregroundColor: _kWhite, // title, back arrow and status bar icons
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary card: soft green fill with a green border.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _kLightGreen,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kGreen),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SHOP REGISTRATION',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _kDarkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Shop: ${widget.shopName}'),
                  Text('Owner: ${widget.ownerName}'),
                  Text('Category: ${widget.category}'),
                  if (widget.gst != null && widget.gst!.isNotEmpty)
                    Text('GST: ${widget.gst}'),
                  Text('Address: ${widget.address}'),
                  const SizedBox(height: 6),
                  Text(
                    'Coordinates: ${widget.lat}, ${widget.lng}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Shop photos remain on this device for now; '
                    'they are not uploaded to Firebase.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Shop Photos (Required) *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _kDarkGreen,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: photoBox(
                    shopFrontPhoto,
                    'Shop Front',
                    'front',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: photoBox(
                    shopRightPhoto,
                    'Shop Right',
                    'right',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: photoBox(
                shopLeftPhoto,
                'Shop Left',
                'left',
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Owner Selfie',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _kDarkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kGreen, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  widget.ownerPhoto,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.person, size: 40, color: _kGreen),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Primary action: solid green, white text.
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kGreen,
                  foregroundColor: _kWhite,
                  disabledBackgroundColor: _kBorderGreen,
                  disabledForegroundColor: _kWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                    isSubmitting ? null : submitRegistration,
                child: isSubmitting
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'SAVE SHOP & ADD PRODUCTS ->',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  // Photo box: white with a pale green border when empty,
  // solid green border once a photo is taken.
  Widget photoBox(File? file, String label, String side) {
    return GestureDetector(
      onTap: isSubmitting ? null : () => pickPhoto(side),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          border: Border.all(
            color: file == null ? _kBorderGreen : _kGreen,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: file == null ? _kLightGreen : _kWhite,
        ),
        child: file == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt, size: 30, color: _kGreen),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _kDarkGreen,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  file,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }
}
 
