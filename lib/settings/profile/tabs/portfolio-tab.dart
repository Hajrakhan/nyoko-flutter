import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PotfolioWidget extends StatelessWidget {
  PotfolioWidget({super.key, this.isWeb});
  bool? isWeb;
  PortfolioController portfolioController = Get.find();

  @override
  Widget build(BuildContext context) {
    portfolioController.error.value = "";
    portfolioController.isError.value = false;
    return SingleChildScrollView(
        child: Obx(
      () => Column(
        children: [
          const SizedBox(
            height: 10,
          ),
          portfolioController.error.value != ""
              ? Container(
                  width: !isWeb!
                      ? MediaQuery.of(context).size.width * 0.8
                      : MediaQuery.of(context).size.width * 0.3,
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InfoWidget(
                    content: portfolioController.error.value,
                    type: portfolioController.isError.value == true
                        ? AppString.error
                        : AppString.success,
                  ),
                )
              : const SizedBox.shrink(),
          MasonryGridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWeb! ? 3 : 2, // Number of columns
            ),
            itemCount: portfolioController.portfolio.length + 1,
            mainAxisSpacing: 10, // Vertical spacing
            crossAxisSpacing: 10, // Horizontal spacing
            itemBuilder: (context, index) {
              if (index == 0) {
                if (portfolioController.portfolio.length >= 30) {
                  return Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: ColorConsts.kCardsColor,
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      //dash border
                      border: Border.all(
                          color: ColorConsts.kCardsColor,
                          width: 2,
                          style: BorderStyle.solid),
                    ),
                    child: const Center(
                      child: Text(
                        'You can upload only 30 photos on your portfolio.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ColorConsts.kBodyTextColor,
                          fontSize: 12,
                          fontFamily: kFontFamily,
                        ),
                      ),
                    ),
                  );
                }
                return GestureDetector(
                    onTap: () async {
                      portfolioController.uploadPortfolio(
                        context,
                      );
                    },
                    child: potfolioButton2());
              }
              return ImageView(isWeb: isWeb!, index: index);
            },
          ),
          AlignmentConstants().bottomPaddingConst(context)
        ],
      ),
    ));
  }
}

class ImageView extends StatefulWidget {
  ImageView({super.key, required this.isWeb, required this.index});
  bool isWeb;
  int index;
  @override
  State<ImageView> createState() => _ImageViewState();
}

class _ImageViewState extends State<ImageView> {
  PortfolioController portfolioController = Get.find();
  bool isSelected = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        setState(() {
          isSelected = !isSelected;
        });
      },
      onTap: () {
        if (widget.isWeb) {
          showImages(context, widget.index);
        } else {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => PortfolioImageView(
                    currentIndex: widget.index - 1,
                  )));
        }
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            child: Image.network(
              portfolioController.portfolio[widget.index - 1].file,
              fit: BoxFit.contain,
            ),
          ),
          if (isSelected == true)
            Positioned(
                top: 10,
                right: 10,
                child: Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(66, 255, 255, 255),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.white,
                    onPressed: () => {
                      // setState(() {
                      //   is_loading = true;
                      // }),
                      portfolioController
                          .deletePortfolio(
                              portfolioController
                                  .portfolio[widget.index - 1].id!,
                              context)
                          .then((value) => {
                                setState(() {
                                  //   is_loading = false;
                                  //   is_selected = false;
                                }),
                              })
                    },
                  ),
                )),
        ],
      ),
    );
  }
}

showImages(context, currentIndex) {
  PageController pageController = PageController(initialPage: currentIndex!);
  PortfolioController portfolioController = Get.find();
  final yourScrollController = ScrollController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CustomDialog(
          color: ColorConsts.kBackgroundColor,
          width: MediaQuery.of(context).size.width * 0.9,
          showCrossButton: true,
          widget: StatefulBuilder(builder: (context, setState) {
            return Padding(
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
                            child: Container(
                              height: MediaQuery.of(context).size.height * 0.9,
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
                                      itemCount:
                                          portfolioController.portfolio.length,
                                      onPageChanged: (index) {
                                        setState(() {
                                          currentIndex = index;
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        return PhotoView(
                                          imageProvider:
                                              CachedNetworkImageProvider(
                                                  portfolioController
                                                      .portfolio[currentIndex]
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
                                        color: portfolioController
                                                        .portfolio.length -
                                                    1 ==
                                                currentIndex
                                            ? ColorConsts.kBodyTextColor
                                            : Colors.white),
                                    onPressed: () {
                                      if (currentIndex <
                                          portfolioController.portfolio.length -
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
                            )))));
          }));
    },
  );
}

class PortfolioImageView extends StatelessWidget {
  PortfolioImageView({super.key, this.currentIndex});
  PageController pageController = PageController();

  int? currentIndex;
  @override
  Widget build(BuildContext context) {
    PageController pageController = PageController(initialPage: currentIndex!);

    PortfolioController portfolioController = Get.find();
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
                itemCount: portfolioController.portfolio.length,
                onPageChanged: (index) {
                  currentIndex = index;
                },
                itemBuilder: (context, index) {
                  return PhotoView(
                    imageProvider: CachedNetworkImageProvider(
                        portfolioController.portfolio![index].file),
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
                  count: portfolioController.portfolio.length,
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
