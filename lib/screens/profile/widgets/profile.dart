import 'package:cached_network_image/cached_network_image.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/models/photogapherProfile.dart' as pkg;
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transparent_image/transparent_image.dart';

class ProfileShow extends StatefulWidget {
  final Future<ProfileModel> profile;

  const ProfileShow({super.key, required this.profile});

  @override
  State<ProfileShow> createState() => _ProfileShowState();
}

class _ProfileShowState extends State<ProfileShow> {
  int _currentPage = 0;
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: widget.profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            EasyLoading.show(status: 'Loading');
            return SizedBox(
              width: MediaQuery.of(context).size.width * 9,
              height: MediaQuery.of(context).size.height * 0.8,
            );
          } else {
            EasyLoading.dismiss();
            return SingleChildScrollView(
                child:
                    Provider.of<ProfileP>(context).isVerifiedPhotographer() ==
                            true
                        ? photographerProfile(snapshot.data)
                        : userProfile(snapshot.data));
          }
        });
  }

  Widget photographerProfile(ProfileModel? profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 20,
        ),
        Consumer<Portfolio_P>(builder: (context, Portfolio_P value, child) {
          return value.getPortfolio.isNotEmpty
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 310,
                      child: PageView.builder(
                        itemCount: value.getPortfolio.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index - 1;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7.0),
                            ),
                            child: FadeInImage.memoryNetwork(
                              placeholder: kTransparentImage,
                              image: value.getPortfolio[_currentPage].file,
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      left: 0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          size: 18,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        onPressed: () {
                          if (_currentPage > 0) {
                            setState(() {
                              _currentPage--;
                            });
                          }
                        },
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        onPressed: () {
                          if (_currentPage < value.getPortfolio.length - 1) {
                            setState(() {
                              _currentPage++;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                )
              : Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        profile!.coverImage == ""
                            ? 'https://via.placeholder.com/150'
                            : '${profile!.coverImage}',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
        }),
        //row  with profile picture and name
        const SizedBox(height: 30),
        FutureBuilder<pkg.PhotographerFullProfile>(
            future: Provider.of<SearchP>(context, listen: false)
                .getPhotographerProfile(profile!.id ?? 0),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                EasyLoading.show(status: 'Loading');
                return SizedBox();
              } else if (snapshot.hasData) {
                EasyLoading.dismiss();
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      profileWidget(
                        rating: snapshot.data!.totalRating.toString(),
                        totalReviews: snapshot.data!.totalReviews,
                        imageUrl: profile.profileImage!,
                        name: '${profile.firstName} ${profile!.lastName}',
                        location: profile.homeLocation,
                        id: profile.id!,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      about(profile!.about),
                      const SizedBox(
                        height: 30,
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //if you are a photographer
                          Column(
                            children: [
                              Provider.of<ProfileP>(context)
                                      .isVerifiedPhotographer()
                                  ? Text(
                                      'Packages'.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: ColorConsts.kBodyTextColor,
                                        fontFamily: kFontFamily,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    )
                                  : const SizedBox(),
                              const SizedBox(
                                height: 10,
                              ),
                              snapshot.data!.bookingItems!.isNotEmpty
                                  ? packagesSlider(
                                      context, snapshot.data!.bookingItems!)
                                  : const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text("You don't have any packages.",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color:
                                                    ColorConsts.kBodyTextColor,
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.w400,
                                                fontSize: 12)),
                                      ],
                                    ),
                              reviewHeading(),
                              ratingWidget(
                                  rating: snapshot.data!.totalRating.toString(),
                                  totalReviews: snapshot.data!.totalReviews),
                              const SizedBox(
                                height: 20,
                              ),
                              reviewSection(snapshot.data!, true),
                              const SizedBox(
                                height: 20,
                              )
                            ],
                          )
                        ],
                      )
                    ]);
              } else if (snapshot.hasError) {
                return Text("${snapshot.error}");
              } else {
                return SizedBox();
              }
            }),
      ],
    );
  }

  Widget userProfile(profile) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            height: 200,
            padding: const EdgeInsets.only(top: 20, bottom: 20),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              child: FadeInImage.memoryNetwork(
                placeholder: kTransparentImage,
                image: profile!.coverImage == ""
                    ? 'https://via.placeholder.com/150'
                    : profile!.coverImage!,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        FutureBuilder<pkg.PhotographerFullProfile>(
            future: Provider.of<SearchP>(context, listen: false)
                .getPhotographerProfile(profile!.id ?? 0),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                EasyLoading.show(status: 'Loading');
                return SizedBox();
              } else if (snapshot.hasData) {
                EasyLoading.dismiss();
                return Column(
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      profileWidget(
                          rating: snapshot.data!.totalRatingAsUser.toString(),
                          totalReviews: snapshot.data!.totalReviewsAsUser,
                          location: profile!.homeLocation,
                          imageUrl: profile!.profileImage,
                          name: '${profile!.firstName} ${profile!.lastName}',
                          id: profile!.id),
                      const SizedBox(
                        height: 20,
                      ),
                      about(profile!.about),
                      reviewHeading(),
                      ratingWidget(
                          rating: snapshot.data!.totalRatingAsUser.toString(),
                          totalReviews: snapshot.data!.totalReviewsAsUser),
                      const SizedBox(
                        height: 20,
                      ),
                      reviewSection(snapshot.data!, false),
                      const SizedBox(
                        height: 20,
                      ),
                    ]);
              } else if (snapshot.hasError) {
                return Text("${snapshot.error}");
              } else {
                return SizedBox();
              }
            }),
      ],
    );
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
                        return reviewCard(photographerProfile.reviews![i]);
                      }
                    })
                : const Center(
                    child: Text(
                      "You don't have any reviews at the moment",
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
                            photographerProfile.reviewsAsUser![i]);
                      }
                    })
                : const Center(
                    child: Text(
                      "You don't have any reviews at the moment",
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorConsts.kBodyTextColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  )
          ]),
    );
  }

  Widget about(String? about) {
    return about == ''
        ? SizedBox()
        : Column(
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
              const SizedBox(
                height: 10,
              ),
              Text(
                about!,
                style: const TextStyle(
                  fontSize: 16,
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          );
  }

  Widget profileWidget(
      {String? imageUrl,
      String? name,
      String? location,
      int? id,
      int? totalReviews,
      String? rating}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
          ),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: FadeInImage.memoryNetwork(
                placeholder: kTransparentImage,
                image: imageUrl == ''
                    ? 'https://via.placeholder.com/150'
                    : imageUrl!,
                fit: BoxFit.cover,
              )),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name!.capitalize(),
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 22,
                  fontFamily: kFontFamily,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(width: 5),
                  SizedBox(
                    width: 180,
                    child: Text(
                      location!,
                      overflow: TextOverflow.ellipsis,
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
              ratingWidget(rating: rating, totalReviews: totalReviews)
            ],
          ),
        ),
      ],
    );
  }

  Widget ratingWidget({int? totalReviews, String? rating}) {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          size: 16,
          color: ColorConsts.kPendingButtonColor,
        ),
        const SizedBox(width: 5),
        Text(
          '$rating ($totalReviews)',
          style: const TextStyle(
            fontSize: 12,
            fontFamily: kFontFamily,
            color: ColorConsts.kHeadingsAndLogosColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget reviewHeading() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Text(
          'Reviews'.toUpperCase(),
          style: const TextStyle(
            fontSize: 16,
            color: ColorConsts.kBodyTextColor,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
