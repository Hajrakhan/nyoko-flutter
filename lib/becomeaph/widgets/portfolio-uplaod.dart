import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_element.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';
import 'package:photo_view/photo_view.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PortfolioUpload {
  view(context, Function onPressed, bool isWeb) {
    BecomePhotographerController controller = Get.find();
    int imagesLimit = 30;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment:
              isWeb ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            ReusedWidgets.headingWidget('Upload your Portfolio '),
            const SizedBox(height: 10),
            Center(
              child: Text(
                  'Upload up to 30 of your best images that will be shown in your portfolio.',
                  textAlign: isWeb ? TextAlign.center : TextAlign.center,
                  style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
            ),
            const SizedBox(
              height: 20,
            ),

            Obx(
              () => controller
                          .profileController.portfolioController.error.value !=
                      ""
                  ? InfoWidget(
                      content: controller
                          .profileController.portfolioController.error.value,
                      type: controller.profileController.portfolioController
                                  .isError.value ==
                              true
                          ? AppString.error
                          : AppString.success,
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  controller.profileController.portfolioController.portfolio
                          .isEmpty
                      ? TextButton(
                          onPressed: () async {
                            controller.profileController.portfolioController
                                .error.value = "";
                            controller.profileController.portfolioController
                                .isError.value = false;

                            controller.profileController.portfolioController
                                .uploadPortfolio(context);
                          },
                          child: portfolioButton1())
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.profileController
                                  .portfolioController.portfolio.length +
                              1,
                          padding: const EdgeInsets.only(top: 10),
                          gridDelegate: //auto increase the main axis count
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 300,
                            childAspectRatio: 1 / 1,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                          ),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              //if the porttfolio is more then 10 do not show the add button
                              if (controller.profileController
                                      .portfolioController.portfolio.length >=
                                  imagesLimit) {
                                return Container(
                                  height: 200,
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
                                    controller
                                        .profileController.portfolioController
                                        .uploadPortfolio(
                                      context,
                                    );
                                    controller.profileController
                                        .portfolioController.error.value = "";
                                  },
                                  child: potfolioButton2());
                            }
                            return GestureDetector(
                              onTap: () {
                                showImages(
                                  context,
                                  index,
                                );
                              },
                              child: PortfolioElement(
                                url: controller
                                    .profileController
                                    .portfolioController
                                    .portfolio[index - 1]
                                    .file,
                                thumbnail: controller
                                        .profileController
                                        .portfolioController
                                        .portfolio[index - 1]
                                        .thumbnail ??
                                    '',
                                id: controller.profileController
                                    .portfolioController.portfolio[index - 1].id
                                    .toString(),
                              ),
                            );
                          },
                        ),
                  const SizedBox(
                    height: 20,
                  ),
                  buttonCustom(
                      context: context,
                      title: 'Submit',
                      onPressed: () => onPressed()),
                ],
              ),
            ),

            // }),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

showImages(context, currentIndex) {
  PageController pageController = PageController(initialPage: currentIndex!);
  final yourScrollController = ScrollController();
  PortfolioController portfolioController = Get.find();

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
                                      itemCount: portfolioController
                                          .portfolio.value.length,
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
                                                      .portfolio
                                                      .value[currentIndex]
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
                                          portfolioController
                                                  .portfolio.value.length -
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
