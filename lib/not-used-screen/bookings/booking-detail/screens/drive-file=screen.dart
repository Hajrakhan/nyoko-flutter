import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:shimmer/shimmer.dart';

class DriveFilesScreen extends StatelessWidget {
  final List<dynamic> driveFiles;

  const DriveFilesScreen({super.key, required this.driveFiles});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text("Photos",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            )),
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
            return InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => PhotographerPortfolioImageView(
                            currentIndex: index,
                            images: driveFiles
                                .map((e) =>
                                    PortfolioImage(file: e["thumbnailLink"]))
                                .toList(),
                          )));
                },
                child: CachedNetworkImage(
                  imageUrl: file["thumbnailLink"],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.black,
                    highlightColor: Colors.grey,
                    child: Container(
                      height: 200,
                      width: 200,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image,
                        size: 40, color: Colors.grey),
                  ),
                ));
          },
        ),
      ),
    );
  }
}
