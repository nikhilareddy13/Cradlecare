import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ImgBBStorage {
  // Get free API key from https://api.imgbb.com/
  static const String apiKey = '72ac6c52c2c2c60fa2321a23655a3a35';

  static Future<String> uploadImage(String imagePath, String fileName) async {
    try {
      final url = Uri.parse('https://api.imgbb.com/1/upload');

      // Read image file and convert to base64
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final response = await http.post(
        url,
        body: {'key': apiKey, 'image': base64Image, 'name': fileName},
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success']) {
          return jsonResponse['data']['url'];
        } else {
          throw Exception('Upload failed: ${jsonResponse['error']['message']}');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('ImgBB upload error: $e');
    }
  }

  static Future<bool> deleteImage(String imageUrl) async {
    // ImgBB doesn't support deletion via API for free accounts
    // Images will remain but won't be referenced in your app
    return true;
  }
}
