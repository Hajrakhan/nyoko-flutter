import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer_controller.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/bookings/create-booking/create-booking-screen.dart';
import 'package:nyoko/packages/widgets/packageslider.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/widgets/shimmer.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/reviewSection.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';
import '../../../Utils/consts/color_consts.dart';

class PhotographerProfile extends StatelessWidget {
  final int id;
  bool? fromChat;
  final TextEditingController _detailsController = TextEditingController();

  PhotographerProfile({
    Key? key,
    required this.fromChat,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    PhotographerController profileController =
        Get.put(PhotographerController());
    profileController.getPhotographerProfileById(id);
    return Obx(() => profileController.loading.value == true
        ? shimmerEffect(context)
        : Scaffold(
            backgroundColor: ColorConsts.kBackgroundColor,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              elevation: 20,
              actions: [
                if (!profileController.isMe(id))
                  IconButton(
                      onPressed: () => {
                            _showBottomSheet(
                                profileController.photographerProfile.value,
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
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AlignmentConstants.horizontalPadding),
                      child: profileController.loading.value == true
                          ? Shimmer.fromColors(
                              baseColor: Colors.grey,
                              highlightColor: Colors.white,
                              child: Container(
                                height: 330,
                                width: MediaQuery.of(context).size.width * 0.9,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: ColorConsts.kCardsColor,
                                ),
                              ),
                            )
                          : imageSliderPP(id, context,
                              profileController.photographerProfile.value)),
                  const SizedBox(
                    height: 40,
                  ),
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AlignmentConstants.horizontalPadding),
                      child: header(profileController.photographerProfile.value,
                          context)),
                  profileController.photographerProfile.value.about == null
                      ? const SizedBox()
                      : Padding(
                          padding: const EdgeInsets.only(
                              left: AlignmentConstants.horizontalPadding,
                              right: AlignmentConstants.horizontalPadding,
                              top: 20),
                          child: about(
                              profileController.photographerProfile.value)),
                  const SizedBox(height: 20),
                  if (profileController
                          .photographerProfile.value.dataVerified ==
                      true)
                    Column(
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal:
                                    AlignmentConstants.horizontalPadding),
                            child: requestABooking(
                                profileController.photographerProfile.value,
                                context)),
                        const SizedBox(height: 20),
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal:
                                    AlignmentConstants.horizontalPadding),
                            child: Text(
                              'Packages'.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 16,
                                color: ColorConsts.kBodyTextColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w400,
                              ),
                            )),
                        profileController.photographerProfile.value
                                .bookingItems!.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        AlignmentConstants.horizontalPadding -
                                            5),
                                child: PackagesSlider(
                                    bookingItem: profileController
                                        .photographerProfile
                                        .value
                                        .bookingItems!),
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
                          horizontal: AlignmentConstants.horizontalPadding),
                      child: ReviewSectionWidget(
                          photographerProfile:
                              profileController.photographerProfile.value)),
                  const SizedBox(height: 20),
                ]))));
  }

  Widget imageSliderPP(
      int id, BuildContext context, PhotographerFullProfile portfolio) {
    return portfolio.portfolioImages!.isEmpty
        ? Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              image: DecorationImage(
                image: CachedNetworkImageProvider("${portfolio.coverPhoto}"),
                fit: BoxFit.cover,
              ),
            ),
          )
        : CarouselSlider(
            options: CarouselOptions(
              aspectRatio: 16 / 9,
              animateToClosest: false,
              viewportFraction: 1.0,
              autoPlay: true,
              height: 330,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 300),
              autoPlayCurve: Curves.fastOutSlowIn,
              enlargeCenterPage: true,
              scrollDirection: Axis.horizontal,
            ),
            items: portfolio.portfolioImages?.map((i) {
              return Builder(
                builder: (BuildContext context) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 5.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                            barrierColor: Colors.black.withOpacity(0.6),
                            context: context,
                            builder: (context) {
                              int? _currentIndex = portfolio.portfolioImages!
                                  .indexWhere((element) => element.id == i.id);

                              return StatefulBuilder(
                                  builder: (context, setState) {
                                return Stack(
                                  children: [
                                    BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 5.0, sigmaY: 5.0),
                                      child: AlertDialog(
                                        insetPadding: const EdgeInsets.only(
                                            left: 21,
                                            right: 21,
                                            bottom: 120,
                                            top: 10),
                                        contentPadding: const EdgeInsets.all(0),
                                        content: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Positioned(
                                              child: CachedNetworkImage(
                                                imageUrl: portfolio
                                                        ?.portfolioImages![
                                                            _currentIndex!]
                                                        .file ??
                                                    '',
                                                fit: BoxFit.fill,
                                                height: 400,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.95,
                                              ),
                                            ),
                                            Positioned(
                                              left: 0,
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.arrow_back_ios,
                                                  size: 20,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    _currentIndex =
                                                        ((_currentIndex! - 1) %
                                                            (portfolio
                                                                .portfolioImages!
                                                                .length));
                                                  });
                                                },
                                              ),
                                            ),
                                            Positioned(
                                              right: 0,
                                              child: IconButton(
                                                icon: const Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 20,
                                                  color: ColorConsts
                                                      .kHeadingsAndLogosColor,
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    _currentIndex =
                                                        ((_currentIndex! + 1) %
                                                            (portfolio
                                                                .portfolioImages!
                                                                .length));
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              });
                            });
                      },
                      child: CachedNetworkImage(
                        imageUrl: i.file ?? '',
                        useOldImageOnUrlChange: true,
                        fit: BoxFit.fitHeight,
                        placeholder: (context, url) => Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.black,
                            child: Container(
                              height: 300,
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
                        //retry the image loading
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          );
  }

  Widget header(PhotographerFullProfile profile, context) => Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(
                height: 100,
                width: 100,
                child: CachedNetworkImage(
                  imageUrl: profile.profilePhoto == null
                      ? 'https://via.placeholder.com/150'
                      : '${profile.profilePhoto}',
                  imageBuilder: (context, imageProvider) => Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: imageProvider,
                          fit: BoxFit.cover,
                        )),
                  ),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
              SizedBox(height: 10),
              Text(
                profile.dataVerified == true ? 'Photographer' : 'Member',
                style: const TextStyle(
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
                  '${profile.firstName} ${profile.lastName}'.capitalize!,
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
                      ProfileController().isVerifiedPhotographer
                          ? '${profile.totalRatingAsUser} (${profile.totalReviewsAsUser})'
                          : '${profile.totalRating} (${profile.totalReviews})',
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
  Widget about(PhotographerFullProfile snapshot) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About'.toUpperCase(),
            style: const TextStyle(
              fontSize: 16,
              color: ColorConsts.kBodyTextColor,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 5),
          ReadMoreText(
            '${snapshot.about}',
            trimLines: 3,
            colorClickableText: ColorConsts.kHeadingsAndLogosColor,
            lessStyle: const TextStyle(
              fontSize: 15,
              fontFamily: kFontFamily,
              color: ColorConsts.kHeadingsAndLogosColor,
              fontWeight: FontWeight.w400,
            ),
            moreStyle: const TextStyle(
              fontSize: 15,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w600,
            ),
            locale: const Locale('en', 'US'),
            trimMode: TrimMode.Line,
            trimCollapsedText: 'Show more',
            trimExpandedText: 'Show less',
            style: const TextStyle(
              fontSize: 15,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
            ),
          )
        ],
      );
  requestABooking(PhotographerFullProfile snapshot, context) =>
      !Provider.of<ProfileP>(context, listen: false).isMe(id)
          ? Column(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: TextButton(
                    onPressed: () {
                      FirebaseAnalytics.instance.logEvent(
                          name: 'RequestBooking',
                          parameters: {'photographerId': snapshot.id});
                      // Get.delete<PhotoshootController>();
                      PhotoshootController photoshootController = Get.find();
                      photoshootController.error.value = "";
                      photoshootController.isError.value = false;

                      PersistentNavBarNavigator.pushNewScreen(context,
                          screen: CreateBookingScreen(profile: snapshot));
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          ColorConsts.kHeadingsAndLogosColor),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      padding: MaterialStateProperty.all(
                        const EdgeInsets.symmetric(
                            vertical: 13, horizontal: 40),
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
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () => {
                    // EasyLoading.showToast('Creating Chat...'),
                    Provider.of<ChatProvider>(context, listen: false)
                        .createChat(id, 0)
                        .then((value) => {
                              EasyLoading.dismiss(),
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: MessagingScreen(
                                      id: snapshot.id,
                                      chatId: value.chat!.id,
                                      name:
                                          ' ${snapshot.firstName} ${snapshot.lastName}',
                                      avatar: snapshot.profilePhoto))
                              // GoRouter.of(context).push(
                              //     '/Messages-screen/${id}/${value.chat!.id}',
                              //     extra: {
                              //       "name":
                              //           ' ${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                              //       "avatar":
                              //           value.chat!.photographerId!.profilePhoto
                              //     })
                            }),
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
          : Container(
              width: MediaQuery.of(context).size.width,
              child: TextButton(
                onPressed: () {
                  GoRouter.of(context).push('/${AppRoutes.profileScreen}');
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(
                      ColorConsts.kHeadingsAndLogosColor),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  padding: MaterialStateProperty.all(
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
  _showBottomSheet(snapshot, context) {
    return showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        constraints: BoxConstraints(),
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
                          _showBlockBottomSheet(snapshot, context);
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
                )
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
                    padding: EdgeInsets.only(top: 7),
                    width: 40,
                    child: Divider(thickness: 5, color: ColorConsts.other),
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
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              _showReportTextBoxBottomSheet(
                  template, snapshot, context, blockAsWell);
            },
            child: Text(template.title!),
          ),
          Icon(Icons.chevron_right, color: ColorConsts.kBodyTextColor)
        ],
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
        constraints: BoxConstraints(),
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
            height: MediaQuery.of(context).size.height * 0.4,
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
                const SizedBox(
                  height: 40,
                ),
              ],
            ),
          );
        });
  }

  _showBlockBottomSheet(PhotographerFullProfile snapshot, context) {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        backgroundColor: ColorConsts.kCardsColor,
        constraints: BoxConstraints(),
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
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: EdgeInsets.only(top: 7),
                  width: 40,
                  child: Divider(thickness: 5, color: ColorConsts.other),
                ),
                const SizedBox(
                  height: 20,
                ),
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: '${snapshot.profilePhoto}',
                    imageBuilder: (context, imageProvider) => Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          )),
                    ),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                    fit: BoxFit.cover,
                    width: 90,
                    height: 90,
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
                      await UserData().blockUser(snapshot.id!).then((value) {
                        if (value == 201) {
                          HomeController homeController = Get.find();
                          ChatControllerGetx chatControllerGetx = Get.find();
                          BottombarController bottombarController = Get.find();
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          if (fromChat! == true) {
                            Navigator.of(context).pop();
                          }
                          chatControllerGetx.pagingController.value.refresh();
                          homeController.pagingController.value.refresh();
                          bottombarController.onUpdated(0);

                          // PersistentNavBarNavigator.pushNewScreen(context,
                          //     screen: HomeScreen());
                          showSnackBar(
                              "The user has been blocked.", true, context);
                        } else {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          showSnackBar(
                              "You can't block a user with active bookings. Please resolve your bookings before blocking them.",
                              false,
                              context);
                        }
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          ColorConsts.kHeadingsAndLogosColor),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      padding: MaterialStateProperty.all(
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
                    'Block and report',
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
                )
              ],
            ),
          );
        });
  }

  showSnackBar(text, bool success, context) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          text,
          style: const TextStyle(
            fontFamily: 'lato',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 238, 238, 238),
          ),
        ),
        backgroundColor: success == true
            ? ColorConsts.kAcceptButtonColor
            : const Color.fromARGB(255, 255, 69, 58),
        dismissDirection: DismissDirection.up,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 70,
            left: 10,
            right: 10),
      ));

  _showReportTextBoxBottomSheet(Template template,
      PhotographerFullProfile snapshot, context, bool blockAsWell) {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        constraints: BoxConstraints(),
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
                SettingsReusedWidgets.inputFeildCommon(
                    hintText: 'Share additional details',
                    controller: _detailsController,
                    inputType: TextInputType.text,
                    obscureText: false,
                    maxLines: 5,
                    validator: Validators.detailValidation,
                    borderColor: ColorConsts.darkGrey),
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
                              ChatControllerGetx chatControllerGetx =
                                  Get.find();
                              if (value == 201) {
                                HomeController homeController = Get.find();
                                ChatControllerGetx chatControllerGetx =
                                    Get.find();
                                BottombarController bottombarController =
                                    Get.find();
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                                if (fromChat! == true) {
                                  Navigator.of(context).pop();
                                }
                                chatControllerGetx.pagingController.value
                                    .refresh();
                                homeController.pagingController.value.refresh();
                                bottombarController.onUpdated(0);

                                // PersistentNavBarNavigator.pushNewScreen(context,
                                //     screen: HomeScreen());
                                showSnackBar("The user has been blocked.", true,
                                    context);
                              } else {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                                showSnackBar(
                                    "You can't block a user with active bookings. Please resolve your bookings before blocking them.",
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
                      backgroundColor: MaterialStateProperty.all(
                          ColorConsts.kHeadingsAndLogosColor),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      padding: MaterialStateProperty.all(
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
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          );
        });
  }
}
