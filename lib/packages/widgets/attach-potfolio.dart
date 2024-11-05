import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/widgets/packages-photo-element.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';

attachPortfolio(
  context,
  bool isWeb,
) {
  PortfolioController portfolioController = Get.find();
  PackagesController packagesController = Get.find();
  packagesController.localportfolioIds.value =
      List.from(packagesController.portfolioIds);
  final yourScrollController = ScrollController();

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor:
            isWeb ? ColorConsts.popupColor : ColorConsts.kBackgroundColor,
        insetPadding: const EdgeInsets.only(bottom: 15, left: 10, right: 10),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Obx(() => Container(
                width: isWeb
                    ? MediaQuery.of(context).size.width * 0.3
                    : double.infinity,
                height: MediaQuery.of(context).size.height * 0.85,
                margin: EdgeInsets.symmetric(
                    horizontal: isWeb ? 10 : 10, vertical: isWeb ? 20 : 0),
                child: RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    controller: yourScrollController,
                    child: SingleChildScrollView(
                      child: Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: isWeb ? 20 : 10,
                        ),
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: isWeb ? 100 : 120),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GridView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    itemCount: packagesController
                                        .imagesFromGallery.length,
                                    padding: const EdgeInsets.only(top: 10),
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 170,
                                      childAspectRatio: 1 / 0.8,
                                      crossAxisSpacing: 20,
                                      mainAxisSpacing: 20,
                                    ),
                                    itemBuilder: (context, index) {
                                      return PackagesPortfolioElement(
                                        index: index,
                                        url: packagesController
                                            .imagesFromGallery[index].file,
                                        uploadFromGallery: true,
                                        thumbnail: '',
                                        id: packagesController
                                            .imagesFromGallery[index].id,
                                      );
                                    },
                                  ),
                                  SizedBox(
                                    height: packagesController
                                            .imagesFromGallery.isEmpty
                                        ? 0
                                        : 20,
                                  ),
                                  Text(
                                    "Portfolio Images",
                                    style: AppStyles.bodySemiBold(),
                                  ),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    itemCount:
                                        portfolioController.portfolio.length,
                                    padding: const EdgeInsets.only(top: 10),
                                    gridDelegate: //auto increase the main axis count
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 170,
                                      childAspectRatio: 1 / 0.8,
                                      crossAxisSpacing: 20,
                                      mainAxisSpacing: 20,
                                    ),
                                    itemBuilder: (context, index) {
                                      return PackagesPortfolioElement(
                                        index: index,
                                        url: portfolioController
                                            .portfolio[index].file,
                                        uploadFromGallery: false,
                                        thumbnail: portfolioController
                                                .portfolio[index].thumbnail ??
                                            '',
                                        id: portfolioController
                                            .portfolio[index].id,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                                top: isWeb ? 45 : 75,
                                child: InkWell(
                                  onTap: () {
                                    packagesController
                                        .attachImagesFromGallery(context);
                                  },
                                  child: Container(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20),
                                    width: isWeb
                                        ? MediaQuery.of(context).size.width *
                                            0.3
                                        : MediaQuery.of(context).size.width *
                                            0.9,
                                    height: 50,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kCardsColor,
                                      borderRadius: BorderRadius.circular(
                                          AlignmentConstants.borderRadius),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(left: 20),
                                          child: Text(
                                            "Upload From Gallery",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                            padding: EdgeInsets.only(right: 20),
                                            child: Icon(
                                              Icons.open_in_new,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                            ))
                                      ],
                                    ),
                                  ),
                                )),
                            Positioned(
                                top: 0,
                                left: 5,
                                right: 5,
                                child: SizedBox(
                                  width: MediaQuery.of(context).size.width,
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                            onTap: () {
                                              packagesController
                                                  .localportfolioIds
                                                  .clear();
                                              print(packagesController
                                                  .portfolioIds);

                                              Navigator.of(context).pop();
                                            },
                                            child: Text(
                                              "Cancel",
                                              style: AppStyles.body(
                                                  color: ColorConsts
                                                      .kCancelButtonColor),
                                            )),
                                        const Text("Select Images",
                                            style: TextStyle(
                                              fontFamily: kFontFamily,
                                              fontSize: 15,
                                              letterSpacing: -0.7,
                                              color: ColorConsts.kBodyTextColor,
                                              fontWeight: FontWeight.w700,
                                            )),
                                        InkWell(
                                          onTap: () {
                                            packagesController
                                                    .portfolioIds.value =
                                                List.from(packagesController
                                                    .localportfolioIds.value);

                                            print(packagesController
                                                .portfolioIds);
                                            // for (var element
                                            //     in portfolioController
                                            //         .portfolio) {
                                            //   if (element.isSelected == true &&
                                            //       packagesController
                                            //               .portfolioIds.length <
                                            //           20) {
                                            //     packagesController.portfolioIds
                                            //         .add(element.id);
                                            //   }
                                            // }

                                            // for (var element in packagesController
                                            //     .imagesFromGallery) {
                                            //   if (packagesController
                                            //           .portfolioIds.length <
                                            //       20) {
                                            //     packagesController.portfolioIds
                                            //         .add(element.id);
                                            //   }
                                            // }
                                            Navigator.of(context).pop();
                                          },
                                          child: Text("Attach",
                                              style: AppStyles.body(
                                                color: ColorConsts
                                                    .kAcceptButtonColor,
                                              )),
                                        ),
                                      ]),
                                )),
                          ],
                        ),
                      ),
                    ),
                  ),
                )));
          },
        ),
      );
    },
  );
}
