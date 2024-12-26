import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_element.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';
import 'package:photo_view/photo_view.dart';

class PotfolioWidget extends StatelessWidget {
  PotfolioWidget({super.key, this.isWeb});
  int? currentIndex = 0;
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
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: portfolioController.portfolio.length + 1,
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
                if (portfolioController.portfolio.length >= 30) {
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
                      portfolioController.uploadPortfolio(
                        context,
                      );
                    },
                    child: potfolioButton2());
              }
              return GestureDetector(
                onTap: () {
                  currentIndex = index - 1;
                  showPortfolioImage(context);
                },
                child: PortfolioElement(
                  url: portfolioController.portfolio[index - 1].file,
                  thumbnail:
                      portfolioController.portfolio[index - 1].thumbnail ?? '',
                  id: portfolioController.portfolio[index - 1].id.toString(),
                ),
              );
            },
          ),
          AlignmentConstants().bottomPaddingConst(context)
        ],
      ),
    ));
  }

  showPortfolioImage(context) {
    PageController pageController = PageController(initialPage: currentIndex!);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    color: Colors.black.withOpacity(0.8),
                    padding: const EdgeInsets.only(
                        bottom: 60,
                        top: 40), // Adjust for preview at the bottom
                    child: PageView.builder(
                      controller: pageController,
                      itemCount: portfolioController.portfolio.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return PhotoView(
                          imageProvider: CachedNetworkImageProvider(
                              portfolioController
                                  .portfolio[currentIndex!].file),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.1,
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: ClipOval(
                            child: Icon(Icons.close,
                                color: ColorConsts.kHeadingsAndLogosColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0, // Adjust this for preview height
                    left: 10,
                    right: 10,
                    child: SizedBox(
                      height: 70,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: portfolioController.portfolio.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                            child: Container(
                              width: 70,
                              margin: const EdgeInsets.only(right: 5),
                              height: 70,
                              decoration: BoxDecoration(
                                border: currentIndex == index
                                    ? Border.all(
                                        color: ColorConsts.kBodyTextColor,
                                        width: 1,
                                      )
                                    : null,
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                child: CachedNetworkImage(
                                  imageUrl:
                                      portfolioController.portfolio[index].file,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
