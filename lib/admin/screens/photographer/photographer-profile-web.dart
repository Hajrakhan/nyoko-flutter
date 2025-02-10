import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/screens/aproval-request/reused-widgets.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'package:nyoko/Utils/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/random.dart' as js;

class PhotographerProfileAdminWeb extends StatelessWidget {
  PhotographerProfileAdminWeb({super.key, required this.id});
  int id;
  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    AdminControlller adminController = Get.find();

    double width1 = MediaQuery.of(context).size.width * 0.38;
    double width2 = MediaQuery.of(context).size.width * 0.38;

    return Scaffold(
      appBar: AdminMyAppBar(
        title: "",
        isWeb: true,
      ),
      body: Obx(() {
        if (adminController.isLoading.value == true) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: shimmerLoading(width1, width2, context),
          );
        } else if (adminController.photographerProfile.value.id == null) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.height * 0.9,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 0,
                  ),
                  Text("User Not Found",
                      style: AppStyles.bodySemiBold(
                        color: ColorConsts.kHeadingsAndLogosColor,
                      )),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                      "This user’s account may have been deleted or disabled. Please contact support for further queries.",
                      textAlign: TextAlign.center,
                      style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
                ],
              ),
            ),
          );
        } else {
          return Stack(children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.9,
              child: RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                    controller: yourScrollController,
                    child: Padding(
                        padding: EdgeInsets.only(
                          top: 30,
                          left: AlignmentConstants.getHorizontalPaddingWeb(
                              context),
                          right: AlignmentConstants.getHorizontalPaddingWeb(
                              context),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: width1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  profileDetailSection(context),
                                  if (adminController.photographerProfile.value
                                              .about !=
                                          null &&
                                      adminController.photographerProfile.value
                                              .about !=
                                          "")
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ProfileHeading.web("About"),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 20,
                                          ),
                                          child: Text(
                                            adminController.photographerProfile
                                                    .value.about ??
                                                "",
                                            style: WebStyles.h7(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (adminController.photographerProfile.value
                                          .userSettings?.portfolioPDF !=
                                      null)
                                    pdfPortfolio(context),
                                  if (adminController.photographerProfile.value
                                      .bookingItems!.isNotEmpty)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ProfileHeading.web("Packages"),
                                        PackagesSliderWeb(
                                          chatId: 0!,
                                          isWeb: true,
                                          width1: width1,
                                          bookingId: 0,
                                          photographerFullProfile:
                                              adminController
                                                  .photographerProfile.value,
                                        ),
                                        if (adminController
                                                .photographerProfile
                                                .value
                                                .userSettings
                                                ?.portfolioPDF !=
                                            null)
                                          idCard(width1),
                                        const SizedBox(
                                          height: 40,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: AlignmentConstants.getHorizontalPaddingWeb(
                                  context),
                            ),
                            SizedBox(
                              width: width2,
                              child: Column(
                                children: [
                                  adminController.photographerProfile.value
                                              .coverPhoto ==
                                          null
                                      ? const SizedBox()
                                      : SizedBox(
                                          width: width2,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.6,
                                          child: ClipRRect(
                                            child: CachedNetworkImage(
                                              imageUrl: adminController
                                                  .photographerProfile
                                                  .value
                                                  .coverPhoto!,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                  const SizedBox(height: 15),
                                  itemGrid(width2),
                                ],
                              ),
                            ),
                          ],
                        )),
                  )),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: Padding(
                  padding: EdgeInsets.only(
                    right: AlignmentConstants.getHorizontalPaddingWeb(context),
                  ),
                  child: getButtons(MediaQuery.of(context).size.width * 0.3)),
            )
          ]);
        }
      }),
    );
  }

  getButtons(width) {
    return Container(
      width: width,
      child: Row(
        children: [
          Expanded(
            child: ApprovalRequestReusedWidget.actionButton(
                isWeb: true,
                title: 'Approve',
                icon: const Icon(Icons.check_circle_outline,
                    color: ColorConsts.kHeadingsAndLogosColor),
                color: ColorConsts.kAcceptButtonColor,
                onPressed: () async {}),
          ),
          const SizedBox(
            width: 10,
          ),
          Expanded(
            child: ApprovalRequestReusedWidget.actionButton(
                isWeb: true,
                title: 'Reject',
                icon: const Icon(Icons.cancel_outlined,
                    color: ColorConsts.kHeadingsAndLogosColor),
                color: ColorConsts.kCancelButtonColor,
                onPressed: () async {}),
          ),
        ],
      ),
    );
  }

  Widget profileDetailSection(context) {
    AdminControlller adminController = Get.find();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 25),
              height: 120,
              width: 120,
              child:
                  adminController.photographerProfile.value.profilePhoto == null
                      ? defaultUserIcon(size: 120, square: true)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                          child: CachedNetworkImage(
                            imageUrl: adminController
                                .photographerProfile.value.profilePhoto!,
                            fit: BoxFit.cover,
                            height: 120,
                            width: 120,
                          ),
                        ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.2,
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                      "${adminController.photographerProfile.value.firstName} ${adminController.photographerProfile.value.lastName}"
                          .capitalize!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WebStyles.h3Bold()),
                ),
                if (adminController.photographerProfile.value.homeLocation !=
                    null)
                  Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    padding: const EdgeInsets.only(
                      top: 10,
                    ),
                    child: Text(
                        adminController.photographerProfile.value.homeLocation!
                                .capitalize ??
                            "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WebStyles.h5()),
                  ),
              ],
            )
          ],
        ),
      ],
    );
  }

  Widget shimmerLoading(double width1, double width2, context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.only(top: 80),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: width1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Shimmer.fromColors(
                        baseColor: ColorConsts.kCardsColor,
                        highlightColor:
                            ColorConsts.kBodyTextColor.withOpacity(0.3),
                        direction: ShimmerDirection.ltr,
                        child: Container(
                          color: ColorConsts.kCardsColor.withOpacity(0.5),
                          margin: EdgeInsets.only(right: 25),
                          height: 150,
                          width: 150,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 170)),
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 130)),
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 50)),
                        ],
                      )
                    ],
                  ),
                  Shimmer.fromColors(
                      baseColor: ColorConsts.kCardsColor,
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.3),
                      child: Container(
                        margin: EdgeInsets.only(top: 15, bottom: 15),
                        color: ColorConsts.kCardsColor,
                        height: 100,
                      )),
                  Shimmer.fromColors(
                      baseColor: ColorConsts.kCardsColor,
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.3),
                      child: Container(
                        margin: EdgeInsets.only(top: 15, bottom: 15),
                        color: ColorConsts.kCardsColor,
                        height: 120,
                      ))
                ],
              ),
            ),
            SizedBox(
              width: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            Container(
              width: width2,
              child: Column(
                children: [
                  Shimmer.fromColors(
                      baseColor: ColorConsts.kCardsColor,
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.3),
                      child: Container(
                        width: width2,
                        height: MediaQuery.of(context).size.height * 0.6,
                        color: ColorConsts.kCardsColor,
                      )),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget itemGrid(double width) {
    AdminControlller adminController = Get.find();

    int count =
        adminController.photographerProfile.value.portfolioImages!.length;
    const int itemsPerRow = 2;
    const double ratio = 1 / 1;
    const double horizontalPadding = 0;
    final double calcHeight = ((width / itemsPerRow) - (horizontalPadding)) *
        (count / itemsPerRow).ceil() *
        (1 / ratio);
    return SizedBox(
      width: width,
      height: calcHeight,
      child: GridView.builder(
        itemCount: count,
        // controller: yourScrollController,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            crossAxisCount: itemsPerRow,
            childAspectRatio: ratio),
        itemBuilder: (context, index) {
          return Container(
              height: 200,
              width: 200,
              child: ClipRRect(
                child: CachedNetworkImage(
                    imageUrl: adminController.photographerProfile.value
                        .portfolioImages![index].file!,
                    fit: BoxFit.cover),
              ));
        },
      ),
    );
  }

  Widget idCard(width) {
    AdminControlller adminController = Get.find();

    return Column(
      children: [
        ProfileHeading.web("ID Card"),
        Container(
          width: width,
          child: ClipRRect(
            child: CachedNetworkImage(
              imageUrl: adminController
                  .photographerProfile.value.userSettings!.idCard!,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }

  Widget pdfPortfolio(context) {
    AdminControlller adminControlller = Get.find();
    return Container(
        width: MediaQuery.of(context).size.width * 0.18,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: WebbuttonCustom(
            color: ColorConsts.kHeadingsAndLogosColor,
            title: 'View Portfolio PDF',
            onPressed: () {
              js.WebFunctions().open(adminControlller
                  .photographerProfile.value.userSettings!.portfolioPDF!);
              // _showPDFPreview(
              //     context,
              //     adminControlller
              //         .photographerProfile.value.userSettings!.portfolioPDF);
            },
            context: context));
  }

  void _showPDFPreview(BuildContext context, url) {
    Timer(const Duration(seconds: 1), () {});
    final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

    showDialog<void>(
        context: context,
        builder: (context) => CustomDialog(
            width: MediaQuery.of(context).size.width * 0.5,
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
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.65,
                                    child: SfPdfViewer.network(
                                      url!,
                                      key: _pdfViewerKey,
                                    )),
                                const SizedBox(
                                  height: 10,
                                ),
                              ],
                            )))))));
  }
}
