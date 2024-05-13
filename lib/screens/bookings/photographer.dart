import 'package:cached_network_image/cached_network_image.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/template.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/bookings/details.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/profile/widgets/reviewSection.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';

import '../../Utils/consts/color_consts.dart';

// ignore: must_be_immutable
class PhotographerProfile extends StatefulWidget {
  static const routeName = 'photographer-profile/:id';
  final int id;
  String? location;
  List<int>? packagesonSearch;
  PhotographerProfile({
    Key? key,
    required this.id,
    this.packagesonSearch,
  }) : super(key: key);

  @override
  State<PhotographerProfile> createState() => _PhotographerProfileState();
}

class _PhotographerProfileState extends State<PhotographerProfile> {
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now().add(const Duration(hours: 1));
  final TextEditingController _detailsController = TextEditingController();

  var time = '12:00';
  //only date
  var date = DateTime.now().toString().substring(0, 10);
  String reviewdata = '0.0 (0 reviews)';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: Provider.of<SearchP>(context, listen: false)
            .getPhotographerProfile(widget.id),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Scaffold(
              backgroundColor: ColorConsts.kBackgroundColor,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                elevation: 20,
                actions: [
                  if (!Provider.of<ProfileP>(context, listen: false)
                      .isMe(widget.id))
                    IconButton(
                        onPressed: () => {_showBottomSheet(snapshot.data)},
                        icon: Icon(Icons.more_vert)),
                ],
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  onPressed: () {
                    // add your back button logic here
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
                      child: imageSliderPP(widget.id, context, snapshot.data!),
                    ),
                    const SizedBox(
                      height: 40,
                    ),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: header(snapshot)),
                    snapshot.data!.about == null
                        ? SizedBox()
                        : Padding(
                            padding: const EdgeInsets.only(
                                left: AlignmentConstants.horizontalPadding,
                                right: AlignmentConstants.horizontalPadding,
                                top: 20),
                            child: about(snapshot)),
                    const SizedBox(height: 20),
                    if (snapshot.data!.dataVerified == true)
                      Column(
                        children: [
                          Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      AlignmentConstants.horizontalPadding),
                              child: requestABooking(snapshot)),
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
                          snapshot.data!.bookingItems!.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          AlignmentConstants.horizontalPadding -
                                              5),
                                  child: PackagesSlider(
                                      bookingItem:
                                          snapshot.data!.bookingItems!),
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
                          photographerProfile: snapshot.data,
                        )),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          } else {
            return Scaffold(
                appBar: AppBar(),
                body: SingleChildScrollView(child: shimmerEffect()));
          }
        });
  }

  Widget shimmerEffect() => Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            Shimmer.fromColors(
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
            ),
            SizedBox(
              height: 20,
            ),
            Shimmer.fromColors(
              baseColor: Colors.grey,
              highlightColor: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: ColorConsts.kCardsColor,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 200,
                        height: 20,
                        color: ColorConsts.kCardsColor,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 200,
                        height: 14,
                        color: ColorConsts.kCardsColor,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: 200,
                        height: 14,
                        color: ColorConsts.kCardsColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Shimmer.fromColors(
              baseColor: Colors.grey,
              highlightColor: Colors.white,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 15,
                    color: ColorConsts.kCardsColor,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 15,
                    color: ColorConsts.kCardsColor,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Shimmer.fromColors(
              baseColor: Colors.grey,
              highlightColor: Colors.white,
              child: Container(
                width: double.infinity,
                height: 20,
                color: ColorConsts.kCardsColor,
              ),
            )
          ],
        ),
      );

  Widget header(snapshot) => Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Column(
            children: [
              SizedBox(
                height: 100,
                width: 100,
                child: CachedNetworkImage(
                  imageUrl: snapshot.data?.profilePhoto == null
                      ? 'https://via.placeholder.com/150'
                      : '${snapshot.data?.profilePhoto}',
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
                snapshot.data!.dataVerified ? 'Photographer' : 'Member',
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
                  '${snapshot.data?.firstName} ${snapshot.data?.lastName}'
                      .capitalize!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                snapshot.data?.homeLocation == "" ||
                        snapshot.data?.homeLocation == null
                    ? SizedBox()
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
                                '${snapshot.data?.homeLocation}',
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
                      Provider.of<ProfileP>(context).isPhotographer()
                          ? '${snapshot.data.totalRatingAsUser} (${snapshot.data.totalReviewsAsUser})'
                          : '${snapshot.data.totalRating} (${snapshot.data.totalReviews})',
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
  Widget about(snapshot) => Column(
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
            '${snapshot.data?.about}',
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
  requestABooking(snapshot) => !Provider.of<ProfileP>(context, listen: false)
          .isMe(widget.id)
      ? Column(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: TextButton(
                onPressed: () {
                  PersistentNavBarNavigator.pushNewScreen(context,
                      screen: BookingDetailScreen(
                          photographerFUllProfile: Future.value(
                              snapshot.data as PhotographerFullProfile)));
                  // GoRouter.of(context).push(
                  //   '/${BookingDetailScreen.routeName}',
                  //   extra: {
                  //     "photographerFUllProfile": Future.value(
                  //         snapshot.data as PhotographerFullProfile),
                  //   },
                  // );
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
                EasyLoading.showToast('Creating Chat...'),
                Provider.of<ChatProvider>(context, listen: false)
                    .createChat(widget.id, 0)
                    .then((value) => {
                          EasyLoading.dismiss(),
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: MessageScreen(
                                  args: {
                                "name":
                                    ' ${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                                "avatar":
                                    value.chat!.photographerId!.profilePhoto
                              } as ScreenArguments))
                          // GoRouter.of(context).push(
                          //     '/Messages-screen/${widget.id}/${value.chat!.id}',
                          //     extra: {
                          //       "name":
                          //           ' ${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                          //       "avatar":
                          //           value.chat!.photographerId!.profilePhoto
                          //     })
                        })
              },
              child: RichText(
                text: const TextSpan(
                  text: 'Got an inquiry for the photographer before you book?',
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
              GoRouter.of(context).push('/${ProfileScreen.routeName}');
            },
            style: ButtonStyle(
              backgroundColor:
                  MaterialStateProperty.all(ColorConsts.kHeadingsAndLogosColor),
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
  getReviews(PhotographerFullProfile snapshot) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Reviews'.toUpperCase(),
          style: const TextStyle(
            fontSize: 16,
            color: ColorConsts.kBodyTextColor,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      const SizedBox(height: 15),
      Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 16,
                color: ColorConsts.kPendingButtonColor,
              ),
              const SizedBox(width: 5),
              Text(
                Provider.of<ProfileP>(context).isPhotographer()
                    ? '${snapshot.totalRatingAsUser} (${snapshot.totalReviewsAsUser})'
                    : '${snapshot.totalRating} (${snapshot.totalReviews})',
                style: const TextStyle(
                  fontSize: 12,
                  fontFamily: kFontFamily,
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          reviewSection(snapshot,
              !Provider.of<ProfileP>(context).isVerifiedPhotographer()),
          SizedBox(
            height: 40,
          )
        ],
      )
    ]);
  }

  Widget reviewSection(
      PhotographerFullProfile photographerProfile, bool isPhotographer) {
    return Container(
      height: 470,
      child: ContainedTabBarView(
          tabs: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.42,
              child: const Tab(
                text: 'As a photographer',
              ),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.46,
              child: const Tab(
                text: 'As a user',
              ),
            ),
          ],
          tabBarProperties: tabBarProperties,
          views: [
            photographerProfile.reviews!.isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true,
                    scrollDirection: Axis.vertical,
                    itemCount: photographerProfile.reviews!.length > 3
                        ? (3 + 1)
                        : photographerProfile.reviews!.length,
                    itemBuilder: (context, i) {
                      if (photographerProfile.reviews!.length > 3 && i == 3) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewsScreen(
                                      rating: isPhotographer
                                          ? photographerProfile.totalRating
                                          : photographerProfile
                                              .totalRatingAsUser,
                                      totalReviews: isPhotographer
                                          ? photographerProfile.totalReviews
                                          : photographerProfile
                                              .totalReviewsAsUser,
                                      userId:
                                          photographerProfile!.id!.toString()),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  width: 1,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  'Show all reviews',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: ColorConsts.kTextColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      } else {
                        return reviewCard(
                            photographerProfile.reviews![i], true);
                      }
                    })
                : const Center(
                    child: Text(
                      "User doesn't have any reviews at the moment",
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
            photographerProfile.reviewsAsUser!.isNotEmpty
                ? ListView.builder(
                    itemCount: photographerProfile.reviewsAsUser!.length > 3
                        ? (3 + 1)
                        : photographerProfile.reviewsAsUser!.length,
                    itemBuilder: (context, i) {
                      if (photographerProfile.reviewsAsUser!.length > 3 &&
                          i == 3) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ReviewsScreen(
                                    userId: photographerProfile!.id!.toString(),
                                    rating: isPhotographer
                                        ? photographerProfile.totalRating
                                        : photographerProfile.totalRatingAsUser,
                                    totalReviews: isPhotographer
                                        ? photographerProfile.totalReviews
                                        : photographerProfile
                                            .totalReviewsAsUser,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  width: 1,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  'Show all reviews',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: ColorConsts.kTextColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      } else {
                        return reviewCard(
                            photographerProfile.reviewsAsUser![i], false);
                      }
                    })
                : const Center(
                    child: Text(
                      "User doesn't have any reviews at the moment",
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
          ]),
    );
  }

  _showBottomSheet(snapshot) {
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
                          _showBlockBottomSheet(snapshot);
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
                          _showReportBottomSheet(snapshot);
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

  _showReportBottomSheet(PhotographerFullProfile snapshot) {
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
                                  showOption(snapshot1.data![i], snapshot),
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

  Widget showOption(Template template, snapshot) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              _showReportTextBoxBottomSheet(template, snapshot);
            },
            child: Text(template.title!),
          ),
          Icon(Icons.chevron_right, color: ColorConsts.kBodyTextColor)
        ],
      ),
    );
  }

  _showReportSuccessBottomSheet(
      PhotographerFullProfile snapshot, String s1, String s2) {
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

  _showBlockBottomSheet(PhotographerFullProfile snapshot) {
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
                  padding: const EdgeInsets.only(top: 7),
                  width: 40,
                  child: const Divider(thickness: 5, color: ColorConsts.other),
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
                    width: 80,
                    height: 80,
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
                  height: 14,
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
                  padding: const EdgeInsets.only(top: 14, bottom: 14),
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
                  padding: const EdgeInsets.only(top: 14, bottom: 14),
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
                  height: 14,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: TextButton(
                    onPressed: () async {
                      await UserData().blockUser(snapshot.id!).then((value) {
                        if (value == 201) {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          GoRouter.of(context).replace('/bottombarnew/0');
                          showSnackBar("The user has been blocked.", true);
                        } else {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          showSnackBar(
                              "You can't block a user with active bookings. Please resolve your bookings before blocking them.",
                              false);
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
                  height: 14,
                ),
                InkWell(
                  onTap: () async {
                    await UserData().blockUser(snapshot.id!).then((value) {
                      if (value == 201) {
                        Navigator.of(context).pop();
                        _showReportBottomSheet(snapshot);
                      } else {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                        showSnackBar(
                            "You can't block a user with active bookings. Please resolve your bookings before blocking them.",
                            false);
                      }
                    });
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
                  height: 14,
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

  showSnackBar(text, bool success) =>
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

  _showReportTextBoxBottomSheet(
    Template template,
    PhotographerFullProfile snapshot,
  ) {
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
                inputFeildCommon(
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
                          .then((value) {
                        if (value == 201) {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();

                          _showReportSuccessBottomSheet(
                            snapshot,
                            'Thanks for letting us know',
                            'Your feedback is important in helping us keep the Nyoko community safe.',
                          );
                        } else {
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();

                          showSnackBar("You can't report this user", false);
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
