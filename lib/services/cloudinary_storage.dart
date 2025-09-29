import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class CloudinaryStorage {
  // Replace these with your Cloudinary credentials (free account)
  static const String cloudName = 'your_cloud_name';
  static const String apiKey = 'your_api_key';
  static const String apiSecret = 'your_api_secret';
  static const String uploadPreset =
      'your_upload_preset'; // Create unsigned preset

  static Future<String> uploadImage(String imagePath, String fileName) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url);

      // Add the image file
      request.files.add(await http.MultipartFile.fromPath('file', imagePath));

      // Add upload parameters
      request.fields['upload_preset'] = uploadPreset;
      request.fields['public_id'] = fileName.split('.').first;
      request.fields['folder'] = 'parenting_app';

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseData);
        return jsonResponse['secure_url'];
      } else {
        throw Exception('Upload failed: $responseData');
      }
    } catch (e) {
      throw Exception('Cloudinary upload error: $e');
    }
  }

  static Future<bool> deleteImage(String publicId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final signature = _generateSignature(publicId, timestamp);

      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/destroy',
      );

      final response = await http.post(
        url,
        body: {
          'public_id': publicId,
          'timestamp': timestamp,
          'api_key': apiKey,
          'signature': signature,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static String _generateSignature(String publicId, String timestamp) {
    final params = 'public_id=$publicId&timestamp=$timestamp$apiSecret';
    final bytes = utf8.encode(params);
    final digest = sha1.convert(bytes);
    return digest.toString();
  }
}
