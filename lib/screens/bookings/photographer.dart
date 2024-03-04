import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/details.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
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
        child: FutureBuilder(
            future: Provider.of<SearchP>(context, listen: false)
                .getPhotographerProfile(widget.id),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Column(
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
                    const SizedBox(height: 20),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: about(snapshot)),
                    const SizedBox(height: 20),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: requestABooking(snapshot)),
                    const SizedBox(height: 20),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: Text(
                          'Packages'.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 16,
                            color: ColorConsts.kBodyTextColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w400,
                          ),
                        )),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AlignmentConstants.horizontalPadding - 5),
                      child:
                          packagesSlider(context, snapshot.data!.bookingItems!),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AlignmentConstants.horizontalPadding),
                        child: getReviews(snapshot)),
                  ],
                );
              } else {
                return shimmerEffect();
              }
            }),
      ),
    );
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
          SizedBox(
            height: 100,
            width: 100,
            child: CachedNetworkImage(
              imageUrl: '${snapshot.data?.profilePhoto}',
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
                    Text(
                      '${snapshot.data?.totalRating} (${snapshot.data?.totalReviews})',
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
                  GoRouter.of(context).push(
                    '/${BookingDetailScreen.routeName}',
                    extra: {
                      "photographerFUllProfile": Future.value(
                          snapshot.data as PhotographerFullProfile),
                    },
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
                          GoRouter.of(context).push(
                              '/Messages-screen/${widget.id}/${value.chat!.id}',
                              extra: {
                                "name":
                                    ' ${value.chat!.photographerId!.firstName} ${value.chat!.photographerId!.lastName}',
                                "avatar":
                                    value.chat!.photographerId!.profilePhoto
                              })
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
  getReviews(snapshot) {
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
      snapshot.data!.reviews!.isNotEmpty
          ? Column(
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
                        padding: const EdgeInsets.only(top: 0),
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
                      )
                    : SizedBox(),
                SizedBox(
                  height: 40,
                )
              ],
            )
          : const Center(
              child: Text(
                'This photographer has no reviews yet',
                style: TextStyle(
                  fontSize: 15,
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
    ]);
  }
}
