import 'package:flutter/material.dart';
import 'dart:io';

class VideoPreviewScreen extends StatelessWidget {
  final String filePath;
  final String fileName;

  const VideoPreviewScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    print('=== VIDEO PREVIEW OPENED ===');
    print('Preview file path: $filePath');
    
    return Scaffold(
      appBar: AppBar(
        title: Text(fileName),
        backgroundColor: Colors.red,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Video Preview',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            SizedBox(height: 20),
            Text(
              'Video file: ${File(filePath).existsSync() ? "EXISTS" : "MISSING"}',
              style: TextStyle(color: Colors.white),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}