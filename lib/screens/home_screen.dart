import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_products_screen.dart';

class DiscoverXHomeScreen extends StatefulWidget {
  final String businessId;
  final VoidCallback? onLogout;

  const DiscoverXHomeScreen({
    super.key,
    required this.businessId,
    this.onLogout,
  });

  @override
  State<DiscoverXHomeScreen> createState() =>
      _DiscoverXHomeScreenState();
}
class _DiscoverXHomeScreenState extends State<DiscoverXHomeScreen> {
  static const Color green = Color(0xFF15803D);
  static const Color lightGreen = Color(0xFFF0FDF4);
  static const Color borderGreen = Color(0xFFDCFCE7);
  static const Color textDark = Color(0xFF111827);

  @override
  void initState() {
    super.initState();
    // FINAL: Save login so Home can be resumed + logout can clear it.
    SharedPreferences.getInstance().then((p) async {
      await p.setString('businessId', widget.businessId);
      await p.setBool('registration_done', true);
      await p.setString('last_step', 'home');
    });
  }

  Future<void> _doLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('You will need to select your role again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    // No main.dart change needed: clear + close app.
    // On reopen, your existing main.dart shows Role screen.
    SystemNavigator.pop();
  }

  DocumentReference<Map<String, dynamic>> get businessRef =>
      FirebaseFirestore.instance
          .collection('businesses')
          .doc(widget.businessId);

