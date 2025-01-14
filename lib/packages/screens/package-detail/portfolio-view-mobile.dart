import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PackagePortfolioMobile extends StatelessWidget {
  PackagePortfolioMobile({
    super.key,
  });
  PackagesController packagesController = Get.find();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: MasonryGridView.builder(
            gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Number of columns
            ),
            itemCount: packagesController
                .selectedPackage.value.bookingItem!.portfolioImages!.length,
            mainAxisSpacing: 10, // Vertical spacing
            crossAxisSpacing: 10, // Horizontal spacing
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => PackagePortfolioImageView(
                            currentIndex: index,
                          )));
                },
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                  child: Image.network(
                    packagesController.selectedPackage.value.bookingItem!
                        .portfolioImages![index].file,
                    fit: BoxFit.contain, // Maintain original dimensions
                  ),
                ),
              );
            },
          ),
        ));
  }
}

class PackagePortfolioImageView extends StatelessWidget {
  PackagePortfolioImageView({super.key, this.currentIndex});
  PageController pageController = PageController();

  int? currentIndex;
  @override
  Widget build(BuildContext context) {
    PageController pageController = PageController(initialPage: currentIndex!);

    print("currentIndex is $currentIndex");
    PackagesController packagesController = Get.find();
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
                itemCount: packagesController
                    .selectedPackage.value.bookingItem!.portfolioImages!.length,
                onPageChanged: (index) {
                  print('index is $index');
                  currentIndex = index;
                },
                itemBuilder: (context, index) {
                  return PhotoView(
                    imageProvider: CachedNetworkImageProvider(packagesController
                        .selectedPackage
                        .value
                        .bookingItem!
                        .portfolioImages![index]
                        .file),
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
                  count: packagesController.getAllImages().length,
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
