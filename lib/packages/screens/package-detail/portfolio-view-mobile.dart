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
        height: MediaQuery.of(context).size.height * 0.7,
        width: MediaQuery.of(context).size.width * 0.9,
        color: Colors.black.withOpacity(0.8),
        padding: const EdgeInsets.only(bottom: 60, top: 40),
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
    );
  }
}

showImages(context, currentIndex) {
  PageController pageController = PageController(initialPage: currentIndex!);
  PackagesController packagesController = Get.find();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CustomDialog(
          color: ColorConsts.kBackgroundColor,
          width: MediaQuery.of(context).size.width * 0.9,
          showCrossButton: true,
          widget: StatefulBuilder(builder: (context, setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              width: MediaQuery.of(context).size.width * 0.9,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    width: MediaQuery.of(context).size.width * 0.9,
                    color: Colors.black.withOpacity(0.8),
                    padding: const EdgeInsets.only(
                        bottom: 60,
                        top: 40), // Adjust for preview at the bottom
                    child: PageView.builder(
                      controller: pageController,
                      itemCount: packagesController.selectedPackage.value
                          .bookingItem!.portfolioImages!.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return PhotoView(
                          imageProvider: CachedNetworkImageProvider(
                              packagesController
                                  .selectedPackage
                                  .value
                                  .bookingItem!
                                  .portfolioImages![currentIndex]
                                  .file),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }));
    },
  );
}
