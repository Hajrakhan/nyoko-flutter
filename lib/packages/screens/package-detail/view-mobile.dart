import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class PackageDetailMobile extends StatelessWidget {
  int? chatId;
  PackageDetailMobile({
    required this.packageId,
    required this.chatId,
    super.key,
  });
  int packageId;
  PhotographerFullProfile photographerProfile = PhotographerFullProfile();

  PackagesController packagesController = Get.find();
  final controller = PageController(viewportFraction: 0.8, keepPage: true);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Get.find<AuthController>().isAdmin
          ? AdminMyAppBar(
              isWeb: false,
              title: "",
            )
          : null,
      body: FutureBuilder(
        future: packagesController.getPackageById(packageId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return shimmerLoading(context);
          } else {
            return Obx(() => Stack(
                  children: [
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              Container(
                                height: 10,
                                width: 20,
                                child: PageView.builder(
                                  controller: controller,
                                  itemCount:
                                      packagesController.getAllImages.length,
                                  itemBuilder: (x, c) {
                                    return const SizedBox();
                                  },
                                ),
                              ),
                              imageSlider(context),
                              if (!Get.find<AuthController>().isAdmin)
                                Positioned(
                                  top: 20,
                                  child: backButton(context),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  packagesController
                                      .selectedPackage.value.bookingItem!.name!,
                                  style: WebStyles.h5Bold(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                  ),
                                ),
                                if (ProfileController().isMe(packagesController
                                    .selectedPackage
                                    .value
                                    .bookingItem!
                                    .photographerId!
                                    .id))
                                  PopupMenuButton<String>(
                                    //theme settings
                                    color: ColorConsts.kCardsColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 10,

                                    onSelected: (value) {
                                      if (value == 'delete') {
                                        // delete option
                                        showCupertinoDialog(
                                            context: context,
                                            builder: (BuildContext context) =>
                                                CupertinoAlertDialog(
                                                  title: const Padding(
                                                    padding: EdgeInsets.only(
                                                        bottom: 10),
                                                    child: Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                          fontFamily:
                                                              kFontFamily,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ),
                                                  content: const Text(
                                                    'Are you sure you want to delete this package?',
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        fontFamily: kFontFamily,
                                                        color: ColorConsts
                                                            .kBodyTextColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                  ),
                                                  actions: [
                                                    CupertinoDialogAction(
                                                      child: const Text(
                                                        'Cancel',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                    CupertinoDialogAction(
                                                        child: const Text(
                                                            'Delete',
                                                            style: TextStyle(
                                                                color: ColorConsts
                                                                    .kCancelButtonColor)),
                                                        onPressed: () =>
                                                            packagesController
                                                                .deletePackage(
                                                                    packagesController
                                                                        .selectedPackage
                                                                        .value
                                                                        .bookingItem!
                                                                        .id!,
                                                                    context)),
                                                  ],
                                                )).then((value) => {
                                              Navigator.pop(context),
                                            });
                                      } else if (value == 'edit') {
                                        packagesController.error.value = "";
                                        packagesController.isError.value =
                                            false;

                                        packagesController
                                            .initializeEditPackage();

                                        Navigator.of(context).push(
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    EditPkgApp()));
                                      }
                                    },
                                    itemBuilder: (BuildContext context) =>
                                        <PopupMenuEntry<String>>[
                                      const PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                    ],
                                    child: const Icon(
                                      Icons.more_vert,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          details(
                            'Package Details',
                            packagesController
                                .selectedPackage.value.bookingItem!.description,
                            context,
                          ),
                          divider(),
                          details(
                            'Price',
                            packagesController
                                .selectedPackage.value.bookingItem!.price,
                            context,
                          ),
                          divider(),
                          if (packagesController
                              .selectedPackage.value!.location!.isNotEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.2,
                                      child: Text("Location",
                                          maxLines: 2,
                                          style: WebStyles.h6Bold())),
                                  Container(
                                      alignment: Alignment.centerRight,
                                      width: MediaQuery.of(context).size.width *
                                          0.55,
                                      child: Chip(
                                        padding: EdgeInsets.zero,
                                        shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(
                                                    AlignmentConstants
                                                        .borderRadius))),
                                        backgroundColor: ColorConsts.other,
                                        label: Text(
                                          packagesController.selectedPackage
                                                  .value.location![0].address ??
                                              "",
                                          maxLines: 4,
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor),
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          const SizedBox(
                            height: 30,
                          ),
                          if (!ProfileController().isMe(packagesController
                              .selectedPackage
                              .value
                              .bookingItem!
                              .photographerId!
                              .id))
                            if (!Get.find<AuthController>().isAdmin)
                              const SizedBox(
                                height: 30,
                              ),
                        ],
                      ),
                    ),
                    if (!ProfileController().isMe(packagesController
                        .selectedPackage.value.bookingItem!.photographerId!.id))
                      if (!Get.find<AuthController>().isAdmin)
                        Positioned(bottom: 0, child: requestABooking()),
                  ],
                ));
          }
        },
      ),
    );
  }

  Widget requestABooking() {
    return FutureBuilder(
        future: SearchData().getPhotographerProfileById(packagesController
            .selectedPackage.value.bookingItem!.photographerId!.id!),
        builder: (context, snapshot1) {
          return Container(
            color: ColorConsts.kBackgroundColor.withOpacity(0.8),
            padding: const EdgeInsets.only(left: 30, right: 30, bottom: 10),
            width: MediaQuery.of(context).size.width,
            child: TextButton(
              onPressed: () {
                // FirebaseAnalytics.instance.logEvent(
                //     name: 'RequestBooking',
                //     parameters: {'photographerId': snapshot.id ?? 0});
                String photogrpaherId =
                    encodeBookingId(snapshot1.data!.id.toString());
                var currentPath = GoRouter.of(context)
                    .routerDelegate
                    .currentConfiguration
                    .fullPath
                    .replaceFirst(':photographerId', photogrpaherId);
                currentPath = currentPath.replaceFirst(
                    ":packageDetailId",
                    encodeBookingId(packagesController
                        .selectedPackage.value.bookingItem!.id!
                        .toString()));

                if (chatId != null && chatId != 0) {
                  currentPath = currentPath.replaceAll(
                      ":chatId", encodeBookingId(chatId.toString()));
                  currentPath = currentPath.replaceAll(":id", photogrpaherId);
                  print(currentPath);
                }
                if (Get.find<AuthController>().isLoggedIn.value) {
                  Get.delete<CreateBookingController>();

                  GoRouter.of(context).go(
                    '$currentPath/${AppRoutes.createBooking}/$photogrpaherId',
                  );
                } else {
                  GoRouter.of(context).go(
                    '$currentPath/${AppRoutes.createBooking}/$photogrpaherId',
                  );
                }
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
                  const EdgeInsets.symmetric(vertical: 13, horizontal: 40),
                ),
              ),
              child: const Text(
                'Request a Booking',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          );
        });
  }

  divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        color: ColorConsts.kCardsColor,
        thickness: 2,
      ),
    );
  }

  Widget details(t1, t2, context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.2,
              child: Text(t1, maxLines: 2, style: WebStyles.h6Bold())),
          Container(
              alignment: Alignment.centerRight,
              width: MediaQuery.of(context).size.width * 0.6,
              child: Text(
                t2,
                textAlign: TextAlign.end,
                maxLines: 4,
                style: WebStyles.h8(ColorConsts.kBodyTextColor),
              ))
        ],
      ),
    );
  }

  Widget imageSlider(context) {
    List images = packagesController.getAllImages;
    return Column(
      children: [
        CarouselSlider(
            options: CarouselOptions(
                aspectRatio: 16 / 9,
                animateToClosest: false,
                viewportFraction: 1.0,
                autoPlay: true,
                height: MediaQuery.of(context).size.height * 0.51,
                autoPlayInterval: const Duration(seconds: 4),
                autoPlayAnimationDuration: const Duration(milliseconds: 300),
                autoPlayCurve: Curves.fastOutSlowIn,
                enlargeCenterPage: true,
                scrollDirection: Axis.horizontal,
                onPageChanged: (index, reason) {
                  if (index == 0) {
                    controller.jumpToPage(0);
                  } else {
                    controller.nextPage(
                        duration: Duration(microseconds: 20),
                        curve: Curves.easeOut);
                  }
                }),
            items: images.map((i) {
              return Builder(builder: (BuildContext context) {
                return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (context) {
                          return PhotographerPortfolioMobile(
                            images: packagesController.getAllImages,
                          );
                        }));
                      },
                      child: CachedNetworkImage(
                        imageUrl: i.file,
                        useOldImageOnUrlChange: true,
                        fit: BoxFit.fitHeight,
                        placeholder: (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.black,
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ));
              });
            }).toList()),
        Container(
          padding: const EdgeInsets.only(
            top: 10,
          ),
          child: SmoothPageIndicator(
              controller: controller,
              count: packagesController.getAllImages.length,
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
    );
  }

  Widget shimmerLoading(context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: Shimmer.fromColors(
                baseColor: ColorConsts.kCardsColor,
                highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.6,
                  color: ColorConsts.kCardsColor,
                )),
          ),
          const SizedBox(
            height: 20,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                    baseColor: ColorConsts.kCardsColor,
                    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                    child: Container(
                        margin: EdgeInsets.only(bottom: 10),
                        color: ColorConsts.kCardsColor,
                        height: 20,
                        width: 170)),
                for (int ij = 0; ij < 2; ij++)
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 10),
                                  color: ColorConsts.kCardsColor,
                                  height: 15,
                                  width: 110)),
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 10),
                                  color: ColorConsts.kCardsColor,
                                  height: 15,
                                  width: 110)),
                        ],
                      ),
                      const Divider(
                        color: ColorConsts.kCardsColor,
                        thickness: 1,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
