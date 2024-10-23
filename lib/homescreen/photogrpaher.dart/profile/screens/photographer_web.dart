import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/screens/create-booking-web.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messages-web.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/review-section-web.dart';
import 'package:nyoko/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/persistent-tab-view/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../Utils/consts/color_consts.dart';

class PhotographerProfileWeb extends StatelessWidget {
  final int id;
  bool? fromChat;
  final TextEditingController _detailsController = TextEditingController();
  PhotographerController profileController = Get.find();
  final yourScrollController = ScrollController();

  PhotographerProfileWeb({
    Key? key,
    required this.fromChat,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double width1 = MediaQuery.of(context).size.width * 0.38;
    double width2 = MediaQuery.of(context).size.width * 0.38;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Scaffold(
              appBar: MyAppBar(),
              body: Obx(() => profileController.loading.value == true
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            AlignmentConstants.getHorizontalPaddingWeb(context),
                      ),
                      child: shimmerLoading(width1, width2, context),
                    )
                  : RawScrollbar(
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
                              top: 80,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(
                                                right: 25),
                                            height: 150,
                                            width: 150,
                                            child: profileController
                                                        .profilePhoto ==
                                                    null
                                                ? defaultUserIcon(
                                                    size: 150, square: true)
                                                : ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            AlignmentConstants
                                                                .borderRadius),
                                                    child: CachedNetworkImage(
                                                      imageUrl:
                                                          profileController
                                                              .profilePhoto!,
                                                      fit: BoxFit.cover,
                                                      height: 150,
                                                      width: 150,
                                                    ),
                                                  ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 10),
                                                child: Text(
                                                    profileController.fullName,
                                                    style: WebStyles.h3Bold()),
                                              ),
                                              if (profileController
                                                      .homeLocation !=
                                                  null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    top: 10,
                                                  ),
                                                  child: Text(
                                                      profileController
                                                              .homeLocation!
                                                              .capitalize ??
                                                          "",
                                                      style: WebStyles.h4()),
                                                ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 10,
                                                ),
                                                child: RatingWidgets.web(
                                                    rating: profileController
                                                        .getRating),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                      if (profileController.about != null &&
                                          profileController.about != "")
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
                                                profileController.about ?? "",
                                                style: WebStyles.h7(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (profileController.photographerProfile
                                                  .value.dataVerified ==
                                              true &&
                                          profileController.photographerProfile
                                              .value.bookingItems!.isNotEmpty)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            requestABooking(
                                                profileController
                                                    .photographerProfile.value,
                                                context),
                                            ProfileHeading.web("Packages"),
                                            profileController
                                                    .photographerProfile
                                                    .value
                                                    .bookingItems!
                                                    .isNotEmpty
                                                ? PackagesSliderWeb(
                                                    isWeb: true,
                                                    width1: width1,
                                                    photographerFullProfile:
                                                        profileController
                                                            .photographerProfile
                                                            .value,
                                                  )
                                                : const Center(
                                                    child: Text(
                                                      'This photographer has no packages',
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        color: ColorConsts
                                                            .kBodyTextColor,
                                                        fontFamily: kFontFamily,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                          ],
                                        ),
                                      Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.4,
                                          child: ReviewSectionWeb()),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: AlignmentConstants
                                      .getHorizontalPaddingWeb(context),
                                ),
                                Container(
                                  width: width2,
                                  child: Column(
                                    children: [
                                      profileController.coverPhoto == null
                                          ? SizedBox()
                                          : Container(
                                              width: width2,
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.6,
                                              child: ClipRRect(
                                                child: CachedNetworkImage(
                                                  imageUrl: profileController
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
                      ),
                    )),
            );
          } else {
            // Use a narrower layout for smaller screens
            return BottomBarNew();
          }
        }));
  }

  Widget shimmerLoading(double width1, double width2, context) {
    return Container(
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
                    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
                    child: Container(
                      margin: EdgeInsets.only(top: 15, bottom: 15),
                      color: ColorConsts.kCardsColor,
                      height: 100,
                    )),
                Shimmer.fromColors(
                    baseColor: ColorConsts.kCardsColor,
                    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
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
                    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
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
    );
  }

  Widget itemGrid(double width) {
    int count =
        profileController.photographerProfile.value.portfolioImages!.length;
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
                    imageUrl: profileController.photographerProfile.value
                        .portfolioImages![index].file!,
                    fit: BoxFit.cover),
              ));
        },
      ),
    );
  }

  requestABooking(PhotographerFullProfile snapshot, context) =>
      !ProfileController().isMe(id)
          ? Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.18,
                  child: WebbuttonCustom(
                    title: 'Request a Booking',
                    context: context,
                    onPressed: () {
                      // FirebaseAnalytics.instance.logEvent(
                      //     name: 'RequestBooking',
                      //     parameters: {'photographerId': snapshot.id ?? 0});

                      CreateBookingController createBookingControlelr =
                          Get.put(CreateBookingController());

                      createBookingControlelr.reset();

                      CreateBookingWidgets()
                          .CreateBooking(context: context, profile: snapshot);
                    },
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    // EasyLoading.showToast('Creating Chat...')
                    ChatControllerGetx chatControllerGetx = Get.find();
                    chatControllerGetx.createChat(id, 0).then((value) => {
                          EasyLoading.dismiss(),
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: Scaffold(
                                  appBar: MyAppBar(),
                                  body: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: AlignmentConstants
                                            .getHorizontalPaddingWeb(context)),
                                    width: MediaQuery.of(context).size.width,
                                    height: MediaQuery.of(context).size.height *
                                        0.9,
                                    child: MessagingScreenWeb(
                                        inInbox: false,
                                        id: snapshot.id,
                                        chatId: value.chat!.id,
                                        name:
                                            ' ${snapshot.firstName} ${snapshot.lastName}',
                                        avatar: snapshot.profilePhoto),
                                  )))
                        });
                  },
                  child: RichText(
                    text: TextSpan(
                      text:
                          'Got an inquiry for the photographer before you book?',
                      style: WebStyles.h7(),
                      children: [
                        TextSpan(
                          text: ' Send a message instead.',
                          style: WebStyles.h7bold(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : SizedBox(
              width: MediaQuery.of(context).size.width * 0.18,
              child: WebbuttonCustom(
                title: 'Edit Profile',
                context: context,
                onPressed: () {
                  SettingController().switchToEditProfile(context, true);
                },
              ),
            );
}
