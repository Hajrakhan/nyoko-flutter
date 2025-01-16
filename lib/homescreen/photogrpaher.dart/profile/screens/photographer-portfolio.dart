import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PhotographerPortfolioMobile extends StatelessWidget {
  PhotographerPortfolioMobile({super.key, required this.images});
  List<PortfolioImage> images;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.yellow,
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: MasonryGridView.builder(
            gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Number of columns
            ),
            itemCount: images.length,
            mainAxisSpacing: 10, // Vertical spacing
            crossAxisSpacing: 10, // Horizontal spacing
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => PhotographerPortfolioImageView(
                            currentIndex: index,
                            images: images,
                          )));
                },
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  child: Image.network(
                    images[index].file!,
                    fit: BoxFit.contain, // Maintain original dimensions
                  ),
                ),
              );
            },
          ),
        ));
  }
}

class PhotographerPortfolioImageView extends StatelessWidget {
  PhotographerPortfolioImageView(
      {super.key, this.currentIndex, required this.images});
  PageController pageController = PageController();
  List<PortfolioImage> images;

  int? currentIndex;
  @override
  Widget build(BuildContext context) {
    PageController pageController = PageController(initialPage: currentIndex!);

    print("currentIndex is $currentIndex");
    return Scaffold(
      appBar: AppBar(),
      body: Container(
        color: Colors.black.withOpacity(0.8),
        padding: const EdgeInsets.only(bottom: 60, top: 40),
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.7,
              child: PageView.builder(
                controller: pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  print('index is $index');
                  currentIndex = index;
                },
                itemBuilder: (context, index) {
                  return PhotoView(
                    imageProvider:
                        CachedNetworkImageProvider(images[index].file!),
                    minScale: PhotoViewComputedScale.contained * 0.9,
                    maxScale: PhotoViewComputedScale.covered * 2,
                    enableRotation: true,
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.only(
                top: 10,
              ),
              child: SmoothPageIndicator(
                  controller: pageController,
                  count: images.length,
                  axisDirection: Axis.horizontal,
                  effect: const ScrollingDotsEffect(
                    activeDotColor: ColorConsts.kHeadingsAndLogosColor,
                    activeStrokeWidth: 2.6,
                    activeDotScale: 1.3,
                    maxVisibleDots: 5,
                    radius: 8,
                    spacing: 3,
                    dotHeight: 8,
                    dotWidth: 8,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
