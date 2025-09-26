import 'dart:io';
import 'package:path/path.dart' as path;

class FileUtils {
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
  }

  static String getFileExtension(String filePath) {
    return path.extension(filePath).toLowerCase();
  }

  static String getFileName(String filePath) {
    return path.basename(filePath);
  }

  static Future<bool> isFileAccessible(String filePath) async {
    try {
      File file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  static Future<DateTime> getFileModifiedDate(String filePath) async {
    try {
      File file = File(filePath);
      var stat = await file.stat();
      return stat.modified;
    } catch (e) {
      return DateTime.now();
    }
  }
}