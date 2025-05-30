import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/custom-dialogue.dart';
import 'package:nyoko/models/portfolio-images.dart';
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
          widget: StatefulBuilder(builder: (context, setState) {
            return Container(
              padding: EdgeInsets.only(bottom: 20),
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
                  Expanded(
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
          }));
    },
  );
}
