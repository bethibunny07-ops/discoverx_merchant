import 'package:flutter/material.dart';
import 'basic_details.dart';

class CategorySelectScreen extends StatefulWidget {
  final bool isMerchant;
  const CategorySelectScreen({super.key, required this.isMerchant});

  @override
  State<CategorySelectScreen> createState() => _CategorySelectScreenState();
}

class _CategorySelectScreenState extends State<CategorySelectScreen> {
  // Discovery Green & White Theme
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color darkGreen = Color(0xFF15803D);
  static const Color lightGreenBg = Color(0xFFDCFCE7);
  static const Color scaffoldBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE2FBE8);

  final List<Map<String, dynamic>> categories = [
    {'name': 'Grocery / Kirana', 'icon': Icons.local_grocery_store},
    {'name': 'Medical / Pharmacy', 'icon': Icons.local_pharmacy},
    {'name': 'Restaurant / Food', 'icon': Icons.restaurant},
    {'name': 'Clothing / Fashion', 'icon': Icons.checkroom},
    {'name': 'Electronics', 'icon': Icons.electrical_services},
    {'name': 'Mobile Shop', 'icon': Icons.phone_iphone},
    {'name': 'Footwear', 'icon': Icons.shopping_bag},
    {'name': 'Salon / Spa', 'icon': Icons.content_cut},
    {'name': 'Gym / Fitness', 'icon': Icons.fitness_center},
    {'name': 'Bakery / Sweets', 'icon': Icons.cake},
    {'name': 'Hardware', 'icon': Icons.handyman},
    {'name': 'Stationery / Books', 'icon': Icons.menu_book},
    {'name': 'Jewellery', 'icon': Icons.diamond},
    {'name': 'Furniture', 'icon': Icons.chair},
    {'name': 'Automobile / Garage', 'icon': Icons.car_repair},
    {'name': 'Laundry', 'icon': Icons.local_laundry_service},
    {'name': 'Pet Shop', 'icon': Icons.pets},
    {'name': 'Gift Shop', 'icon': Icons.card_giftcard},
    {'name': 'Vegetables / Fruits', 'icon': Icons.eco},
    {'name': 'Dairy / Milk', 'icon': Icons.water_drop},
    {'name': 'Liquor / Wine', 'icon': Icons.liquor},
    {'name': 'Other', 'icon': Icons.category},
  ];

  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    var filtered = categories
        .where((c) => c['name'].toString().toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFESSIONAL TOP HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
                  Text(widget.isMerchant ? 'Merchant Setup' : 'Explorer Setup', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF111827))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(20), border: Border.all(color: cardBorder)),
                    child: const Text('STEP 1 OF 5', style: TextStyle(color: primaryGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(value: 0.2, minHeight: 6, backgroundColor: const Color(0xFFF0FDF4), valueColor: const AlwaysStoppedAnimation(primaryGreen)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
              child: Text('Select Category (${filtered.length})', style: const TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.w700, fontSize: 22)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Choose what your shop sells. You can change it later.', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => searchQuery = v),
                cursorColor: primaryGreen,
                decoration: InputDecoration(
                  hintText: 'Search category...',
                  hintStyle: const TextStyle(color: Colors.black38),
                  prefixIcon: const Icon(Icons.search, color: primaryGreen),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: cardBorder, width: 1.5)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: primaryGreen, width: 1.8)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.35, crossAxisSpacing: 14, mainAxisSpacing: 14),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  var cat = filtered[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => BasicDetailsScreen(selectedCategory: cat['name'])));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cardBorder, width: 1.5),
                        boxShadow: [BoxShadow(color: primaryGreen.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(height: 56, width: 56, decoration: BoxDecoration(color: lightGreenBg, borderRadius: BorderRadius.circular(14)), child: Icon(cat['icon'], size: 28, color: darkGreen)),
                          const SizedBox(height: 12),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(cat['name'], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF111827), height: 1.2))),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              color: const Color(0xFFF0FDF4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.verified, size: 16, color: primaryGreen),
                  const SizedBox(width: 6),
                  Text(widget.isMerchant ? 'Discovery Merchant • Green & White Verified' : 'Discovery Explorer • Green & White Verified', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: darkGreen, letterSpacing: 0.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}