import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/widgets/show-images.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/not-used-screen/becomeaph/become-photo-controller.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/screens/settings/profile/widgets/portfolio_element.dart';
import 'package:nyoko/screens/settings/profile/widgets/portfolio_upload_btton.dart';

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
                                if (!isWeb) {
                                  Navigator.of(context).push(MaterialPageRoute(
                                      builder: (context) =>
                                          PhotographerPortfolioMobile(
                                            images: controller
                                                .profileController
                                                .portfolioController
                                                .portfolio
                                                .value,
                                          )));
                                } else {
                                  showImages(
                                      context,
                                      index - 1,
                                      controller.profileController
                                          .portfolioController.portfolio);
                                }
                              },
                              child: PortfolioElement(
                                url: controller
                                    .profileController
                                    .portfolioController
                                    .portfolio[index - 1]
                                    .file!,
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
