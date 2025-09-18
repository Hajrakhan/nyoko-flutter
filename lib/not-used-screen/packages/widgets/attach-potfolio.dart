import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/screens/notifications/widgets/nothing-found.dart';
import 'package:nyoko/not-used-screen/packages/packages-controller.dart';
import 'package:nyoko/not-used-screen/packages/widgets/packages-photo-element.dart';
import 'package:nyoko/screens/settings/profile/controller/porfolio_controller.dart';

attachPortfolio(
  context,
  bool isWeb,
) {
  PackagesController packagesController = Get.find();
  if (packagesController.portfolioIds.isNotEmpty) {
    packagesController.localportfolioIds.value = [
      ...packagesController.portfolioIds
    ];
  }
  if (packagesController.imagesFromGallery.isNotEmpty) {
    packagesController.localImagesFromGallery.value = [
      ...packagesController.imagesFromGallery
    ];
  }
  final yourScrollController = ScrollController();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
          backgroundColor: ColorConsts.popupColor,
          insetPadding: isWeb ? EdgeInsets.zero : EdgeInsets.only(bottom: 60),
          child: StatefulBuilder(builder: (context, setState) {
            return Obx(() => SizedBox(
                width: isWeb
                    ? MediaQuery.of(context).size.width * 0.45
                    : MediaQuery.of(context).size.width,
                height: isWeb
                    ? MediaQuery.of(context).size.height * 0.9
                    : MediaQuery.of(context).size.height,
                child: isWeb
                    ? RawScrollbar(
                        thumbColor: ColorConsts.kCardsColor,
                        radius: const Radius.circular(20),
                        thumbVisibility: true,
                        controller: yourScrollController,
                        thickness: 10,
                        trackVisibility: true,
                        child: SingleChildScrollView(
                          controller: yourScrollController,
                          child: Padding(
                              padding: EdgeInsets.only(left: 0, right: 0),
                              child: attachPortfolioWidget(context, isWeb)),
                        ))
                    : SingleChildScrollView(
                        child: attachPortfolioWidget(context, isWeb))));
          }));
    },
  ).then((v) {
    if (packagesController.portfolioIds.length < 4) {
      Future.delayed(Duration(seconds: 1)).then((v) => showSnackBar(
          ValidationErrors.portfolioImagesGreaterthan4, false, context));
    }
  });
}

attachPortfolioWidget(context, isWeb) {
  PackagesController packagesController = Get.find();
  PortfolioController portfolioController = Get.find();
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 15,
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                      onTap: () {
                        packagesController.localportfolioIds.clear();
                        packagesController.localImagesFromGallery.clear();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        "Cancel",
                        style: AppStyles.body(
                            color: ColorConsts.kCancelButtonColor),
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
                    onTap: () async {
                      packagesController.portfolioIds.value =
                          List.from(packagesController.localportfolioIds);
                      packagesController.imagesFromGallery.value =
                          List.from(packagesController.localImagesFromGallery);

                      Navigator.of(context).pop();
                    },
                    child: Text("Attach",
                        style: AppStyles.body(
                          color: ColorConsts.kAcceptButtonColor,
                        )),
                  ),
                ])),
        InkWell(
          onTap: () {
            if (packagesController.localportfolioIds.length < 30) {
              packagesController.attachImagesFromGallery(context);
            } else {
              showSnackBar(
                  ValidationErrors.maxPortfolioImagesCheck, false, context);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Upload From Gallery",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ),
                Icon(
                  Icons.open_in_new,
                  color: ColorConsts.kHeadingsAndLogosColor,
                )
              ],
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.vertical,
          physics: ScrollPhysics(),
          itemCount: packagesController.localImagesFromGallery.length,
          padding: const EdgeInsets.only(top: 10),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 170,
            childAspectRatio: 1 / 0.8,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemBuilder: (context, index) {
            return PackagesPortfolioElement(
              index: index,
              url: packagesController.localImagesFromGallery[index].file!,
              uploadFromGallery: true,
              thumbnail: '',
              id: packagesController.localImagesFromGallery[index].id!,
            );
          },
        ),
        SizedBox(
          height: packagesController.localImagesFromGallery.isEmpty ? 0 : 20,
        ),
        Text(
          "Portfolio Images",
          style: AppStyles.bodySemiBold(),
        ),
        portfolioController.portfolio.isEmpty
            ? nothingFound("No Images Attached", true, context)
            : GridView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.vertical,
                physics: ScrollPhysics(),
                itemCount: portfolioController.portfolio.length,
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
                    url: portfolioController.portfolio[index].file!,
                    uploadFromGallery: false,
                    thumbnail:
                        portfolioController.portfolio[index].thumbnail ?? '',
                    id: portfolioController.portfolio[index].id!,
                  );
                },
              ),
      ],
    ),
  );
}
