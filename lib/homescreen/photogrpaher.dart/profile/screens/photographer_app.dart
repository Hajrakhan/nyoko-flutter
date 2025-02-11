import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/widgets/loading-app.dart';
import 'package:nyoko/homescreen/widgets/slider.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewSection-app.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:shimmer/shimmer.dart';
import '../../../../../Utils/consts/color_consts.dart';

class PhotographerScreenApp extends StatelessWidget {
  final int id;
  int? chatId;
  int? bookingId;
  final TextEditingController _detailsController = TextEditingController();
  PhotographerController photographerController =
      Get.put(PhotographerController());
  PhotographerScreenApp(
      {Key? key, required this.chatId, required this.id, this.bookingId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    PhotographerController profileController =
        Get.put(PhotographerController());
    return FutureBuilder(
        future: profileController.getPhotographerProfileById(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return shimmerEffect(context);
          } else {
            return Obx(() {
              if (profileController.loading.value == true) {
                return shimmerEffect(context);
              } else if (profileController.photographerProfile.value.id ==
                  null) {
                return Scaffold(
                  backgroundColor: ColorConsts.kBackgroundColor,
                  appBar: AppBar(),
                  body: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          AlignmentConstants.getHorizontalPaddingWeb(context),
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
                              style: AppStyles.smallBody(
                                  ColorConsts.kBodyTextColor)),
                        ],
                      ),
                    ),
                  ),
                );
              } else {
                return Scaffold(
                    backgroundColor: ColorConsts.kBackgroundColor,
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      backgroundColor: Colors.transparent,
                      elevation: 20,
                      actions: [
                        if (!profileController.isMe(id) &&
                            Get.find<AuthController>().isLoggedIn.value)
                          IconButton(
                              onPressed: () => {
                                    _showBottomSheet(
                                        profileController
                                            .photographerProfile.value,
                                        context)
                                  },
                              icon: const Icon(Icons.more_vert)),
                      ],
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    body: SingleChildScrollView(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          profileController.loading.value == true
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
                                  portfolio: profileController
                                      .photographerProfile.value),
                          const SizedBox(
                            height: 40,
                          ),
                          Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      AlignmentConstants.horizontalPadding),
                              child: header(
                                  profileController.photographerProfile.value,
                                  context)),
                          profileController.photographerProfile.value.about ==
                                  null
                              ? const SizedBox()
                              : Padding(
                                  padding: const EdgeInsets.only(
                                      left:
                                          AlignmentConstants.horizontalPadding,
                                      right:
                                          AlignmentConstants.horizontalPadding,
                                      top: 20),
                                  child: ProfileWidgets.about(profileController
                                      .photographerProfile.value.about!)),
                          const SizedBox(height: 20),
                          if (profileController
                                      .photographerProfile.value.dataVerified ==
                                  true &&
                              profileController.photographerProfile.value
                                  .bookingItems!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AlignmentConstants
                                            .horizontalPadding),
                                    child: requestABooking(
                                        profileController
                                            .photographerProfile.value,
                                        context)),
                                const SizedBox(height: 20),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          AlignmentConstants.horizontalPadding),
                                  child: ProfileHeading.app('Packages'),
                                ),
                                profileController.photographerProfile.value
                                        .bookingItems!.isNotEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: AlignmentConstants
                                                    .horizontalPadding -
                                                5),
                                        child: PackagesSlider(
                                          photoshootDetailId: bookingId,
                                          chatId: chatId!,
                                          photographerFullProfile:
                                              profileController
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
                          Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      AlignmentConstants.horizontalPadding),
                              child: ReviewSectionWidget(
                                  photographerProfile: profileController
                                      .photographerProfile.value)),
                          const SizedBox(height: 20),
                          AlignmentConstants().bottomPaddingConst(context)
                        ])));
              }
            });
          }
        });
  }

  Widget header(PhotographerFullProfile profile, context) => Row(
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
                        imageUrl: photographerController.profilePhoto!,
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
                  photographerController.fullName,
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.star_outline,
                      size: 16,
                      color: ColorConsts.kPendingButtonColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      photographerController.getRating,
                      style: const TextStyle(
                        fontSize: 15,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      );
  requestABooking(PhotographerFullProfile snapshot, context) =>
      !ProfileController().isMe(id)
          ? Column(
              children: [
                requestABookingButton(snapshot, context),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    final currentPath = GoRouter.of(context)
                        .routerDelegate
                        .currentConfiguration
                        .fullPath
                        .replaceFirst(':photographerId',
                            encodeBookingId(snapshot.id.toString()));
                    String route = '$currentPath/${AppRoutes.sendamessage}';

                    if (Get.find<AuthController>().isLoggedIn.value == true) {
                      ChatControllerGetx chatControllerGetx = Get.find();
                      if (chatId != 0) {
                        Navigator.of(context).pop();
                      } else {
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
                      }
                    } else {
                      Get.find<AuthController>().redirectAfterLogin = route;
                      Get.find<AuthController>().Uid = snapshot.id;

                      GoRouter.of(context).go(
                        '/${AppRoutes.loginScreen}',
                      );
                    }
                  },
                  child: RichText(
                    text: const TextSpan(
                      text:
                          'Got an inquiry for the photographer before you book?',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      children: [
                        TextSpan(
                          text: ' Send a message instead.',
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: 'Lato, sans-serif',
                            fontWeight: FontWeight.w600,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextButton(
                onPressed: () {
                  SettingController().switchToEditProfile(context, false);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      ColorConsts.kHeadingsAndLogosColor),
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
                  'Edit Profile',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            );

  requestABookingButton(PhotographerFullProfile snapshot, context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: TextButton(
        onPressed: () {
          var currentPath = GoRouter.of(context)
              .routerDelegate
              .currentConfiguration
              .fullPath
              .replaceFirst(
                  ':photographerId', encodeBookingId(snapshot.id.toString()));

          if (Get.find<AuthController>().isLoggedIn.value) {
            FirebaseAnalytics.instance.logEvent(
                name: 'RequestBooking',
                parameters: {'photographerId': snapshot.id ?? 0});
            Get.delete<CreateBookingController>();
            CreateBookingController createBookingControlelr =
                Get.put(CreateBookingController());
            createBookingControlelr.reset();
            if (chatId != null) {
              currentPath = currentPath.replaceAll(
                  ":chatId", encodeBookingId(chatId.toString()));
              currentPath =
                  currentPath.replaceAll(":id", encodeBookingId(id.toString()));
              print(currentPath);
            }

            GoRouter.of(context).go(
              '$currentPath/${AppRoutes.createBooking}',
            );
          } else {
            GoRouter.of(context).go(
              '$currentPath/${AppRoutes.createBooking}',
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
  }

  _showBottomSheet(snapshot, context12) {
    return showModalBottomSheet(
        context: context12,
        backgroundColor: ColorConsts.kBackgroundColor,
        constraints: const BoxConstraints(),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AlignmentConstants.borderRadius),
          ),
        ),
        builder: (context) {
          return SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: const BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AlignmentConstants.borderRadius),
                    ),
                  ),
                  height: 90,
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          _showBlockBottomSheet(snapshot, context12);
                        },
                        child: Container(
                          height: 45,
                          alignment: Alignment.center,
                          child: const Text(
                            'Block',
                            style: TextStyle(
                                color: Color.fromRGBO(255, 69, 58, 1),
                                fontSize: 14,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const Divider(
                        color: ColorConsts.otherGrey,
                        thickness: 0.2,
                        height: 0,
                        indent: 0,
                      ),
                      InkWell(
                        onTap: () {
                          _showReportBottomSheet(snapshot, context, false);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 45,
                          child: const Text('Report',
                              style: TextStyle(
                                  color: ColorConsts.kCancelButtonColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 15,
                  color: Colors.transparent.withOpacity(0.7),
                ),
                Container(
                  alignment: Alignment.center,
                  height: 45,
                  width: MediaQuery.of(context).size.width * 0.9,
                  decoration: const BoxDecoration(
                    color: ColorConsts.kCardsColor,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AlignmentConstants.borderRadius),
                    ),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: ColorConsts.kTextColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                AlignmentConstants().bottomPaddingConst(context)
              ],
            ),
          );
        });
  }

  _showReportBottomSheet(
      PhotographerFullProfile snapshot, context, bool blockAsWell) {
    return showModalBottomSheet(
        context: context,
        backgroundColor: ColorConsts.kCardsColor,
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(top: 7),
                    width: 40,
                    child:
                        const Divider(thickness: 5, color: ColorConsts.other),
                  ),
                ),
                Container(
                    padding: const EdgeInsets.only(top: 20, bottom: 5),
                    child: const Text(
                      'Why do you want to report this?',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: kFontFamily),
                    )),
                const Text(
                  "Your report is anonymous unless you're reporting an intellectual property infringement. If someone is in immediate danger, call the local emergency service—don't wait.",
                  style: TextStyle(
                      fontSize: 12,
                      color: ColorConsts.kBodyTextColor,
                      fontFamily: kFontFamily),
                ),
                const SizedBox(
                  height: 15,
                ),
                FutureBuilder(
                    future: UserData().getTemplates(),
                    builder: ((context, snapshot1) {
                      if (snapshot1.connectionState ==
                          ConnectionState.waiting) {
                        return Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, i) {
                              return Column(
                                children: [
                                  Shimmer.fromColors(
                                      baseColor: Colors.black,
                                      highlightColor: Colors.grey,
                                      child: Column(
                                        children: [
                                          divider(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10),
                                            child: const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(""),
                                                Icon(Icons.chevron_right,
                                                    color: ColorConsts
                                                        .kBodyTextColor)
                                              ],
                                            ),
                                          ),
                                          divider(),
                                        ],
                                      ))
                                ],
                              );
                            },
                            itemCount: 4,
                          ),
                        );
                      } else {
                        return Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, i) {
                              return Column(
                                children: [
                                  divider(),
                                  showOption(snapshot1.data![i], snapshot,
                                      context, blockAsWell),
                                  divider(),
                                ],
                              );
                            },
                            itemCount: snapshot1.data!.length,
                          ),
                        );
                      }
                    })),
                AlignmentConstants().bottomPaddingConst(context)
              ],
            ),
          );
        });
  }

  Widget divider() {
    return const Divider(
      color: ColorConsts.otherGrey,
      thickness: 0.2,
      height: 0,
      indent: 0,
    );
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

  _showReportSuccessBottomSheet(
      PhotographerFullProfile snapshot, String s1, String s2, context) {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        constraints: const BoxConstraints(),
        backgroundColor: ColorConsts.kCardsColor,
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(20),
              ),
            ),
            height: MediaQuery.of(context).size.height * 0.5,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.only(top: 7),
                  width: 40,
                  child: const Divider(thickness: 5, color: ColorConsts.other),
                ),
                const SizedBox(
                  height: 40,
                ),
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
                AlignmentConstants().bottomPaddingConst(context)
              ],
            ),
          );
        });
  }

  _showBlockBottomSheet(PhotographerFullProfile snapshot, context1) {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context1,
        backgroundColor: ColorConsts.kCardsColor,
        constraints: const BoxConstraints(),
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            width: MediaQuery.of(context).size.width,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.only(top: 7),
                    width: 40,
                    child:
                        const Divider(thickness: 5, color: ColorConsts.other),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  if (snapshot.profilePhoto == null)
                    defaultUserIcon(size: 90, square: true)
                  else
                    ClipOval(
                      child: imageLoader(
                        snapshot.profilePhoto ??
                            'https://via.placeholder.com/150',
                        height: 90,
                        width: 90,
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
                  const SizedBox(
                    height: 15,
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 15, bottom: 15),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.block,
                          color: ColorConsts.kBodyTextColor,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Text(
                            "They won't be able to message you or find your profile or your content on Nyoko.",
                            maxLines: 3,
                            overflow: TextOverflow
                                .ellipsis, // Or TextOverflow.fade, or TextOverflow.clip
                            style: TextStyle(
                              fontSize: 14,
                              color: ColorConsts.kTextColor,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 15, bottom: 15),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.notifications_off,
                          color: ColorConsts.kBodyTextColor,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Text(
                            "They won't be notified that you blocked them.",
                            maxLines: 2,
                            overflow: TextOverflow
                                .ellipsis, // Or TextOverflow.fade, or TextOverflow.clip
                            style: TextStyle(
                              fontSize: 14,
                              color: ColorConsts.kTextColor,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 15, bottom: 15),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.settings,
                          color: ColorConsts.kBodyTextColor,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Text(
                            "You can unblock them any time in settings.",
                            maxLines: 2,
                            overflow: TextOverflow
                                .ellipsis, // Or TextOverflow.fade, or TextOverflow.clip
                            style: TextStyle(
                              fontSize: 14,
                              color: ColorConsts.kTextColor,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: TextButton(
                      onPressed: () async {
                        EasyLoading.show(status: 'Blocking');

                        int status = await UserData().blockUser(snapshot.id!);
                        EasyLoading.dismiss();
                        if (status == 201) {
                          //   .then((v) {

                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          showSnackBar(
                              SuccessMessage.userBlocked, true, context1);
                          await Future.delayed(Duration(seconds: 1));

                          BottombarController bottombarController = Get.find();
                          bottombarController.onUpdated(0);
                          if (AuthController().isVerifiedPhotographer) {
                            GoRouter.of(context1)
                                .go('/${AppRoutes.dashbaordScreen}');
                          } else {
                            GoRouter.of(context1)
                                .go('/${AppRoutes.homeScreen}');
                          }
                          //
                        } else {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          showSnackBar(
                              SystemErrorMessages.userWithActiveBookingBlocked,
                              false,
                              context);
                        }
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                            ColorConsts.kHeadingsAndLogosColor),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        padding: WidgetStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 25),
                        ),
                      ),
                      child: const Text(
                        'Block',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  InkWell(
                    onTap: () async {
                      Navigator.of(context).pop();
                      _showReportBottomSheet(snapshot, context, true);
                    },
                    child: const Text(
                      'Block and Report',
                      style: TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  const Text(
                    "Your report is anonymous, unless you're reporting an intellectual property infringement.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 12,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  AlignmentConstants().bottomPaddingConst(context)
                ],
              ),
            ),
          );
        });
  }

  _showReportTextBoxBottomSheet(Template template,
      PhotographerFullProfile snapshot, context, bool blockAsWell) {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        constraints: const BoxConstraints(),
        backgroundColor: ColorConsts.kCardsColor,
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20),
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(20),
              ),
            ),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    padding: const EdgeInsets.only(top: 7),
                    width: 40,
                    child:
                        const Divider(thickness: 5, color: ColorConsts.other),
                  ),
                ),
                Container(
                    padding: const EdgeInsets.only(top: 25, bottom: 5),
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
                  title: 'Share additional details',
                  controller: _detailsController,
                  inputType: TextInputType.text,
                  obscureText: false,
                  maxLines: 5,
                  validator: Validators.detailValidation,
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: TextButton(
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
                              if (value == 201) {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                                Get.find<BottombarController>()
                                    .selectedIndex
                                    .value = 0;
                                GoRouter.of(context)
                                    .replace('/${AppRoutes.homeScreen}');

                                showSnackBar(
                                    SuccessMessage.userBlocked, true, context);
                              } else {
                                Navigator.of(context).pop();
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
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                          ColorConsts.kHeadingsAndLogosColor),
                      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 25),
                      ),
                    ),
                    child: const Text(
                      'Report',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                AlignmentConstants().bottomPaddingConst(context)
              ],
            ),
          );
        });
  }
}
