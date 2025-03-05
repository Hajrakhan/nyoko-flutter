import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/admin/widgets/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/widgets/reused-widgets.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/widgets/loading-app.dart';
import 'package:nyoko/homescreen/widgets/slider.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:shimmer/shimmer.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class PhotographerProfileAdminApp extends StatelessWidget {
  PhotographerProfileAdminApp({super.key, required this.id});
  int id;

  @override
  Widget build(BuildContext context) {
    AdminControlller adminController = Get.put(AdminControlller());
    double height = MediaQuery.of(context).size.height * 0.55;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        adminController.getPhotographerProfileById(id);
      }
    });
    return Obx(() {
      if (adminController.isLoading.value == true) {
        return shimmerEffect(context, height);
      } else if (adminController.photographerProfile.value.id == null) {
        return Scaffold(
          backgroundColor: ColorConsts.kBackgroundColor,
          appBar: AppBar(),
          body: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
            ),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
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
          ),
        );
      } else {
        return Scaffold(
            backgroundColor: ColorConsts.kBackgroundColor,
            appBar: AdminMyAppBar(
              isWeb: false,
              title: "",
            ),
            body: Stack(
              children: [
                Container(
                  child: SingleChildScrollView(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        adminController.isLoading.value == true
                            ? Shimmer.fromColors(
                                baseColor: Colors.grey,
                                highlightColor: Colors.white,
                                child: Container(
                                  height: 330,
                                  width:
                                      MediaQuery.of(context).size.width * 0.9,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: ColorConsts.kCardsColor,
                                  ),
                                ),
                              )
                            : ImagesSlider(
                                isPhotographer: true,
                                portfolio:
                                    adminController.photographerProfile.value,
                                height: height,
                              ),
                        const SizedBox(
                          height: 20,
                        ),
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal:
                                    AlignmentConstants.horizontalPadding),
                            child: header(
                                adminController.photographerProfile.value,
                                context)),
                        if (adminController.photographerProfile.value
                                .userSettings?.portfolioPDF !=
                            null)
                          pdfPortfolio(context),
                        adminController.photographerProfile.value.about == null
                            ? const SizedBox()
                            : Padding(
                                padding: const EdgeInsets.only(
                                  left: AlignmentConstants.horizontalPadding,
                                  right: AlignmentConstants.horizontalPadding,
                                ),
                                child: ProfileWidgets.about(adminController
                                    .photographerProfile.value.about!)),
                        if (adminController
                            .photographerProfile.value.bookingItems!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        AlignmentConstants.horizontalPadding),
                                child: ProfileHeading.app('Packages'),
                              ),
                              adminController.photographerProfile.value
                                      .bookingItems!.isNotEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: AlignmentConstants
                                                  .horizontalPadding -
                                              5),
                                      child: PackagesSlider(
                                        chatId: 0,
                                        photoshootDetailId: null,
                                        photographerFullProfile: adminController
                                            .photographerProfile.value,
                                      ),
                                    )
                                  : const Center(
                                      child: Text(
                                        'This photographer has no packages',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: ColorConsts.kBodyTextColor,
                                          fontFamily: kFontFamily,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        if (adminController.photographerProfile.value
                                .userSettings?.idCard !=
                            null)
                          idCard(),
                        AlignmentConstants().bottomPaddingConst(context),
                        Container(
                          height: 60,
                        )
                      ])),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                      color: ColorConsts.kBackgroundColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: AlignmentConstants.horizontalPadding),
                      child: ApprovalRequestReusedWidget().getButtons(
                          MediaQuery.of(context).size.width -
                              (AlignmentConstants.horizontalPadding * 2),
                          false,
                          adminController.photographerProfile.value.id,
                          context)),
                )
              ],
            ));
      }
    });
  }

  Widget idCard() {
    AdminControlller adminController = Get.find();
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileHeading.app('ID Card'),
          Container(
            width: double.infinity,
            child: ClipRRect(
              child: CachedNetworkImage(
                imageUrl: adminController
                    .photographerProfile.value.userSettings!.idCard!,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget header(PhotographerFullProfile profile, context) {
    AdminControlller adminControlller = Get.find();
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Column(
          children: [
            profile.profilePhoto == null
                ? defaultUserIcon()
                : SizedBox(
                    height: 100,
                    width: 100,
                    child: CachedNetworkImage(
                      imageUrl: adminControlller.profilePhoto!,
                      imageBuilder: (context, imageProvider) => Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            )),
                      ),
                    )),
            const SizedBox(height: 10),
            if (profile.dataVerified == true)
              const Text(
                'Photographer',
                style: TextStyle(
                  fontSize: 15,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                ),
              )
          ],
        ),
        const SizedBox(width: 20),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                adminControlller.fullName,
                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              profile.homeLocation == "" || profile.homeLocation == null
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              '${profile.homeLocation}',
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  Widget pdfPortfolio(context) {
    AdminControlller adminControlller = Get.find();
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.horizontalPadding),
      width: MediaQuery.of(context).size.width,
      child: TextButton(
        onPressed: () {
          js.WebFunctions().open(adminControlller
              .photographerProfile.value.userSettings!.portfolioPDF!);
        },
        style: ButtonStyle(
          backgroundColor:
              WidgetStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
          ),
        ),
        child: const Text(
          'View Portfolio PDF',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
