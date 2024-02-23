import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:io';

class ViewPictureScreen extends StatefulWidget {
  static const routeName = 'viewPictureScreen';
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
            ? Image.file(
                File(widget.url),
              )
            : CachedNetworkImage(
                imageUrl: widget.url,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey,
                  highlightColor: Colors.white,
                  child: const Icon(Icons.image, size: 100),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
      ),
    );
  }
}
