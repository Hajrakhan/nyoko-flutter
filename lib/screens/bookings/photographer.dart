import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/details.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/chat/messaging.dart';
import 'package:nyoko/screens/profile/profile.dart';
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
  DateTime? selectedsDate;
  DateTime? selectedeDate;
  String? location;
  List<int>? packagesonSearch;
  PhotographerProfile({
    Key? key,
    required this.id,
    this.location,
    this.packagesonSearch,
    this.selectedsDate,
    this.selectedeDate,
  }) : super(key: key);

  @override
  State<PhotographerProfile> createState() => _PhotographerProfileState();
}

class _PhotographerProfileState extends State<PhotographerProfile> {
  DateTime startDateTime = DateTime.now();
  DateTime endDateTime = DateTime.now().add(const Duration(hours: 1));
  Future<PhotographerFullProfile> photographerFUllProfile =
      Future.value(PhotographerFullProfile());

  // ignore: prefer_typing_uninitialized_variables

  var time = '12:00';
  //only date
  var date = DateTime.now().toString().substring(0, 10);
  String reviewdata = '0.0 (0 reviews)';

  @override
  void initState() {
    if (widget.selectedsDate != null) {
      startDateTime = widget.selectedsDate!;
    }
    if (widget.selectedeDate != null) {
      endDateTime = widget.selectedeDate!;
    }
    super.initState();
    photographerFUllProfile = Provider.of<SearchP>(context, listen: false)
        .getPhotographerProfile(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 20,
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
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 23),
              child: imageSliderPP(widget.id, context, photographerFUllProfile),
            ),
            const SizedBox(height: 40),
            //row  with profile picture and name
            FutureBuilder(
                future: photographerFUllProfile,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(width: 20),
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(
                                '${snapshot.data?.profilePhoto}',
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Flexible(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${snapshot.data?.firstName} ${snapshot.data?.lastName}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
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
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_outline,
                                    size: 16,
                                    color: ColorConsts.kPendingButtonColor,
                                  ),
                                  const SizedBox(width: 5),
                                  FutureBuilder(
                                    future: photographerFUllProfile,
                                    builder: (context, snapshot) {
                                      reviewdata =
                                          '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})';

                                      if (snapshot.hasData) {
                                        return Text(
                                          '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        );
                                      } else {
                                        return const Text(
                                          '0.0 (0 reviews)',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: ColorConsts.kBodyTextColor,
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey,
                        highlightColor: Colors.white,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(width: 20),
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
                    );
                  }
                }),

            const SizedBox(height: 20),
            //about heading all Caps with kBoddyTextColor font size of 16
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'About'.toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FutureBuilder(
                  future: photographerFUllProfile,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return ReadMoreText(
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
                      );
                    } else {
                      return Shimmer.fromColors(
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
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              height: 15,
                              color: ColorConsts.kCardsColor,
                            ),
                          ],
                        ),
                      );
                    }
                  }),
            ),
            const SizedBox(height: 20),
            if (!Provider.of<ProfileP>(context, listen: false).isMe(widget.id))
              Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextButton(
                  onPressed: () {
                    // PersistentNavBarNavigator.pushNewScreen(
                    //   context,
                    //   screen: BookingDetailScreen(
                    //     id: widget.id,
                    //     packagesonSearch: widget.packagesonSearch,
                    //     startDateTime: widget.selectedsDate ?? startDateTime,
                    //     endDateTime: widget.selectedeDate ?? endDateTime,
                    //     reviewdata: reviewdata,
                    //     photographerFUllProfile: photographerFUllProfile,
                    //   ),
                    //   withNavBar: true,
                    //   pageTransitionAnimation:
                    //       PageTransitionAnimation.cupertino,
                    // )
                    GoRouter.of(context).push(
                      '/${BookingDetailScreen.routeName}',
                      extra: {
                        "id": widget.id,
                        "packagesonSearch": widget.packagesonSearch,
                        "startDateTime": widget.selectedsDate ?? startDateTime,
                        "endDateTime": widget.selectedeDate ?? endDateTime,
                        "reviewdata": reviewdata,
                        "photographerFUllProfile": photographerFUllProfile,
                      },
                    );
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => BookingDetailScreen(
                    //               id: widget.id,
                    //               packagesonSearch: widget.packagesonSearch,
                    //               startDateTime:
                    //                   widget.selectedsDate ?? startDateTime,
                    //               endDateTime:
                    //                   widget.selectedeDate ?? endDateTime,
                    //               reviewdata: reviewdata,
                    //               photographerFUllProfile:
                    //                   photographerFUllProfile,
                    //             )));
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
            if (Provider.of<ProfileP>(context, listen: false).isMe(widget.id))
              Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextButton(
                  onPressed: () {
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: ProfileScreen(),
                      withNavBar: true,
                      pageTransitionAnimation:
                          PageTransitionAnimation.cupertino,
                    );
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
              ),
            const SizedBox(height: 20),
            if (!Provider.of<ProfileP>(context, listen: false).isMe(widget.id))
              //Rich text this "Got an inquiry for the photographer before you book? Send a message instead."
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: InkWell(
                  onTap: () => {
                    EasyLoading.showToast('Creating Chat...'),
                    Provider.of<ChatProvider>(context, listen: false)
                        .createChat(widget.id, 0)
                        .then((value) => {
                              EasyLoading.dismiss(),
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: MessagingScreen(
                                    chatId: value.chat!.id,
                                    id: widget.id,
                                    name:
                                        '${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                                    avatar:
                                        value.chat!.photographerId!.coverPhoto,
                                  ),
                                  withNavBar: false)
                            })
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
              ),
            const SizedBox(height: 44),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Packages'.toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 20),
            //packages
            //tab bar
            FutureBuilder(
              future: photographerFUllProfile,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return packagesSlider(context, snapshot.data!.bookingItems!);
                } else {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey,
                    highlightColor: Colors.white,
                    child: Container(
                      width: double.infinity,
                      height: 20,
                      color: ColorConsts.kCardsColor,
                    ),
                  );
                }
              },
            ),

            const SizedBox(height: 20),
            //heading for reviews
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
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: FutureBuilder(
                future: photographerFUllProfile,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data!.reviews!.isNotEmpty) {
                      return Column(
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
                                '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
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
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: snapshot.data?.reviews!.length,
                            itemBuilder: (context, index) {
                              return index < 3
                                  ? reviewCard(
                                      snapshot.data!.reviews![index],
                                    )
                                  : const SizedBox();
                            },
                          ),
                          snapshot.data!.reviews!.length > 3
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ReviewsScreen(
                                            userId: widget.id.toString(),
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
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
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
                                )
                              : SizedBox()
                        ],
                      );
                    } else {
                      return const Center(
                        child: Text(
                          'This photographer has no reviews yet',
                          style: TextStyle(
                            fontSize: 15,
                            color: ColorConsts.kBodyTextColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }
                  } else {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey,
                      highlightColor: Colors.white,
                      child: Container(
                        width: double.infinity,
                        height: 20,
                        color: ColorConsts.kCardsColor,
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
