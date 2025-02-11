import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:photo_view/photo_view.dart';

showImages(context, currentIndex, List<PortfolioImage> images) {
  PageController pageController = PageController(initialPage: currentIndex!);

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CustomDialog(
          color: ColorConsts.kBackgroundColor,
          width: MediaQuery.of(context).size.width * 0.9,
          showCrossButton: true,
          widget: Padding(
              padding: const EdgeInsets.only(top: 40.0),
              child: Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15),
                  child: StatefulBuilder(builder: (context, setState) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.8,
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back_ios,
                                color: currentIndex == 0
                                    ? ColorConsts.kBodyTextColor
                                    : Colors.white),
                            onPressed: () {
                              if (currentIndex > 0) {
                                pageController.previousPage(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeIn);
                              }
                            },
                          ),
                          Container(
                            height: MediaQuery.of(context).size.height * 0.7,
                            width: MediaQuery.of(context).size.width * 0.7,
                            color: Colors.black.withOpacity(0.8),
                            padding: const EdgeInsets.only(
                                bottom: 60,
                                top: 40), // Adjust for preview at the bottom
                            child: PageView.builder(
                              controller: pageController,
                              itemCount: images.length,
                              onPageChanged: (index) {
                                setState(() {
                                  currentIndex = index;
                                });
                              },
                              itemBuilder: (context, index) {
                                return PhotoView(
                                  imageProvider: CachedNetworkImageProvider(
                                      images[currentIndex].file!),
                                  minScale:
                                      PhotoViewComputedScale.contained * 0.9,
                                  maxScale: PhotoViewComputedScale.covered * 2,
                                  enableRotation: true,
                                );
                              },
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.arrow_forward_ios,
                                color: images.length - 1 == currentIndex
                                    ? ColorConsts.kBodyTextColor
                                    : Colors.white),
                            onPressed: () {
                              if (currentIndex < images.length - 1) {
                                pageController.nextPage(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeIn);
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  }))));
    },
  );
}
