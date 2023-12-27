import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/Shimmer/package_card.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart' as pkg;
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/packageslider.dart';
import 'package:nyoko/screens/profile/widgets/discription.dart';
import 'package:nyoko/screens/profile/widgets/heading.dart';
import 'package:nyoko/screens/profile/widgets/images_handle.dart';
import 'package:nyoko/screens/profile/widgets/name.dart';
import 'package:nyoko/screens/profile/widgets/subtitle.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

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
    return SingleChildScrollView(
        child: FutureBuilder<ProfileModel>(
            future: widget.profile,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                EasyLoading.show(status: 'Loading');
                return SizedBox();
              } else if (snapshot.hasData) {
                EasyLoading.dismiss();
                Future<pkg.PhotographerFullProfile> photographerFullProfile =
                    Provider.of<SearchP>(context, listen: false)
                        .getPhotographerProfile(snapshot.data?.id ?? 0);
                int userId = snapshot.data!.id ?? 0;
                String profileUrl =
                    "https://www.nyoko.com/${snapshot.data!.username}";
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 20,
                    ),
                    if (Provider.of<ProfileP>(context).isVerifiedPhotographer())
                      Consumer<Portfolio_P>(
                          builder: (context, Portfolio_P value, child) {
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
                                            borderRadius:
                                                BorderRadius.circular(7.0),
                                            image: DecorationImage(
                                              image: CachedNetworkImageProvider(
                                                  // imageUrls![index]!,
                                                  value
                                                      .getPortfolio[
                                                          _currentPage]
                                                      .file),
                                              fit: BoxFit.cover,
                                            ),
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
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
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
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                      ),
                                      onPressed: () {
                                        if (_currentPage <
                                            value.getPortfolio.length - 1) {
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
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                  image: DecorationImage(
                                    image: CachedNetworkImageProvider(
                                      '${snapshot.data?.coverImage}',
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                      }),

                    //row  with profile picture and name
                    const SizedBox(height: 10),
                    if (!Provider.of<ProfileP>(context)
                        .isVerifiedPhotographer())
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(
                              '${snapshot.data?.coverImage}',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            image: DecorationImage(
                              image: CachedNetworkImageProvider(
                                '${snapshot.data?.profileImage}',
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
                                '${snapshot.data?.firstName} ${snapshot.data?.lastName}'
                                    .capitalize(),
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
                                      '${snapshot.data?.homeLocation}',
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
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_outlined,
                                    size: 16,
                                    color: ColorConsts.kPendingButtonColor,
                                  ),
                                  const SizedBox(width: 5),
                                  FutureBuilder(
                                    future: Provider.of<ReviewsProvider>(
                                            context,
                                            listen: false)
                                        .fetchReviewsCountandAvrage(
                                            snapshot.data!.id),
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        return Text(
                                          '${snapshot.data?[0]} (${snapshot.data?[1]})',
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
                    ),

                    const SizedBox(
                      height: 20,
                    ),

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
                      '${snapshot.data?.about}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontFamily: kFontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    //if you are a photographer
                    if (Provider.of<ProfileP>(context).isVerifiedPhotographer())
                      Container(
                        child: Column(
                          children: [
                            Provider.of<ProfileP>(context)
                                    .isVerifiedPhotographer()
                                ? Text(
                                    'Packages'.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: ColorConsts.kBodyTextColor,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )
                                : const SizedBox(),
                            const SizedBox(
                              height: 10,
                            ),
                            Provider.of<ProfileP>(context)
                                    .isVerifiedPhotographer()
                                ? FutureBuilder(
                                    future: photographerFullProfile,
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return SizedBox();
                                        // return shimmerPackageCard(context);
                                      } else if (snapshot
                                          .data!.bookingItems!.isNotEmpty) {
                                        return packagesSlider(context,
                                            snapshot.data!.bookingItems!);
                                      } else {
                                        return const Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              height: 20,
                                            ),
                                            Text("You don't have any packages.",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    color: ColorConsts
                                                        .kBodyTextColor,
                                                    fontFamily: 'Poppins',
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 14)),
                                          ],
                                        );
                                      }
                                    })
                                : const SizedBox(),
                            const SizedBox(
                              height: 20,
                            ),
                            const SizedBox(height: 20),
                            //heading for reviews
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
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
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  //start icon
                                  const Icon(
                                    Icons.star_outline,
                                    size: 16,
                                    color: ColorConsts.kPendingButtonColor,
                                  ),
                                  const SizedBox(width: 12),
                                  FutureBuilder(
                                    future: photographerFullProfile,
                                    builder: (context, snapshot) {
                                      debugPrint(
                                          'snapshot.hasData ${snapshot.data?.totalRating}');
                                      if (snapshot.hasData) {
                                        return Text(
                                          '${snapshot.data?.totalRating} .${snapshot.data?.totalReviews} Reviews',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontFamily: kFontFamily,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        );
                                      } else {
                                        return const Text(
                                          '0.0 (0 reviews)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontFamily: kFontFamily,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            //reviews list view
                            FutureBuilder(
                              future: photographerFullProfile,
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: snapshot.data?.reviews!.length,
                                    itemBuilder: (context, index) {
                                      return reviewCard(
                                        snapshot.data!.reviews![index],
                                      );
                                    },
                                  );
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
                            const SizedBox(height: 50),
                            //if reviews are more than 3 show all reviews button
                            FutureBuilder(
                              future: photographerFullProfile,
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  if (snapshot.data!.reviews!.isNotEmpty) {
                                    List<Review> reviewdata =
                                        snapshot.data!.reviews!;
                                    return GestureDetector(
                                      onTap: () {},
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ReviewsScreen(
                                                  userId: userId.toString(),
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            width: double.infinity,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              border: Border.all(
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                                width: 1,
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                'Show all ${reviewdata.length} reviews',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  color: ColorConsts.kTextColor,
                                                  fontFamily: kFontFamily,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    //show a message if there are no reviews
                                    return const Center(
                                      child: Text(
                                        'This photographer has no reviews yet',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: ColorConsts.kCardsColor,
                                          fontFamily: kFontFamily,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  }
                                } else {
                                  return const SizedBox();
                                }
                              },
                            ),
                            const SizedBox(height: 50),
                          ],
                        ),
                      )

                    // headingProfile(title: 'Email', fontSize: 18),
                    // const SizedBox(
                    //   height: 10,
                    // ),
                    // discriptionP(title: snapshot.data!.email ?? ''),
                    // const SizedBox(
                    //   height: 20,
                    // ),
                    // headingProfile(title: 'Birth Date', fontSize: 18),
                    // const SizedBox(
                    //   height: 10,
                    // ),
                    // discriptionP(
                    //     title:
                    //         '${snapshot.data!.dateBirth.day} ${monthName(snapshot.data!.dateBirth.month)}, ${snapshot.data!.dateBirth.year}'),
                    // const SizedBox(
                    //   height: 20,
                    // ),
                    // snapshot.data!.languages == ''
                    //     ? const SizedBox()
                    //     : Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           headingProfile(title: 'Languages', fontSize: 18),
                    //           const SizedBox(
                    //             height: 10,
                    //           ),
                    //           discriptionP(title: snapshot.data!.languages),
                    //           const SizedBox(
                    //             height: 20,
                    //           ),
                    //         ],
                    //       ),
                    // snapshot.data!.gender == ''
                    //     ? const SizedBox()
                    //     : Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //             headingProfile(title: 'Gender', fontSize: 18),
                    //             const SizedBox(
                    //               height: 10,
                    //             ),
                    //             discriptionP(title: snapshot.data!.gender),
                    //             const SizedBox(
                    //               height: 20,
                    //             ),
                    //           ]),
                    // snapshot.data?.homeLocation == ''
                    //     ? const SizedBox()
                    //     : Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           headingProfile(
                    //               title: 'Home Address', fontSize: 18),
                    //           const SizedBox(
                    //             height: 10,
                    //           ),
                    //           discriptionP(title: snapshot.data!.homeLocation),
                    //           const SizedBox(
                    //             height: 20,
                    //           ),
                    //         ],
                    //       ),
                    // snapshot.data?.phone == ''
                    //     ? const SizedBox()
                    //     : Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           headingProfile(
                    //               title: 'Phone Number', fontSize: 18),
                    //           const SizedBox(
                    //             height: 10,
                    //           ),
                    //           discriptionP(title: snapshot.data!.phone),
                    //           const SizedBox(
                    //             height: 20,
                    //           ),
                    //         ],
                    //       ),
                    // headingProfile(title: 'Custom URL', fontSize: 18),
                    // const SizedBox(
                    //   height: 10,
                    // ),
                    // Row(
                    //   children: [
                    //     Flexible(
                    //       child: discriptionP(title: profileUrl),
                    //     ),
                    //     const SizedBox(width: 10),
                    //     IconButton(
                    //       onPressed: () {
                    //         Clipboard.setData(ClipboardData(text: profileUrl));
                    //         ScaffoldMessenger.of(context).showSnackBar(
                    //           const SnackBar(
                    //             content: Text('Copied to Clipboard'),
                    //           ),
                    //         );
                    //       },
                    //       icon: const Icon(
                    //         Icons.copy,
                    //         color: Colors.grey,
                    //       ),
                    //     )
                    //   ],
                    // ),
                    // const SizedBox(
                    //   height: 20,
                    // ),
                    // snapshot.data?.camera == ''
                    //     ? const SizedBox()
                    //     : Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           headingProfile(
                    //               title: 'Camera Model', fontSize: 18),
                    //           const SizedBox(
                    //             height: 10,
                    //           ),
                    //           discriptionP(title: snapshot.data!.camera),
                    //           const SizedBox(
                    //             height: 20,
                    //           ),
                    //         ],
                    //       )
                  ],
                );
              } else if (snapshot.hasError) {
                return Text("${snapshot.error}");
              } else {
                return SizedBox();
              }
              // return Column(
              //     mainAxisAlignment: MainAxisAlignment.start,
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       shimmerbgandPP(),
              //       const SizedBox(
              //         height: 80,
              //       ),
              //       shimerName(),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       subTitle(
              //           title:
              //               'Upload your cover photo that reflectes the package'),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'About Me', fontSize: 20),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(100),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Email', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Birth Date', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Languages', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Gender', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Home Address', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Phone Number', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Custom URL', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //       headingProfile(title: 'Camera Model', fontSize: 18),
              //       const SizedBox(
              //         height: 10,
              //       ),
              //       shimerDiscription(20),
              //       const SizedBox(
              //         height: 20,
              //       ),
              //     ]);
            }));
  }
}
