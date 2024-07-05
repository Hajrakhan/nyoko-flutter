import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:io';

class ViewPictureScreen extends StatefulWidget {
  final String url;
  final bool? fromFile;
  const ViewPictureScreen({super.key, required this.url, this.fromFile});

  @override
  State<ViewPictureScreen> createState() => _ViewPictureScreenState();
}

class _ViewPictureScreenState extends State<ViewPictureScreen> {
  @override
  Widget build(BuildContext context) {
    String filename = widget.url.split('/').last;
    if (filename.contains('?')) {
      filename = filename.split('?').first;
    }
    String fileType = filename.split('.').last;
    //remove ?raw=1 from the end of filetypes if they exist
    if (fileType.contains('?')) {
      fileType = fileType.split('?').first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(filename),
      ),
      body: Center(
        child: widget.fromFile == true
            ? PhotoView(
                imageProvider: FileImage(File(widget.url)),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
                enableRotation: true,
              )
            : PhotoView(
                imageProvider: CachedNetworkImageProvider(widget.url),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
                enableRotation: true,
              ),
      ),
    );
  }
}
