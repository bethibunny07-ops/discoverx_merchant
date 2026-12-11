
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/ai_product_data.dart';

class CloudflareAIService {
  static const String _workerUrl =
      'https://discoverx-merchant-ai.bethibunny07.workers.dev';

  Future<AIProductData> analyzeProductImage(
    File imageFile,
  ) async {
    try {
      // 1. Read the selected image.
      final imageBytes = await imageFile.readAsBytes();

      if (imageBytes.isEmpty) {
        throw Exception('The selected image is empty.');
      }

      // 2. Convert the image to Base64.
      final imageBase64 = base64Encode(imageBytes);

      // 3. Detect the image type.
      final mimeType = _getMimeType(imageFile.path);

      // 4. Send the image to Cloudflare.
      final response = await http
          .post(
            Uri.parse(_workerUrl),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'imageBase64': imageBase64,
              'mimeType': mimeType,
            }),
          )
          .timeout(const Duration(seconds: 90));

      // 5. Read the response.
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response from Cloudflare.');
      }

      if (response.statusCode != 200) {
        final message = decoded['details']?['error']?['message'] ??
            decoded['error'] ??
            'Request failed with status ${response.statusCode}.';

        throw Exception(message.toString());
      }

      // 6. Convert the JSON into your existing product model.
      return AIProductData.fromJson(decoded);
    } on SocketException {
      throw Exception(
        'No internet connection. Please try again.',
      );
    } on HttpException {
      throw Exception(
        'Could not connect to the AI service.',
      );
    } on FormatException {
      throw Exception(
        'The AI service returned an invalid response.',
      );
    } on IOException {
      throw Exception(
        'Could not read the selected image.',
      );
    } on http.ClientException {
      throw Exception(
        'Network request failed. Please try again.',
      );
    }
  }

  String _getMimeType(String path) {
    final extension = path.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';

      case 'png':
        return 'image/png';

      case 'webp':
        return 'image/webp';

      default:
        throw Exception(
          'Unsupported image format. Use JPG, PNG, or WebP.',
        );
    }
  }
}
