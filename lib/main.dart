import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'firebase_options.dart';
import 'screens/shop_identity_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DiscoverXMerchantApp());
}

class DiscoverXMerchantApp extends StatelessWidget {
  const DiscoverXMerchantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DiscoverX Merchant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF16A34A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A34A),
          primary: const Color(0xFF16A34A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF0FDF4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF16A34A),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
          ),
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// FIXED: Remembers role + last page + registration done
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final prefs = snapshot.data!;
        final String? businessId = prefs.getString('businessId');
        final bool done = prefs.getBool('registration_done') ?? false;
        final String? savedRole = prefs.getString('discoverx_role');

        // 1. Shop already created -> Home, even after 2-3 days
        if (done && businessId != null && businessId.isNotEmpty) {
          return DiscoverXHomeScreen(
            businessId: businessId,
            onLogout: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const RoleSelectorScreen(),
                ),
                (route) => false,
              );
            },
          );
        }
        // 2. Role saved but shop not finished -> Category
        if (savedRole == 'merchant') {
          return const CategorySelectScreen(isMerchant: true);
        }
        if (savedRole == 'explorer') {
          return const CategorySelectScreen(isMerchant: false);
        }
        // 3. New user -> Role
        return const RoleSelectorScreen();
      },
    );
  }
}
// NEW: Home after registration - stops Category loop
class MyShopHomeScreen extends StatelessWidget {
  final String shopName;
  final String category;
  final bool isMerchant;
  const MyShopHomeScreen({
    super.key,
    required this.shopName,
    required this.category,
    required this.isMerchant,
  });

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectorScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DiscoverX'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.store, size: 80, color: Color(0xFF16A34A)),
            const SizedBox(height: 16),
            Text(shopName,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            Text(category, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text(isMerchant ? 'Merchant' : 'Explorer'),
            const SizedBox(height: 8),
            const Text('Your shop is saved. You are logged in.'),
          ],
        ),
      ),
    );
  }
}

// NEW: If app was closed on Final page, come back here - not Category
class ResumeFinalScreen extends StatelessWidget {
  final String shopName;
  final String category;
  final bool isMerchant;
  const ResumeFinalScreen({
    super.key,
    required this.shopName,
    required this.category,
    required this.isMerchant,
  });

