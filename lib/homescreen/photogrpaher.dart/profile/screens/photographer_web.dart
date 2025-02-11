import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/review-section-web.dart';
import 'package:nyoko/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transparent_image/transparent_image.dart';

import '../../../../../Utils/consts/color_consts.dart';

class PhotographerScreenWeb extends StatelessWidget {
  final int id;
  int? chatId;
  final TextEditingController _detailsController = TextEditingController();
  PhotographerController profileController = Get.put(PhotographerController());
  final yourScrollController = ScrollController();
  int? bookingId;

  PhotographerScreenWeb(
      {Key? key, required this.chatId, this.bookingId, required this.id})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    double width1 = MediaQuery.of(context).size.width * 0.38;
    double width2 = MediaQuery.of(context).size.width * 0.38;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: MyAppBar(),
      body: FutureBuilder(
          future: profileController.getPhotographerProfileById(id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      AlignmentConstants.getHorizontalPaddingWeb(context),
                ),
                child: shimmerLoading(width1, width2, context),
              );
            } else {
              return Obx(() {
                if (profileController.loading.value == true) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          AlignmentConstants.getHorizontalPaddingWeb(context),
                    ),
                    child: shimmerLoading(width1, width2, context),
                  );
                } else if (profileController.photographerProfile.value.id ==
                    null) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          AlignmentConstants.getHorizontalPaddingWeb(context),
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
                              style: AppStyles.smallBody(
                                  ColorConsts.kBodyTextColor)),
                        ],
                      ),
                    ),
                  );
                } else {
                  return RawScrollbar(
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
                            child: profileController.photographerProfile.value
                                        .dataVerified ==
                                    null
                                ? userProfile(context)
                                : profileController.photographerProfile.value
                                            .dataVerified ==
                                        false
                                    ? userProfile(context)
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: width1,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                profileDetailSection(context),
                                                if (profileController.about !=
                                                        null &&
                                                    profileController.about !=
                                                        "")
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      ProfileHeading.web(
                                                          "About"),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                          bottom: 20,
                                                        ),
                                                        child: Text(
                                                          profileController
                                                                  .about ??
                                                              "",
                                                          style: WebStyles.h7(),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                if (profileController
                                                    .photographerProfile
                                                    .value
                                                    .bookingItems!
                                                    .isNotEmpty)
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      requestABooking(
                                                          profileController
                                                              .photographerProfile
                                                              .value,
                                                          context),
                                                      ProfileHeading.web(
                                                          "Packages"),
                                                      profileController
                                                              .photographerProfile
                                                              .value
                                                              .bookingItems!
                                                              .isNotEmpty
                                                          ? PackagesSliderWeb(
                                                              chatId: chatId!,
                                                              isWeb: true,
                                                              width1: width1,
                                                              bookingId:
                                                                  bookingId,
                                                              photographerFullProfile:
                                                                  profileController
                                                                      .photographerProfile
                                                                      .value,
                                                            )
                                                          : const Center(
                                                              child: Text(
                                                                'This photographer has no packages',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 15,
                                                                  color: ColorConsts
                                                                      .kBodyTextColor,
                                                                  fontFamily:
                                                                      kFontFamily,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ),
                                                    ],
                                                  ),
                                                Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.4,
                                                    child: ReviewSectionWeb()),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            width: AlignmentConstants
                                                .getHorizontalPaddingWeb(
                                                    context),
                                          ),
                                          Container(
                                            width: width2,
                                            child: Column(
                                              children: [
                                                profileController.coverPhoto ==
                                                        null
                                                    ? SizedBox()
                                                    : Container(
                                                        width: width2,
                                                        height: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .height *
                                                            0.6,
                                                        child: ClipRRect(
                                                          child:
                                                              CachedNetworkImage(
                                                            imageUrl:
                                                                profileController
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
                      ));
                }
              });
            }
          }),
    );
  }

  Widget profileDetailSection(context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 25),
              height: 150,
              width: 150,
              child: profileController.profilePhoto == null
                  ? defaultUserIcon(size: 150, square: true)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      child: CachedNetworkImage(
                        imageUrl: profileController.profilePhoto!,
                        fit: BoxFit.cover,
                        height: 150,
                        width: 150,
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
                  child: Text(profileController.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WebStyles.h3Bold()),
                ),
                if (profileController.homeLocation != null)
                  Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    padding: const EdgeInsets.only(
                      top: 10,
                    ),
                    child: Text(
                        profileController.homeLocation!.capitalize ?? "",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WebStyles.h4()),
                  ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: 10,
                  ),
                  child: RatingWidgets.web(rating: profileController.getRating),
                )
              ],
            )
          ],
        ),
        if (!profileController.isMe(id) &&
            Get.find<AuthController>().isLoggedIn.value)
          popupButton(profileController.photographerProfile.value, context)
      ],
    );
  }

  Widget userProfile(context) {
    double width2 = MediaQuery.of(context).size.width * 0.38;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: double.infinity,
            height: 300,
            padding: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
            child: profileController.coverPhoto == null
                ? defaultCoverImage(height: 300)
                : ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    child: FadeInImage.memoryNetwork(
                      placeholder: kTransparentImage,
                      image: profileController.coverPhoto!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: MediaQuery.of(context).size.width * 0.36,
                  child: profileDetailSection(context)),
              SizedBox(width: width2, child: ReviewSectionWeb()),
            ]),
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
          return GestureDetector(
            onTap: () {
              showImages(context, index);
            },
            child: Container(
                height: 200,
                width: 200,
                child: ClipRRect(
                  child: CachedNetworkImage(
                      imageUrl: profileController.photographerProfile.value
                          .portfolioImages![index].file!,
                      fit: BoxFit.cover),
                )),
          );
        },
      ),
    );
  }

  _showReportDialog(
      PhotographerFullProfile snapshot, context, bool blockAsWell) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return CustomDialog(
            width: MediaQuery.of(context).size.width * 0.4,
            widget: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Why do you want to report this?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Your report is anonymous unless you're reporting an intellectual property infringement. If someone is in immediate danger, call the local emergency service—don't wait.",
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorConsts.kBodyTextColor,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(height: 15),
                FutureBuilder(
                  future: UserData().getTemplates(),
                  builder: (context, snapshot1) {
                    if (snapshot1.connectionState == ConnectionState.waiting) {
                      return Column(
                        children: [
                          Shimmer.fromColors(
                            baseColor: Colors.black,
                            highlightColor: Colors.grey,
                            child: Column(
                              children: [
                                divider(),
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(""),
                                      Icon(
                                        Icons.chevron_right,
                                        color: ColorConsts.kBodyTextColor,
                                      ),
                                    ],
                                  ),
                                ),
                                divider(),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else {
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: snapshot1.data!.length,
                        itemBuilder: (context, i) {
                          return Column(
                            children: [
                              divider(),
                              showOption(snapshot1.data![i], snapshot, context,
                                  blockAsWell),
                              divider(),
                            ],
                          );
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          );
        });
  }

  _showBlockDialog(PhotographerFullProfile snapshot, context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomDialog(
          padding: 0.0,
          width: MediaQuery.of(context).size.width * 0.4,
          widget: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (snapshot.profilePhoto == null)
                defaultUserIcon(size: 90, square: true)
              else
                ClipOval(
                  child: imageLoader(
                    snapshot.profilePhoto!,
                    height: MediaQuery.of(context).size.width * 0.06,
                    width: MediaQuery.of(context).size.width * 0.06,
                    fit: BoxFit.cover,
                    borderRadius: [12, 12, 12, 12],
                  ),
                ),
              Container(
                  padding: const EdgeInsets.only(top: 10, bottom: 5),
                  child: Text(
                    'Block ${snapshot.username}?',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: kFontFamily),
                  )),
              const Text(
                'This will block all interactions with their current and future activities',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14,
                    color: ColorConsts.kBodyTextColor,
                    fontFamily: kFontFamily),
              ),
              const SizedBox(height: 10),
              blockDialogRow(
                Icons.block,
                "They won't be able to message you or find your profile or your content on Nyoko.",
              ),
              blockDialogRow(
                Icons.notifications_off,
                "They won't be notified that you blocked them.",
              ),
              blockDialogRow(
                Icons.settings,
                "You can unblock them any time in settings.",
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.3,
                height: MediaQuery.of(context).size.width * 0.03,
                child: WebbuttonCustom(
                    title: "Block",
                    onPressed: () async {
                      EasyLoading.show(status: 'Blocking');
                      await UserData().blockUser(snapshot.id!).then((value) {
                        EasyLoading.dismiss();
                        if (value == 201) {
                          HomeController homeController = Get.find();
                          Navigator.of(context).pop();
                          showSnackBar(
                              SuccessMessage.userBlocked, true, context);
                          if (AuthController().isVerifiedPhotographer) {
                            GoRouter.of(context)
                                .replace('/${AppRoutes.dashbaordScreen}');
                          } else {
                            GoRouter.of(context)
                                .replace('/${AppRoutes.homeScreen}');
                          }
                        } else {
                          Navigator.of(context).pop();
                          showSnackBar(
                              SystemErrorMessages.userWithActiveBookingBlocked,
                              false,
                              context);
                        }
                      });
                    },
                    context: context),
              ),
              const SizedBox(height: 15),
              InkWell(
                onTap: () async {
                  Navigator.of(context).pop();
                  _showReportDialog(snapshot, context, true);
                },
                child: const Text(
                  'Block and Report',
                  style: TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                "Your report is anonymous, unless you're reporting an intellectual property infringement.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    color: ColorConsts.kBodyTextColor,
                    fontFamily: kFontFamily),
              ),
            ],
          ),
        );
      },
    );
  }

  _showReportTextBoxBottomSheet(Template template,
      PhotographerFullProfile snapshot, context, bool blockAsWell) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return CustomDialog(
            width: MediaQuery.of(context).size.width * 0.4,
            widget: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                    padding: const EdgeInsets.only(top: 0, bottom: 5),
                    child: const Text(
                      'Tell us more, Why do you want to report this account? ',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: kFontFamily),
                    )),
                const Text(
                  "Your report is anonymous. Please provide additional information to help us better understand the matter.",
                  style: TextStyle(
                      fontSize: 12,
                      color: ColorConsts.kBodyTextColor,
                      fontFamily: kFontFamily),
                ),
                const SizedBox(
                  height: 20,
                ),
                inputField(
                  context: context,
                  maxLines: 8,
                  minLines: 4,
                  title: 'Share additional details',
                  controller: _detailsController,
                  inputType: TextInputType.text,
                  obscureText: false,
                  validator: Validators.detailValidation,
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.3,
                  child: WebbuttonCustom(
                      title: "Report",
                      onPressed: () async {
                        await UserData()
                            .reportUser(
                                againstUser: snapshot.id!,
                                title: template.title,
                                templateId: template.id,
                                detail: _detailsController.text)
                            .then((value) async {
                          if (value == 201) {
                            if (blockAsWell) {
                              await UserData()
                                  .blockUser(snapshot.id!)
                                  .then((value) {
                                ChatControllerGetx chatControllerGetx =
                                    Get.find();
                                if (value == 201) {
                                  HomeController homeController = Get.find();

                                  Navigator.of(context).pop();

                                  _showReportSuccessBottomSheet(
                                      snapshot,
                                      'Thanks for letting us know',
                                      'Your feedback is important in helping us keep the Nyoko community safe.',
                                      context);

                                  if (AuthController().isVerifiedPhotographer) {
                                    GoRouter.of(context).replace(
                                        '/${AppRoutes.dashbaordScreen}');
                                  } else {
                                    GoRouter.of(context)
                                        .replace('/${AppRoutes.homeScreen}');
                                  }
                                } else {
                                  Navigator.of(context).pop();
                                  showSnackBar(
                                      SystemErrorMessages
                                          .userWithActiveBookingBlocked,
                                      false,
                                      context);
                                }
                              });
                            } else {
                              Navigator.of(context).pop();
                              _showReportSuccessBottomSheet(
                                  snapshot,
                                  'Thanks for letting us know',
                                  'Your feedback is important in helping us keep the Nyoko community safe.',
                                  context);
                            }
                          } else {
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();

                            showSnackBar(
                                "You can't report this user", false, context);
                          }
                        });
                      },
                      context: context),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          );
        });
  }

  _showReportSuccessBottomSheet(
      PhotographerFullProfile snapshot, String s1, String s2, context) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return CustomDialog(
              width: MediaQuery.of(context).size.width * 0.3,
              widget: Container(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                width: MediaQuery.of(context).size.width * 0.3,
                height: MediaQuery.of(context).size.height * 0.3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Lottie.asset('assets/success.json', repeat: false),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                        padding: const EdgeInsets.only(top: 10, bottom: 5),
                        child: Text(
                          s1,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: kFontFamily),
                        )),
                    Expanded(
                      child: Text(
                        s2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 14,
                            color: ColorConsts.kBodyTextColor,
                            fontFamily: kFontFamily),
                      ),
                    ),
                  ],
                ),
              ));
        });
  }

  Widget showOption(Template template, snapshot, context, bool blockAsWell) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        _showReportTextBoxBottomSheet(template, snapshot, context, blockAsWell);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(template.title!),
            const Icon(Icons.chevron_right, color: ColorConsts.kBodyTextColor)
          ],
        ),
      ),
    );
  }

  blockDialogRow(
    icon,
    text,
  ) {
    return Container(
      padding: const EdgeInsets.only(top: 5, bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ColorConsts.kBodyTextColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: ColorConsts.kTextColor,
                fontFamily: kFontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }

  popupButton(snapshot, context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 40),
      color: ColorConsts.kCardsColor,
      onSelected: (value) {
        switch (value) {
          case 'block':
            _showBlockDialog(snapshot, context);

            break;
          case 'report':
            _showReportDialog(snapshot, context, false);

            break;
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'block',
          child: Text('Block'),
        ),
        const PopupMenuItem<String>(
          value: 'report',
          child: Text('Report'),
        ),
      ],
      child: const Icon(
        Icons.more_vert,
        color: ColorConsts.kHeadingsAndLogosColor,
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

                      final currentPath = GoRouter.of(context)
                          .routerDelegate
                          .currentConfiguration
                          .fullPath
                          .replaceFirst(':photographerId',
                              encodeBookingId(snapshot.id.toString()));
                      if (Get.find<AuthController>().isLoggedIn.value) {
                        // FirebaseAnalytics.instance.logEvent(
                        //     name: 'RequestBooking',
                        //     parameters: {'photographerId': snapshot.id ?? 0});
                        Get.delete<CreateBookingController>();
                        CreateBookingController createBookingControlelr =
                            Get.put(CreateBookingController());
                        createBookingControlelr.reset();

                        GoRouter.of(context).go(
                            '$currentPath/${AppRoutes.createBooking}',
                            extra: {"photographerprofile": snapshot});
                      } else {
                        Get.find<AuthController>().Uid = snapshot.id;

                        GoRouter.of(context).go(
                            '$currentPath/${AppRoutes.createBooking}',
                            extra: {"photographerprofile": snapshot});
                      }
                    },
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    final currentPath = GoRouter.of(context)
                        .routerDelegate
                        .currentConfiguration
                        .fullPath
                        .replaceFirst(':photographerId',
                            encodeBookingId(snapshot.id.toString()));
                    final route = "$currentPath/${AppRoutes.sendamessage}";
                    if (Get.find<AuthController>().isLoggedIn.value) {
                      // EasyLoading.showToast('Creating Chat...')
                      ChatControllerGetx chatControllerGetx = Get.find();
                      chatControllerGetx.createChat(id, 0).then((value) => {
                            EasyLoading.dismiss(),
                            GoRouter.of(context).go(
                                '$route/${encodeBookingId(value.chat!.id.toString())}',
                                extra: {
                                  "name":
                                      ' ${snapshot.firstName} ${snapshot.lastName}',
                                  "avatar": snapshot.profilePhoto
                                })
                          });
                    } else {
                      Get.find<AuthController>().redirectAfterLogin = route;
                      Get.find<AuthController>().Uid = snapshot.id;

                      GoRouter.of(context).go(
                        '/${AppRoutes.loginScreen}',
                      );
                    }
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

  showImages(context, currentIndex) {
    PageController pageController = PageController(initialPage: currentIndex!);
    final yourScrollController = ScrollController();
    PhotographerController photographerController = Get.find();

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
                            child:
                                StatefulBuilder(builder: (context, setState) {
                              return Container(
                                height:
                                    MediaQuery.of(context).size.height * 0.8,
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
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.8,
                                      width: MediaQuery.of(context).size.width *
                                          0.8,
                                      color: Colors.black.withOpacity(0.8),
                                      padding: const EdgeInsets.only(
                                          bottom: 10,
                                          top:
                                              40), // Adjust for preview at the bottom
                                      child: PageView.builder(
                                        controller: pageController,
                                        itemCount: photographerController
                                            .photographerProfile
                                            .value
                                            .portfolioImages!
                                            .length,
                                        onPageChanged: (index) {
                                          setState(() {
                                            currentIndex = index;
                                          });
                                        },
                                        itemBuilder: (context, index) {
                                          return PhotoView(
                                            imageProvider:
                                                CachedNetworkImageProvider(
                                                    photographerController
                                                        .photographerProfile
                                                        .value
                                                        .portfolioImages![
                                                            currentIndex]
                                                        .file!),
                                            minScale: PhotoViewComputedScale
                                                    .contained *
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
                                          color: photographerController
                                                          .photographerProfile
                                                          .value
                                                          .portfolioImages!
                                                          .length -
                                                      1 ==
                                                  currentIndex
                                              ? ColorConsts.kBodyTextColor
                                              : Colors.white),
                                      onPressed: () {
                                        if (currentIndex <
                                            photographerController
                                                    .photographerProfile
                                                    .value
                                                    .portfolioImages!
                                                    .length -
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
}