  String _text(dynamic value, [String fallback = 'Not added']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  List<Map<String, dynamic>> _getProducts(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  bool _isAvailable(Map<String, dynamic> product) {
    if (product['type'] == 'service') return true;

    final quantity = product['qty'];

    if (quantity is num) return quantity > 0;

    if (quantity != null) {
      return _number(quantity) > 0;
    }

    return true;
  }

  Future<void> _updateShopStatus(bool value) async {
    try {
      await businessRef.update({'isOpen': value});

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? 'Your shop is now open.' : 'Your shop is now closed.',
          ),
          backgroundColor: green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update shop status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openAddProducts(
    Map<String, dynamic> business,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductsScreen(
          businessId: widget.businessId,
          shopName: _text(business['name'], 'My Shop'),
          category: _text(business['category'], 'General'),
        ),
      ),
    );
  }

  void _showComingSoon(String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section section is coming soon.'),
        backgroundColor: green,
      ),
    );
  }

  String _registrationLabel(dynamic status) {
    switch (status?.toString().toLowerCase()) {
      case 'verified':
      case 'approved':
      case 'live':
        return 'Verified';
      case 'rejected':
        return 'Needs attention';
      case 'draft':
      case 'pending':
      case 'pending_products':
        return 'Setup in progress';
      default:
        return 'Under review';
    }
  }

  Color _registrationColor(dynamic status) {
    final value = status?.toString().toLowerCase();

    if (value == 'verified' || value == 'approved' || value == 'live') {
      return green;
    }

    if (value == 'rejected') return Colors.red;

    return Colors.orange.shade800;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: businessRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _messageScreen(
              icon: Icons.error_outline,
              title: 'Could not load your shop',
              message: 'Please check your internet connection and try again.',
              action: true,
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: green),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return _messageScreen(
              icon: Icons.store_mall_directory_outlined,
              title: 'Shop not found',
              message: 'We could not find this business account.',
              action: false,
            );
          }

          final business = snapshot.data!.data() ?? {};
          final products = _getProducts(business['stock']);

          final shopName = _text(business['name'], 'My Shop');
          final category = _text(business['category'], 'Business');
          final address = _text(business['address'], 'Address not added');

          final isOpen = business['isOpen'] is bool
              ? business['isOpen'] as bool
              : true;

          final status = business['registrationStatus'];

          final availableCount =
              products.where(_isAvailable).length;

          final outOfStockCount =
              products.length - availableCount;

          return SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeader(
                    shopName,
                    category,
                    address,
                    status,
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildShopStatus(isOpen),

                      const SizedBox(height: 22),

                      _sectionTitle('Shop overview'),
                      const SizedBox(height: 10),

                      _buildOverviewCard(
                        products.length,
                        availableCount,
                        outOfStockCount,
                      ),

                      const SizedBox(height: 22),

                      _sectionTitle('Shop photos'),
                      const SizedBox(height: 10),

                      _buildShopPhotos(business),

                      const SizedBox(height: 22),

                      _sectionTitle('Products and services'),
                      const SizedBox(height: 5),

                      Text(
                        '${products.length} items added',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (products.isEmpty)
                        _buildEmptyProducts()
                      else
                        ...products.take(5).map(
                          (product) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildProductCard(product),
                          ),
                        ),

                      if (products.length > 5)
                        Text(
                          '+ ${products.length - 5} more items',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                      const SizedBox(height: 18),

                      SizedBox(
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddProducts(business),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text(
                            'Add products or services',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      _sectionTitle('Business information'),
                      const SizedBox(height: 10),

                      _buildBusinessDetails(business),

                      const SizedBox(height: 20),

                      _buildAnalyticsNotice(),

                      const SizedBox(height: 25),

                      Center(
                        child: Text(
                          'DiscoverX Merchant',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHeader(
    String shopName,
    String category,
    String address,
    dynamic status,
  ) {
    final statusColor = _registrationColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      decoration: const BoxDecoration(
        color: green,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 9),
              const Text(
                'DiscoverX Merchant',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                ),
                onSelected: (value) {
                  if (value == 'refresh') {
                    setState(() {});
                  } else if (value == 'logout') {
                    _doLogout();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'refresh',
                    child: Text('Refresh dashboard'),
                  ),
                  PopupMenuItem(
                    value: 'logout',
                    child: Text('Logout'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            shopName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$category • $address',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  status?.toString().toLowerCase() == 'verified' ||
                          status?.toString().toLowerCase() == 'approved' ||
                          status?.toString().toLowerCase() == 'live'
                      ? Icons.verified_rounded
                      : Icons.pending_actions_rounded,
                  color: statusColor,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  _registrationLabel(status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopStatus(bool isOpen) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderGreen),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.storefront_rounded,
              color: isOpen ? green : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpen ? 'Your shop is open' : 'Your shop is closed',
                  style: const TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isOpen
                      ? 'Customers can see your shop as open.'
                      : 'Your shop is marked as closed.',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isOpen,
            activeColor: green,
            onChanged: _updateShopStatus,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    int total,
    int available,
    int outOfStock,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderGreen),
      ),
      child: Row(
        children: [
          _overviewItem(
            Icons.inventory_2_outlined,
            '$total',
            'Total items',
          ),
          _verticalDivider(),
          _overviewItem(
            Icons.check_circle_outline,
            '$available',
            'Available',
          ),
          _verticalDivider(),
          _overviewItem(
            Icons.remove_shopping_cart_outlined,
            '$outOfStock',
            'Out of stock',
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: green, size: 21),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 58,
      width: 1,
      color: borderGreen,
    );
  }

  Widget _buildShopPhotos(Map<String, dynamic> business) {
    final images = business['images'];

    final photoLabels = ['Front', 'Right', 'Left', 'Owner'];

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderGreen),
      ),
      child: Row(
        children: List.generate(4, (index) {
          String? imageUrl;

          if (images is List && index < images.length) {
            final value = images[index];
            if (value is String && value.startsWith('http')) {
              imageUrl = value;
            }
          }

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == 3 ? 0 : 8,
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 65,
                      width: double.infinity,
                      color: lightGreen,
                      child: imageUrl == null
                          ? const Icon(
                              Icons.add_a_photo_outlined,
                              color: green,
                              size: 22,
                            )
                          : Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(
                                Icons.broken_image_outlined,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    photoLabels[index],
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final name = _text(product['name'], 'Unnamed item');
    final type = _text(product['type'], 'product');
    final unit = _text(product['unit'], '');
    final price = _number(product['price']);
    final available = _isAvailable(product);

    final imageUrl = product['imageUrl']?.toString() ?? '';

    final quantity = product['qty'];

    final subtitle = type == 'service'
        ? 'Service • $unit'
        : 'Quantity: ${quantity ?? 0} $unit';

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderGreen),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 58,
              width: 58,
              color: lightGreen,
              child: imageUrl.startsWith('http')
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(
                        Icons.image_not_supported_outlined,
                        color: green,
                      ),
                    )
                  : const Icon(
                      Icons.inventory_2_outlined,
                      color: green,
                    ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '₹${price.toStringAsFixed(2)} / $unit',
                  style: const TextStyle(
                    fontSize: 12,
                    color: green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: available ? lightGreen : Colors.red.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              available ? 'Available' : 'Out',
              style: TextStyle(
                color: available ? green : Colors.red,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderGreen),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 40,
            color: green,
          ),
          SizedBox(height: 10),
          Text(
            'No products added yet',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add your first product or service to display it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessDetails(Map<String, dynamic> business) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderGreen),
      ),
      child: Column(
        children: [
          _detailRow('Owner', _text(business['ownerName'])),
          _detailRow('Phone', _text(business['phone'])),
          _detailRow('Address', _text(business['address'])),
          _detailRow('GST', _text(business['gst'], 'Not provided')),
          _detailRow(
            'Description',
            _text(business['description']),
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    bool last = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFFF0F0F0)),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: borderGreen),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.insights_rounded,
            color: green,
            size: 21,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business insights',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Views, calls and customer activity will appear here when analytics tracking is connected.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: textDark,
      ),
    );
  }

  Widget _messageScreen({
    required IconData icon,
    required String title,
    required String message,
    required bool action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: green),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (action) ...[
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => setState(() {}),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFEEEEEE)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', true, () {}),
              _navItem(
                Icons.inventory_2_outlined,
                'Products',
                false,
                () => _showComingSoon('Products'),
              ),
              _navItem(
                Icons.star_border_rounded,
                'Reviews',
                false,
                () => _showComingSoon('Reviews'),
              ),
              _navItem(
                Icons.bar_chart_rounded,
                'Insights',
                false,
                () => _showComingSoon('Insights'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? green : Colors.black45,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: selected ? green : Colors.black45,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
