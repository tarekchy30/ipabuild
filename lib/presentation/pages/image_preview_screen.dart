import 'package:flutter/material.dart';
import 'dart:io';

import 'package:path/path.dart';

class ImagePreviewScreen extends StatelessWidget {
  final String filePath;
  final String fileName;

  const ImagePreviewScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    print('=== IMAGE PREVIEW OPENED ===');
    print('Preview file path: $filePath');
    
    return Scaffold(
      appBar: AppBar(
        title: Text(fileName),
        backgroundColor: Colors.blue,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Image Preview',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _buildImagePreview(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    try {
      File file = File(filePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            print('Image error: $error');
            return _buildErrorWidget('Image load error: $error');
          },
        );
      } else {
        return _buildErrorWidget('File does not exist');
      }
    } catch (e) {
      print('Image preview exception: $e');
      return _buildErrorWidget('Exception: $e');
    }
  }

  Widget _buildErrorWidget(String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error, color: Colors.red, size: 64),
        SizedBox(height: 16),
        Text(
          'Cannot load image',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        SizedBox(height: 8),
        Text(
          message,
          style: TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => Navigator.pop(context as BuildContext),
          child: Text('Go Back'),
        ),
      ],
    );
  }
}