import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class LocalImageStorage {
  static Future<String> saveImage(String imagePath, String fileName) async {
    try {
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${directory.path}/images');

      // Create images directory if it doesn't exist
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      // Read and compress the image
      final originalFile = File(imagePath);
      final imageBytes = await originalFile.readAsBytes();

      // Compress image to reduce storage space
      final image = img.decodeImage(imageBytes);
      if (image == null) throw Exception('Failed to decode image');

      // Resize if too large (max 1024px width)
      final resized = image.width > 1024
          ? img.copyResize(image, width: 1024)
          : image;

      // Compress as JPEG with 85% quality
      final compressedBytes = img.encodeJpg(resized, quality: 85);

      // Save to local storage
      final localPath = '${imagesDir.path}/$fileName';
      final localFile = File(localPath);
      await localFile.writeAsBytes(compressedBytes);

      return localPath;
    } catch (e) {
      throw Exception('Failed to save image locally: $e');
    }
  }

  static Future<List<String>> getAllImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${directory.path}/images');

      if (!await imagesDir.exists()) return [];

      final files = await imagesDir.list().toList();
      return files
          .where((file) => file is File)
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<String> getImageUrl(String localPath) async {
    // For local storage, we just return the file path
    // The UI will load it using File(path)
    return localPath;
  }
}
