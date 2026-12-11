import 'dart:convert';
import 'package:http/http.dart' as http;

class AddressAIService {
  static Future<Map<String, String>> getAIAddress(double lat, double lng) async {
    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');

      final response = await http.get(url, headers: {
        'User-Agent': 'discoverx_merchant_app/1.0',
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data['address'] ?? {};
        
        String full = data['display_name'] ?? 'Address not found';

        return {
          'fullAddress': full,
          'area': address['suburb'] ?? address['neighbourhood'] ?? '',
          'city': address['city'] ?? address['town'] ?? address['village'] ?? '',
          'state': address['state'] ?? '',
          'pincode': address['postcode'] ?? '',
        };
      } else {
        throw Exception('Failed to load address');
      }
    } catch (e) {
      // Fallback
      return {
        'fullAddress': 'Lat: $lat, Lng: $lng',
        'area': '',
        'city': '',
        'state': '',
        'pincode': '',
      };
    }
  }
}