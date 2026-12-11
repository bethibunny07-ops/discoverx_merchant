import 'dart:io';

class OwnerMatchingService {
  static Future<bool> checkOwnerMatch(File ownerPhoto) async {
    await Future.delayed(const Duration(seconds: 2));
    
    // false = Go to Task 7 (New Shop)
    // true = Go to Task 6 (Collector Data Found)
    // Change this to true to test Task 6
    bool mockHasCollectorData = false;
    
    return mockHasCollectorData;
  }
}