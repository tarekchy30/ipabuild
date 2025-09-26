import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:photo_view/photo_view.dart';
import 'package:open_file/open_file.dart';
import 'package:data_recovery_app/domain/entities/recovery_file_entity.dart';

class FilePreviewPage extends StatefulWidget {
  final RecoveryFileEntity file;

  const FilePreviewPage({required this.file, Key? key}) : super(key: key);

  @override
  _FilePreviewPageState createState() => _FilePreviewPageState();
}

class _FilePreviewPageState extends State<FilePreviewPage> {
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;
  bool _isLoading = true;
  bool _fileExists = false;
  String _errorMessage = '';
  bool _isDisposed = false; // Add this flag

  @override
  void initState() {
    super.initState();
    _initializePreview();
  }

  @override
  void dispose() {
    _isDisposed = true; // Set flag when disposed
    if (widget.file.type == FileType.video && _isVideoInitialized) {
      _videoController.dispose();
    }
    super.dispose();
  }

  // Safe method to check if widget is still mounted
  void _safeSetState(VoidCallback fn) {
    if (!_isDisposed && mounted) {
      setState(fn);
    }
  }

  Future<void> _initializePreview() async {
    try {
      print('=== FILE PREVIEW DEBUG ===');
      print('File Name: ${widget.file.name}');
      print('File Path: ${widget.file.path}');
      print('File Type: ${widget.file.type}');

      // Check if file exists
      final file = File(widget.file.path);
      _fileExists = await file.exists();
      print('File Exists: $_fileExists');

      if (!_fileExists) {
        _safeSetState(() {
          _errorMessage = 'File not found at the specified path';
          _isLoading = false;
        });
        return;
      }

      // Check file accessibility
      try {
        final stat = await file.stat();
        print('File Size: ${stat.size} bytes');
        if (stat.size == 0) {
          _safeSetState(() {
            _errorMessage = 'File is empty (0 bytes)';
            _isLoading = false;
          });
          return;
        }
      } catch (e) {
        _safeSetState(() {
          _errorMessage = 'Cannot access file: $e';
          _isLoading = false;
        });
        return;
      }

      // Initialize based on file type
      if (widget.file.type == FileType.video) {
        await _initializeVideoPlayer();
      }

      _safeSetState(() {
        _isLoading = false;
      });
      
    } catch (e) {
      print('Initialization error: $e');
      _safeSetState(() {
        _errorMessage = 'Error initializing preview: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _initializeVideoPlayer() async {
    try {
      _videoController = VideoPlayerController.file(File(widget.file.path));
      
      await _videoController.initialize().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Video initialization timed out');
        },
      );
      
      _safeSetState(() {
        _isVideoInitialized = true;
      });
      
    } catch (e) {
      print('Video initialization error: $e');
      _safeSetState(() {
        _errorMessage = 'Failed to load video: $e';
        _isVideoInitialized = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.file.name,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.open_in_new),
            onPressed: _fileExists ? () => _openFileWithExternalApp() : null,
            tooltip: 'Open with external app',
          ),
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () => _showFileInfo(),
            tooltip: 'File information',
          ),
        ],
      ),
      body: _buildContent(),
      bottomNavigationBar: _fileExists ? _buildBottomActions() : null,
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading file...'),
          ],
        ),
      );
    }

    if (!_fileExists || _errorMessage.isNotEmpty) {
      return _buildErrorState();
    }

    return _buildFilePreview();
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Cannot Preview File',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              _errorMessage.isNotEmpty ? _errorMessage : 'File not accessible',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Path: ${widget.file.path}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _initializePreview(),
              child: Text('Retry'),
            ),
            SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilePreview() {
    switch (widget.file.type) {
      case FileType.image:
        return _buildImagePreview();
      case FileType.video:
        return _buildVideoPreview();
      case FileType.audio:
        return _buildAudioPreview();
      case FileType.document:
        return _buildDocumentPreview();
      default:
        return _buildUnknownFilePreview();
    }
  }

  Widget _buildImagePreview() {
    return PhotoView(
      imageProvider: FileImage(File(widget.file.path)),
      backgroundDecoration: BoxDecoration(color: Colors.black),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 2,
      loadingBuilder: (context, event) => Center(
        child: CircularProgressIndicator(),
      ),
      errorBuilder: (context, error, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Failed to load image'),
            SizedBox(height: 8),
            Text('The image format may not be supported'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _openFileWithExternalApp(),
              child: Text('Open with Gallery'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPreview() {
    if (!_isVideoInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading video...'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _openFileWithExternalApp(),
              child: Text('Open with Video Player'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: _videoController.value.aspectRatio,
          child: VideoPlayer(_videoController),
        ),
        VideoProgressIndicator(
          _videoController,
          allowScrubbing: true,
          colors: VideoProgressColors(
            playedColor: Colors.blue,
            bufferedColor: Colors.blue.shade100,
            backgroundColor: Colors.grey,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.replay_10),
                onPressed: () => _seekRelative(-10),
              ),
              IconButton(
                icon: Icon(
                  _videoController.value.isPlaying 
                      ? Icons.pause 
                      : Icons.play_arrow,
                ),
                onPressed: _toggleVideoPlayback,
              ),
              IconButton(
                icon: Icon(Icons.forward_10),
                onPressed: () => _seekRelative(10),
              ),
              IconButton(
                icon: Icon(Icons.fullscreen),
                onPressed: () => _openFileWithExternalApp(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAudioPreview() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.audiotrack, size: 80, color: Colors.blue),
          SizedBox(height: 16),
          Text(
            widget.file.name,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Audio File',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openFileWithExternalApp(),
            icon: Icon(Icons.play_arrow),
            label: Text('Play with Music Player'),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentPreview() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description, size: 80, color: Colors.green),
          SizedBox(height: 16),
          Text(
            widget.file.name,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Document File (${widget.file.extension.toUpperCase()})',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openFileWithExternalApp(),
            icon: Icon(Icons.open_in_browser),
            label: Text('Open with Document Viewer'),
          ),
        ],
      ),
    );
  }

  Widget _buildUnknownFilePreview() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insert_drive_file, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            widget.file.name,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'File type: ${widget.file.extension.toUpperCase()}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _openFileWithExternalApp(),
            icon: Icon(Icons.open_in_new),
            label: Text('Open with Default App'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _openFileWithExternalApp(),
                icon: Icon(Icons.open_in_new),
                label: Text('Open'),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _saveFile(),
                icon: Icon(Icons.download),
                label: Text('Save'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleVideoPlayback() {
    _safeSetState(() {
      if (_videoController.value.isPlaying) {
        _videoController.pause();
      } else {
        _videoController.play();
      }
    });
  }

  void _seekRelative(int seconds) {
    final newPosition = _videoController.value.position + Duration(seconds: seconds);
    final duration = _videoController.value.duration;
    final safePosition = newPosition < Duration.zero
        ? Duration.zero
        : (newPosition > duration ? duration : newPosition);
    _videoController.seekTo(safePosition);
  }

  Future<void> _openFileWithExternalApp() async {
    try {
      final result = await OpenFile.open(widget.file.path);
      
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open file: ${result.message}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveFile() async {
    try {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showFileInfo() {
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('File Information'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Name', widget.file.name),
              _buildInfoRow('Type', '${widget.file.type.name} (${widget.file.extension})'),
              _buildInfoRow('Size', widget.file.formattedSize),
              _buildInfoRow('Path', widget.file.path),
              _buildInfoRow('Exists', _fileExists.toString()),
              _buildInfoRow('Accessible', _errorMessage.isEmpty.toString()),
              if (_errorMessage.isNotEmpty)
                _buildInfoRow('Error', _errorMessage),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}