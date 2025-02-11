import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

class PackagePortfolio extends StatelessWidget {
  PackagePortfolio({
    super.key,
  });
  PackagesController packagesController = Get.find();
  @override
  Widget build(BuildContext context) {
    final yourScrollController = ScrollController();
    return Scaffold(
        appBar: Get.find<AuthController>().isAdmin == true
            ? AdminMyAppBar(
                isWeb: true,
                title: "",
              )
            : MyAppBar() as PreferredSizeWidget,
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: const Radius.circular(20),
            thumbVisibility: true,
            controller: yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 30,
                  bottom: 30,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context)),
              child: MasonryGridView.builder(
                controller: yourScrollController,
                gridDelegate:
                    const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of columns
                ),
                itemCount: packagesController
                    .selectedPackage.value.bookingItem!.portfolioImages!.length,
                mainAxisSpacing: 8, // Vertical spacing
                crossAxisSpacing: 8, // Horizontal spacing
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      showImages(context, index);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        packagesController.selectedPackage.value.bookingItem!
                            .portfolioImages![index].file,
                        fit: BoxFit.contain, // Maintain original dimensions
                      ),
                    ),
                  );
                },
              ),
            )));
  }
}

showImages(context, currentIndex) {
  PageController pageController = PageController(initialPage: currentIndex!);
  PackagesController packagesController = Get.find();
  final yourScrollController = ScrollController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CustomDialog(
          color: ColorConsts.kBackgroundColor,
          width: MediaQuery.of(context).size.width * 0.9,
          showCrossButton: true,
          widget: Padding(
              padding: const EdgeInsets.only(top: 40.0),
              child: RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                      controller: yourScrollController,
                      child: Padding(
                          padding: EdgeInsets.only(left: 15, right: 15),
                          child: StatefulBuilder(builder: (context, setState) {
                            return Container(
                              height: MediaQuery.of(context).size.height * 0.8,
                              width: MediaQuery.of(context).size.width * 0.9,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.arrow_back_ios,
                                        color: currentIndex == 0
                                            ? ColorConsts.kBodyTextColor
                                            : Colors.white),
                                    onPressed: () {
                                      if (currentIndex > 0) {
                                        pageController.previousPage(
                                            duration:
                                                Duration(milliseconds: 300),
                                            curve: Curves.easeIn);
                                      }
                                    },
                                  ),
                                  Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.7,
                                    width:
                                        MediaQuery.of(context).size.width * 0.7,
                                    color: Colors.black.withOpacity(0.8),
                                    padding: const EdgeInsets.only(
                                        bottom: 60,
                                        top:
                                            40), // Adjust for preview at the bottom
                                    child: PageView.builder(
                                      controller: pageController,
                                      itemCount: packagesController
                                          .selectedPackage
                                          .value
                                          .bookingItem!
                                          .portfolioImages!
                                          .length,
                                      onPageChanged: (index) {
                                        setState(() {
                                          currentIndex = index;
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        return PhotoView(
                                          imageProvider:
                                              CachedNetworkImageProvider(
                                                  packagesController
                                                      .selectedPackage
                                                      .value
                                                      .bookingItem!
                                                      .portfolioImages![
                                                          currentIndex]
                                                      .file),
                                          minScale:
                                              PhotoViewComputedScale.contained *
                                                  0.9,
                                          maxScale:
                                              PhotoViewComputedScale.covered *
                                                  2,
                                          enableRotation: true,
                                        );
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.arrow_forward_ios,
                                        color: packagesController
                                                        .selectedPackage
                                                        .value
                                                        .bookingItem!
                                                        .portfolioImages!
                                                        .length -
                                                    1 ==
                                                currentIndex
                                            ? ColorConsts.kBodyTextColor
                                            : Colors.white),
                                    onPressed: () {
                                      if (currentIndex <
                                          packagesController
                                                  .selectedPackage
                                                  .value
                                                  .bookingItem!
                                                  .portfolioImages!
                                                  .length -
                                              1) {
                                        pageController.nextPage(
                                            duration:
                                                Duration(milliseconds: 300),
                                            curve: Curves.easeIn);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          }))))));
    },
  );
}