  Future<void> _complete(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('registration_done', true);
    await prefs.setString('last_step', 'home');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MyShopHomeScreen(
          shopName: shopName,
          category: category,
          isMerchant: isMerchant,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Final - Review')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You were on Final page',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Shop: $shopName'),
            Text('Category: $category'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _complete(context),
                child: const Text('COMPLETE ADD -> GO TO HOME'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  Future<void> _saveRoleAndGo(BuildContext context, bool isMerchant) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMerchant', isMerchant);
    await prefs.setString(
        'discoverx_role', isMerchant ? 'merchant' : 'explorer');
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CategorySelectScreen(isMerchant: isMerchant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'DiscoverX',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14532D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose your role to continue',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 40),
              _roleCard(
                title: 'Explorer',
                subtitle: 'Explore nearby services\nand offers',
                imagePath: 'assets/images/commoner.png',
                bgColor: const Color(0xFFF0FDF4),
                borderColor: const Color(0xFF16A34A),
                onTap: () => _saveRoleAndGo(context, false),
                context: context,
              ),
              const SizedBox(height: 24),
              _roleCard(
                title: 'Merchant',
                subtitle: 'List your business and\nmanage offers',
                imagePath: 'assets/images/merchant.png',
                bgColor: const Color(0xFFF0FDF4),
                borderColor: const Color(0xFF14532D),
                onTap: () => _saveRoleAndGo(context, true),
                context: context,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required String title,
    required String subtitle,
    required String imagePath,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black12,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              child: Image.asset(
                imagePath,
                width: 130,
                height: 180,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Padding(
                  padding: EdgeInsets.all(20),
                  child: Icon(
                    Icons.image,
                    size: 60,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryModel {
  final int id;
  final String name;
  final IconData icon;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class CategorySelectScreen extends StatefulWidget {
  final bool isMerchant;
  const CategorySelectScreen({super.key, this.isMerchant = true});

  @override
  State<CategorySelectScreen> createState() =>
      _CategorySelectScreenState();
}

class _CategorySelectScreenState
    extends State<CategorySelectScreen> {
  final List<CategoryModel> categories = [
    CategoryModel(id: 1, name: 'Kirana', icon: Icons.shopping_cart),
    CategoryModel(id: 2, name: 'Medical', icon: Icons.local_pharmacy),
    CategoryModel(id: 3, name: 'Restaurant', icon: Icons.restaurant),
    CategoryModel(id: 4, name: 'Cafe / Bakery', icon: Icons.coffee),
    CategoryModel(id: 5, name: 'Clothes', icon: Icons.checkroom),
    CategoryModel(id: 6, name: 'Footwear', icon: Icons.hiking),
    CategoryModel(id: 7, name: 'Mobile / Electronics', icon: Icons.phone_iphone),
    CategoryModel(id: 8, name: 'Electrical / Hardware', icon: Icons.handyman),
    CategoryModel(id: 9, name: 'Saloon / Beauty', icon: Icons.face),
    CategoryModel(id: 10, name: 'Gym / Fitness', icon: Icons.fitness_center),
    CategoryModel(id: 11, name: 'Books / Stationery', icon: Icons.book),
    CategoryModel(id: 12, name: 'Toys / Kids', icon: Icons.toys),
    CategoryModel(id: 13, name: 'Jewellery', icon: Icons.diamond),
    CategoryModel(id: 14, name: 'Furniture', icon: Icons.chair),
    CategoryModel(id: 15, name: 'Auto Service', icon: Icons.car_repair),
    CategoryModel(id: 16, name: 'Car Showroom', icon: Icons.directions_car),
    CategoryModel(id: 17, name: 'Bike Showroom', icon: Icons.two_wheeler),
    CategoryModel(id: 18, name: 'Petrol Pump', icon: Icons.local_gas_station),
    CategoryModel(id: 19, name: 'Liquor Shop', icon: Icons.wine_bar),
    CategoryModel(id: 20, name: 'Paan / Cigarette', icon: Icons.smoking_rooms),
    CategoryModel(id: 21, name: 'Dairy / Milk', icon: Icons.egg),
    CategoryModel(id: 22, name: 'Others', icon: Icons.category),
  ];

  int? selectedId;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then(
      (p) => p.setString('last_step', 'category'),
    );
  }

  void handleOthersAI(String userText) {
    String lower = userText.toLowerCase();
    String suggestion = 'Kirana';
    if (lower.contains('car')) {
      suggestion = 'Car Showroom';
    }
    if (lower.contains('bike')) {
      suggestion = 'Bike Showroom';
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('AI Suggestion'),
        content: Text('Did you mean: $suggestion?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                selectedId = categories
                    .firstWhere((c) => c.name == suggestion)
                    .id;
              });
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  void showOthersInput() {
    TextEditingController ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('What do you sell?'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Ex: I sell car parts',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              handleOthersAI(ctrl.text);
            },
            child: const Text('Suggest'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TASK 1 - Select Category'),
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.9,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                var cat = categories[index];
                bool isSelected = selectedId == cat.id;
                return GestureDetector(
                  onTap: () {
                    if (cat.name == 'Others') {
                      showOthersInput();
                    } else {
                      setState(() {
                        selectedId = cat.id;
                      });
                    }
                  },
                  child: Card(
                    color: isSelected
                        ? const Color(0xFFDCFCE7)
                        : Colors.white,
                    elevation: isSelected ? 4 : 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cat.icon,
                          size: 32,
                          color: isSelected
                              ? const Color(0xFF16A34A)
                              : Colors.black54,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: selectedId == null
                    ? null
                    : () async {
                        final String catName = categories
                            .firstWhere((c) => c.id == selectedId)
                            .name;
                        final prefs =
                            await SharedPreferences.getInstance();
                        await prefs.setString('shop_category', catName);
                        await prefs.setString(
                            'last_step', 'shop_identity');
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ShopIdentityScreen(
                              selectedCategory: catName,
                            ),
                          ),
                        );
                      },
                child: const Text('NEXT -> TASK 2'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}