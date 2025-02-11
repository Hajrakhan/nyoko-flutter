import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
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
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/widgets/show-images.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class PackageDetailWeb extends StatelessWidget {
  PackageDetailWeb({super.key, required this.packageId});
  int packageId;
  PackagesController packagesController = Get.find();
  PhotographerFullProfile photographerProfile = PhotographerFullProfile();
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    final yourScrollController = ScrollController();

    double itemHeight = size.height * 0.6;

    final double width1 = size.width * 0.45;
    final double width2 = size.width * 0.35;
    final double imageWidth = size.width * 0.2;
    final double imageHeight = size.height * 0.28;

    return Scaffold(
        appBar: Get.find<AuthController>().isAdmin == true
            ? AdminMyAppBar(
                isWeb: true,
                title: "",
              )
            : MyAppBar() as PreferredSizeWidget,
        body: FutureBuilder(
            future: packagesController.getPackageById(packageId),
            builder: (context1, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return shimmerLoading(imageWidth, width1, context, imageHeight);
              } else {
                return RawScrollbar(
                    thumbColor: ColorConsts.kCardsColor,
                    radius: const Radius.circular(20),
                    thumbVisibility: true,
                    controller: yourScrollController,
                    thickness: 10,
                    trackVisibility: true,
                    child: Padding(
                        padding: EdgeInsets.only(
                            top: 30,
                            left: AlignmentConstants.getHorizontalPaddingWeb(
                                context),
                            right: AlignmentConstants.getHorizontalPaddingWeb(
                                context)),
                        child: SingleChildScrollView(
                            controller: yourScrollController,
                            child:
                                Obx(
                                    () =>
                                        packagesController.isLoading.value ==
                                                true
                                            ? shimmerLoading(imageWidth, width1,
                                                context, imageHeight)
                                            : Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                            packagesController
                                                                .selectedPackage
                                                                .value
                                                                .bookingItem!
                                                                .name!,
                                                            style: WebStyles
                                                                .h2SemiBold(
                                                              color: ColorConsts
                                                                  .kHeadingsAndLogosColor,
                                                            )),
                                                        if (ProfileController()
                                                            .isMe(packagesController
                                                                .selectedPackage
                                                                .value
                                                                .bookingItem!
                                                                .photographerId!
                                                                .id))
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right:
                                                                        30.0),
                                                            child:
                                                                PopupMenuButton<
                                                                    String>(
                                                              //theme settings
                                                              color: ColorConsts
                                                                  .kCardsColor,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                              ),
                                                              elevation: 10,

                                                              onSelected:
                                                                  (value) {
                                                                if (value ==
                                                                    'delete') {
                                                                  // delete option
                                                                  showCupertinoDialog(
                                                                      context:
                                                                          context,
                                                                      builder: (BuildContext
                                                                              context) =>
                                                                          CupertinoAlertDialog(
                                                                            title:
                                                                                const Padding(
                                                                              padding: EdgeInsets.only(bottom: 10),
                                                                              child: Text(
                                                                                'Delete',
                                                                                style: TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.bold),
                                                                              ),
                                                                            ),
                                                                            content:
                                                                                const Text(
                                                                              'Are you sure you want to delete this package?',
                                                                              style: TextStyle(fontSize: 14, fontFamily: kFontFamily, color: ColorConsts.kBodyTextColor, fontWeight: FontWeight.w400),
                                                                            ),
                                                                            actions: [
                                                                              CupertinoDialogAction(
                                                                                child: const Text(
                                                                                  'Cancel',
                                                                                  style: TextStyle(color: Colors.white),
                                                                                ),
                                                                                onPressed: () {
                                                                                  GoRouter.of(context).pop();
                                                                                },
                                                                              ),
                                                                              CupertinoDialogAction(child: const Text('Delete', style: TextStyle(color: ColorConsts.kCancelButtonColor)), onPressed: () => packagesController.deletePackage(packagesController.selectedPackage.value.bookingItem!.id!, context)),
                                                                            ],
                                                                          )).then(
                                                                      (value) =>
                                                                          {
                                                                            GoRouter.of(context).pop()
                                                                          });
                                                                } else if (value ==
                                                                    'edit') {
                                                                  packagesController
                                                                      .initializeEditPackage();
                                                                  editPkgWeb(
                                                                      context);
                                                                }
                                                              },
                                                              itemBuilder: (BuildContext
                                                                      context) =>
                                                                  <PopupMenuEntry<
                                                                      String>>[
                                                                const PopupMenuItem<
                                                                    String>(
                                                                  value:
                                                                      'delete',
                                                                  child: Text(
                                                                      'Delete'),
                                                                ),
                                                                const PopupMenuItem<
                                                                    String>(
                                                                  value: 'edit',
                                                                  child: Text(
                                                                      'Edit'),
                                                                ),
                                                              ],
                                                              child: const Icon(
                                                                Icons
                                                                    .more_horiz,
                                                                size: 30,
                                                                color: ColorConsts
                                                                    .kHeadingsAndLogosColor,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                    const SizedBox(
                                                      height: 20,
                                                    ),
                                                    Row(
                                                      children: [
                                                        GestureDetector(
                                                          onTap: () {
                                                            showImages(
                                                                context,
                                                                0,
                                                                packagesController
                                                                    .getAllImages);
                                                          },
                                                          child: ClipRRect(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                    AlignmentConstants
                                                                        .borderRadius),
                                                            child:
                                                                CachedNetworkImage(
                                                              fit: BoxFit.cover,
                                                              imageUrl: packagesController
                                                                  .selectedPackage
                                                                  .value
                                                                  .bookingItem!
                                                                  .coverImage!,
                                                              height:
                                                                  itemHeight,
                                                              width: width1,
                                                              placeholder:
                                                                  (context,
                                                                          url) =>
                                                                      Center(
                                                                child: Shimmer
                                                                    .fromColors(
                                                                  baseColor:
                                                                      Colors
                                                                          .black,
                                                                  highlightColor:
                                                                      Colors
                                                                          .grey,
                                                                  child:
                                                                      SizedBox(
                                                                    height:
                                                                        itemHeight,
                                                                    child:
                                                                        const Icon(
                                                                      Icons
                                                                          .image,
                                                                      size: 50,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                                    left: 20)),
                                                        SizedBox(
                                                          width: width2,
                                                          height: itemHeight,
                                                          child:
                                                              GridView.builder(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            gridDelegate:
                                                                const SliverGridDelegateWithFixedCrossAxisCount(
                                                              crossAxisCount: 2,
                                                              crossAxisSpacing:
                                                                  20,
                                                              mainAxisSpacing:
                                                                  20,
                                                              childAspectRatio:
                                                                  1.23,
                                                            ),
                                                            itemCount: (packagesController
                                                                            .getAllImages
                                                                            .length -
                                                                        1) >
                                                                    4
                                                                ? 4
                                                                : packagesController
                                                                        .getAllImages
                                                                        .length -
                                                                    1,
                                                            itemBuilder:
                                                                (context,
                                                                    index1) {
                                                              final isLastImage = index1 ==
                                                                      3 &&
                                                                  packagesController
                                                                          .getAllImages
                                                                          .length >
                                                                      4;
                                                              int actualIndex =
                                                                  index1 + 1;

                                                              return SizedBox(
                                                                height:
                                                                    imageHeight,
                                                                child:
                                                                    ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                          AlignmentConstants
                                                                              .borderRadius),
                                                                  child: Stack(
                                                                    children: [
                                                                      GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          showImages(
                                                                              context,
                                                                              actualIndex,
                                                                              packagesController.getAllImages);
                                                                        },
                                                                        child:
                                                                            CachedNetworkImage(
                                                                          fit: BoxFit
                                                                              .cover,
                                                                          imageUrl: packagesController
                                                                              .getAllImages[actualIndex]
                                                                              .file!,
                                                                          height:
                                                                              imageHeight,
                                                                          width:
                                                                              imageWidth,
                                                                          placeholder: (context, url) =>
                                                                              Center(
                                                                            child:
                                                                                Shimmer.fromColors(
                                                                              baseColor: Colors.black,
                                                                              highlightColor: Colors.grey,
                                                                              child: SizedBox(
                                                                                height: itemHeight * 0.5,
                                                                                child: const Icon(
                                                                                  Icons.image,
                                                                                  size: 50,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      if (isLastImage)
                                                                        Positioned.fill(
                                                                            child: GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            final currentPath =
                                                                                GoRouter.of(context).routerDelegate.currentConfiguration.fullPath.replaceFirst(':id', encodeBookingId(packagesController.selectedPackage.value.bookingItem!.id.toString()));
                                                                            GoRouter.of(context).push(
                                                                              '$currentPath/${AppRoutes.packagesPortfolioScreen}',
                                                                            );
                                                                          },
                                                                          child: ClipRRect(
                                                                              borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
                                                                              child: BackdropFilter(
                                                                                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                                                                                child: Container(
                                                                                  color: Colors.black.withOpacity(0.5),
                                                                                  child: const Center(
                                                                                    child: Text(
                                                                                      'View All',
                                                                                      style: TextStyle(
                                                                                        color: Colors.white,
                                                                                        fontSize: 18,
                                                                                        fontWeight: FontWeight.bold,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              )),
                                                                        ))
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    const SizedBox(
                                                      height: 30,
                                                    ),
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(
                                                          width: width1,
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              profileWidget(
                                                                  context,
                                                                  width1),
                                                              const SizedBox(
                                                                height: 30,
                                                              ),
                                                              packageDetails(
                                                                  width1)
                                                            ],
                                                          ),
                                                        ),
                                                        const Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                                    left: 20)),
                                                        Container(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      30),
                                                          width: width2,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        7),
                                                            border: Border.all(
                                                              color: ColorConsts
                                                                  .kCardsColor,
                                                              width: 1,
                                                            ),
                                                          ),
                                                          child: Column(
                                                            children: [
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  headingBody(
                                                                      "CATEGORY",
                                                                      packagesController
                                                                          .selectedPackage
                                                                          .value
                                                                          .bookingItem!
                                                                          .catagory!
                                                                          .name,
                                                                      context),
                                                                  headingBody(
                                                                      "PRICE",
                                                                      '${packagesController.selectedPackage.value.bookingItem!.price}',
                                                                      context),
                                                                ],
                                                              ),
                                                              const Divider(
                                                                color: ColorConsts
                                                                    .kCardsColor,
                                                                thickness: 1,
                                                              ),
                                                              Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  headingBody(
                                                                      "DURATION",
                                                                      '${packagesController.selectedPackage.value.bookingItem!.time} hour',
                                                                      context),
                                                                  headingBody(
                                                                      "LOCATION",
                                                                      packagesController
                                                                          .selectedPackage
                                                                          .value
                                                                          .location!
                                                                          .first
                                                                          .address!,
                                                                      context),
                                                                ],
                                                              ),
                                                              if (!ProfileController().isMe(
                                                                  packagesController
                                                                      .selectedPackage
                                                                      .value
                                                                      .bookingItem!
                                                                      .photographerId!
                                                                      .id))
                                                                if (!Get.find<
                                                                        AuthController>()
                                                                    .isAdmin)
                                                                  Column(
                                                                    children: [
                                                                      const Divider(
                                                                        color: ColorConsts
                                                                            .kCardsColor,
                                                                        thickness:
                                                                            1,
                                                                      ),
                                                                      Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Container(
                                                                            padding:
                                                                                const EdgeInsets.only(bottom: 20, top: 20),
                                                                            width:
                                                                                MediaQuery.of(context).size.width * 0.18,
                                                                            child:
                                                                                WebbuttonCustom(
                                                                              title: 'Request a Booking',
                                                                              context: context,
                                                                              onPressed: () {
                                                                                // FirebaseAnalytics.instance.logEvent(
                                                                                //     name: 'RequestBooking',
                                                                                //     parameters: {'photographerId': snapshot.id ?? 0});

                                                                                var currentPath = GoRouter.of(context).routerDelegate.currentConfiguration.fullPath.replaceFirst(':photographerId', encodeBookingId(photographerProfile.id.toString()));
                                                                                currentPath = currentPath.replaceFirst(":packageDetailId", encodeBookingId(packagesController.selectedPackage.value.bookingItem!.id!.toString()));
                                                                                CreateBookingController createBookingControlelr = Get.put(CreateBookingController());
                                                                                // createBookingControlelr.selectedPkg!.value = photographerProfile.bookingItems!.where((element) => element.id == packagesController.selectedPackage.value.bookingItem!.id).first;
                                                                                if (Get.find<AuthController>().isLoggedIn.value) {
                                                                                  FirebaseAnalytics.instance.logEvent(name: 'RequestBooking', parameters: {
                                                                                    'photographerId': photographerProfile.id ?? 0
                                                                                  });
                                                                                  Get.delete<CreateBookingController>();
                                                                                  CreateBookingController createBookingControlelr = Get.put(CreateBookingController());
                                                                                  createBookingControlelr.reset();

                                                                                  GoRouter.of(context).go(
                                                                                    '$currentPath/${AppRoutes.createBooking}',
                                                                                  );
                                                                                } else {
                                                                                  Get.find<AuthController>().redirectAfterLogin = currentPath;

                                                                                  Get.find<AuthController>().Uid = photographerProfile.id;

                                                                                  GoRouter.of(context).go(
                                                                                    '$currentPath/${AppRoutes.createBooking}',
                                                                                  );
                                                                                }
                                                                              },
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  )
                                                            ],
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .height *
                                                              0.12,
                                                    )
                                                  ])))));
              }
            }));
  }

  Widget shimmerLoading(
      double imageWidth, double width1, context, imageheight) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.only(
            top: 30,
            left: AlignmentConstants.getHorizontalPaddingWeb(context),
            right: AlignmentConstants.getHorizontalPaddingWeb(context)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: width1,
                  child: Shimmer.fromColors(
                      baseColor: ColorConsts.kCardsColor,
                      highlightColor:
                          ColorConsts.kBodyTextColor.withOpacity(0.3),
                      child: Container(
                        width: width1,
                        height: MediaQuery.of(context).size.height * 0.55,
                        color: ColorConsts.kCardsColor,
                      )),
                ),
                const Padding(padding: EdgeInsets.only(left: 20)),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  width: MediaQuery.of(context).size.width * 0.35,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int i = 0; i < 2; i++)
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (int i = 0; i < 2; i++)
                                Shimmer.fromColors(
                                    baseColor: ColorConsts.kCardsColor,
                                    highlightColor: ColorConsts.kBodyTextColor
                                        .withOpacity(0.3),
                                    child: Container(
                                        color: ColorConsts.kCardsColor,
                                        height:
                                            MediaQuery.of(context).size.width *
                                                0.12,
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.16)),
                            ]),
                      const SizedBox(
                        height: 30,
                      ),
                    ],
                  ),
                )
              ],
            ),
            SizedBox(
              height: 20,
            ),
            Row(
              children: [
                SizedBox(
                  width: imageWidth,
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
                              height: 90,
                              width: 90,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Shimmer.fromColors(
                                  baseColor: ColorConsts.kCardsColor,
                                  highlightColor: ColorConsts.kBodyTextColor
                                      .withOpacity(0.3),
                                  child: Container(
                                      margin: EdgeInsets.only(bottom: 10),
                                      color: ColorConsts.kCardsColor,
                                      height: 20,
                                      width: 170)),
                              Shimmer.fromColors(
                                  baseColor: ColorConsts.kCardsColor,
                                  highlightColor: ColorConsts.kBodyTextColor
                                      .withOpacity(0.3),
                                  child: Container(
                                      margin: EdgeInsets.only(bottom: 10),
                                      color: ColorConsts.kCardsColor,
                                      height: 20,
                                      width: 130)),
                              Shimmer.fromColors(
                                  baseColor: ColorConsts.kCardsColor,
                                  highlightColor: ColorConsts.kBodyTextColor
                                      .withOpacity(0.3),
                                  child: Container(
                                      color: ColorConsts.kCardsColor,
                                      height: 20,
                                      width: 50)),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  headingBody(String h1, String h2, context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      alignment: Alignment.centerLeft,
      width: MediaQuery.of(context).size.width * 0.12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(h1,
              style:
                  WebStyles.h7bold(color: ColorConsts.kHeadingsAndLogosColor)),
          Text(h2, style: WebStyles.h7bold(color: ColorConsts.kBodyTextColor)),
        ],
      ),
    );
  }

  packageDetails(width) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "PACKAGE DETAILS",
          style: WebStyles.h5Bold(color: ColorConsts.kHeadingsAndLogosColor),
        ),
        SizedBox(
          height: 15,
        ),
        SizedBox(
            width: width,
            child: Text(
              packagesController
                  .selectedPackage.value.bookingItem!.description!,
              style: WebStyles.h6Bold(color: ColorConsts.kBodyTextColor),
            ))
      ],
    );
  }

  Widget profileWidget(context, width1) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 25),
            height: 120,
            width: 120,
            child: packagesController.selectedPackage.value.bookingItem!
                        .photographerId!.profilePhoto ==
                    ""
                ? defaultUserIcon(size: 90, square: true)
                : ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    child: CachedNetworkImage(
                      imageUrl: packagesController.selectedPackage.value
                          .bookingItem!.photographerId!.profilePhoto!,
                      fit: BoxFit.cover,
                      height: 100,
                      width: 100,
                    ),
                  ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: width1 - 200,
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                    '${packagesController.selectedPackage.value.bookingItem!.photographerId!.firstName} ${packagesController.selectedPackage.value.bookingItem!.photographerId!.lastName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: WebStyles.h4BoldLato()),
              ),
              if (packagesController.selectedPackage.value.bookingItem!
                      .photographerId!.homeLocation !=
                  null)
                Container(
                  width: width1 - 200,
                  padding: const EdgeInsets.only(top: 10, bottom: 10),
                  child: Text(
                      packagesController.selectedPackage.value.bookingItem!
                          .photographerId!.homeLocation!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WebStyles.h6()),
                ),
              FutureBuilder(
                  future: SearchData().getPhotographerProfileById(
                      packagesController.selectedPackage.value.bookingItem!
                          .photographerId!.id!),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox();
                    } else {
                      photographerProfile = snapshot.data!;
                      return RatingWidgets.web(
                          rating:
                              '${photographerProfile.totalRatingAsUser!.toStringAsFixed(1)} (${photographerProfile.totalReviewsAsUser})');
                    }
                  })
            ],
          )
        ],
      ),
    ]);
  }
}
