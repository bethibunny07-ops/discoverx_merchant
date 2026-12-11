import 'package:flutter/material.dart';
import 'category_select_screen.dart';

class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.storefront, size: 80, color: Color(0xFF16A34A)),
              const SizedBox(height: 20),
              const Text('Welcome to DiscoverX', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Discover Local Stores', style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  icon: const Icon(Icons.store),
                  label: const Text('I am a Shop Owner', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CategorySelectScreen(isMerchant: true)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), side: const BorderSide(color: Color(0xFF16A34A), width: 1.5)),
                  icon: const Icon(Icons.explore_rounded, color: Color(0xFF15803D)),
                  label: const Text('I am an Explorer', style: TextStyle(color: Color(0xFF111827), fontSize: 16)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CategorySelectScreen(isMerchant: false)),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}