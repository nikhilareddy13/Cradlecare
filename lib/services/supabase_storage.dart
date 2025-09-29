import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SupabaseStorage {
  // Get these from your Supabase project settings
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseKey = 'YOUR_SUPABASE_ANON_KEY';
  static const String bucketName = 'medical-records';

  static Future<String> uploadImage(String imagePath, String fileName) async {
    try {
      final file = File(imagePath);
      final fileBytes = await file.readAsBytes();

      final url = Uri.parse(
        '$supabaseUrl/storage/v1/object/$bucketName/$fileName',
      );

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $supabaseKey',
          'Content-Type': 'image/jpeg',
        },
        body: fileBytes,
      );

      if (response.statusCode == 200) {
        // Return public URL
        return '$supabaseUrl/storage/v1/object/public/$bucketName/$fileName';
      } else {
        throw Exception('Upload failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Supabase upload error: $e');
    }
  }

  static Future<bool> deleteImage(String fileName) async {
    try {
      final url = Uri.parse(
        '$supabaseUrl/storage/v1/object/$bucketName/$fileName',
      );

      final response = await http.delete(
        url,
        headers: {'Authorization': 'Bearer $supabaseKey'},
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
