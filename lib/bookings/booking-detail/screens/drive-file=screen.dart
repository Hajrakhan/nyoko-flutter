import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class DriveFilesScreen extends StatelessWidget {
  final List<dynamic> driveFiles;

  const DriveFilesScreen({super.key, required this.driveFiles});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Drive Files"),
        backgroundColor: ColorConsts.kBackgroundColor,
      ),
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: MasonryGridView.builder(
          gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: driveFiles.length,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          itemBuilder: (context, index) {
            final file = driveFiles[index];
            return CachedNetworkImage(
              imageUrl: file["thumbnailLink"],
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image,
                    size: 40, color: Colors.grey),
              ),
            );
          },
        ),
      ),
    );
  }
}
