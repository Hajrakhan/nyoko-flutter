import 'package:cached_network_image/cached_network_image.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/not-used-screen/homescreen/widgets/package_slider_web.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/profile/widgets/about-section.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:transparent_image/transparent_image.dart';

class ProfileShowWeb extends StatelessWidget {
  ProfileShowWeb({
    super.key,
  });
  ProfileController profileController = Get.find();
  final yourScrollController = ScrollController();
  final userScrollController = ScrollController();
  final photoScrollController = ScrollController();

  ReviewsController reviewController = Get.put(ReviewsController());

  Widget build(BuildContext context) {
    return RawScrollbar(
      thumbColor: ColorConsts.kCardsColor,
      radius: Radius.circular(20),
      thumbVisibility: true,
      controller: yourScrollController,
      thickness: 10,
      trackVisibility: true,
      child: SingleChildScrollView(
          controller: yourScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            padding: const EdgeInsets.only(right: 20),
            child: AuthController().isVerifiedPhotographer == true
                ? photographerProfile(context)
                : userProfile(context),
          )),
    );
  }

  Widget photographerProfile(context) {
    double width2 = MediaQuery.of(context).size.width * 0.38;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 20,
            ),
            profileController.error.value != ""
                ? Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoWidget(
                      content: profileController.error.value,
                      type: profileController.isError.value == true
                          ? AppString.error
                          : AppString.success,
                    ),
                  )
                : const SizedBox.shrink(),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: width2,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        profileWidget(
                            rating:
                                '${profileController.photographerProfile.value.totalRating!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviews})',
                            context: context),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (profileController.photographerProfile.value
                                .bookingItems!.isNotEmpty)
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.38,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ProfileHeading.web("Packages"),
                                    PackagesSliderWeb(
                                        chatId: 022,
                                        width1:
                                            MediaQuery.of(context).size.width *
                                                0.38,
                                        photographerFullProfile:
                                            profileController
                                                .photographerProfile.value),
                                  ],
                                ),
                              ),
                            const SizedBox(
                              height: 20,
                            ),
                            SizedBox(width: width2, child: reviews(context)),
                            const SizedBox(
                              height: 20,
                            )
                          ],
                        )
                      ]),
                ),
                Container(
                  width: width2,
                  child: Column(
                    children: [
                      Container(
                        width: width2,
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: ClipRRect(
                          child: CachedNetworkImage(
                            imageUrl:
                                profileController.profile.value.coverImage!,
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
            )
          ],
        ));
  }

  Widget userProfile(context) {
    double width2 = MediaQuery.of(context).size.width * 0.38;
    ProfileController profileController = Get.find();
    return Obx(() => Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 10,
            ),
            profileController.error.value != ""
                ? Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoWidget(
                      content: profileController.error.value,
                      type: profileController.isError.value == true
                          ? AppString.error
                          : AppString.success,
                    ),
                  )
                : const SizedBox.shrink(),
            Center(
              child: profileController.profile!.value.coverImage == ""
                  ? defaultCoverImage(height: 350)
                  : Container(
                      width: double.infinity,
                      height: 300,
                      padding: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        child: FadeInImage.memoryNetwork(
                          placeholder: kTransparentImage,
                          image: profileController.profile.value.coverImage!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              profileWidget(
                  context: context,
                  rating:
                      "${profileController.photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviewsAsUser})"),
              SizedBox(width: width2, child: reviews(context)),
            ]),
          ],
        ));
  }

  Widget profileWidget({int? totalReviews, String? rating, context}) {
    return Container(
      padding: EdgeInsets.only(top: 20),
      width: MediaQuery.of(context).size.width * 0.38,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 25),
              height: 150,
              width: 150,
              child: profileController.profile.value.profileImage == ""
                  ? defaultUserIcon(size: 100, square: true)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      child: CachedNetworkImage(
                        imageUrl: profileController.profile.value.profileImage!,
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
                  child: Text(
                      '${profileController.profile.value.firstName} ${profileController.profile.value.lastName}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WebStyles.h3Bold()),
                ),
                if (profileController.photographerProfile.value.homeLocation !=
                    null)
                  Container(
                    width: MediaQuery.of(context).size.width * 0.2,
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: Text(profileController.profile.value.homeLocation!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WebStyles.h4()),
                  ),
                RatingWidgets.web(rating: rating)
              ],
            )
          ],
        ),
        if (profileController.photographerProfile.value.about != null)
          ProfileHeading.web("About"),
        if (profileController.photographerProfile.value.about != null)
          Padding(
            padding: const EdgeInsets.only(
              bottom: 20,
            ),
            child: Text(
              profileController.photographerProfile.value.about ?? "",
              style: WebStyles.h7(),
            ),
          ),
      ]),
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

  reviews(context) {
    reviewController.showAllReviewsPhotographer.value = false;
    reviewController.showAllReviewsUser.value = false;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeading.web('Reviews'),
            RatingWidgets.web(
              rating: profileController
                          .photographerProfile.value.dataVerified ==
                      false
                  ? "${profileController.photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviewsAsUser})"
                  : reviewController.selectedIndex.value == 0
                      ? "${profileController.photographerProfile.value.totalRating!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviews})"
                      : "${profileController.photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${profileController.photographerProfile.value.totalReviewsAsUser})",
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              height: reviewController.selectedIndex.value == 0
                  ? 300 +
                      profileController
                              .photographerProfile.value.totalRatingAsUser!
                              .toInt() *
                          10
                  : 300 +
                      profileController.photographerProfile.value.totalRating!
                              .toInt() *
                          10,
              child: ContainedTabBarView(
                  tabBarViewProperties: const TabBarViewProperties(
                      physics: NeverScrollableScrollPhysics()),
                  initialIndex: reviewController.selectedIndex.value,
                  onChange: (index) {
                    reviewController.selectedIndex.value = index;
                  },
                  tabs: [
                    if (profileController
                            .photographerProfile.value.dataVerified ==
                        true)
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.2,
                        child: const Tab(
                          text: 'As a Photographer',
                        ),
                      ),
                    SizedBox(
                      width: profileController
                                  .photographerProfile.value.dataVerified ==
                              false
                          ? MediaQuery.of(context).size.width * 0.3
                          : MediaQuery.of(context).size.width * 0.2,
                      child: const Tab(
                        text: 'As a Client',
                      ),
                    ),
                  ],
                  tabBarProperties: TabBarProperties(
                      background: Container(
                        decoration: const BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.all(
                              Radius.circular(AlignmentConstants.borderRadius)),
                        ),
                      ),
                      padding: EdgeInsets.zero,
                      labelPadding: const EdgeInsets.all(0.0),
                      margin: const EdgeInsets.only(
                          bottom: AlignmentConstants.spaceBetweenCards),
                      indicatorColor: ColorConsts.kHeadingsAndLogosColor,
                      indicatorPadding: const EdgeInsets.symmetric(
                          horizontal: AlignmentConstants.indicatorPadding),
                      labelColor: ColorConsts.kHeadingsAndLogosColor,
                      unselectedLabelColor: ColorConsts.kBodyTextColor,
                      labelStyle: WebStyles.h6Bold(
                          color: ColorConsts.kHeadingsAndLogosColor),
                      unselectedLabelStyle: WebStyles.h6()),
                  views: [
                    if (profileController
                            .photographerProfile.value.dataVerified ==
                        true)
                      photographerReviews(),
                    userReviews()
                  ]),
            ),
            const SizedBox(
              height: 40,
            )
          ],
        ));
  }

  Widget userReviews() => profileController
              .photographerProfile.value.reviewsAsUser ==
          null
      ? const SizedBox()
      : profileController.photographerProfile.value.reviewsAsUser!.isNotEmpty
          ? RawScrollbar(
              thumbColor: ColorConsts.kCardsColor,
              radius: const Radius.circular(20),
              thumbVisibility: true,
              controller: userScrollController,
              thickness: 10,
              trackVisibility: true,
              child: ListView.builder(
                  controller: userScrollController,
                  padding: EdgeInsets.only(right: 20),
                  itemCount: reviewController.showAllReviewsUser.value == true
                      ? profileController
                          .photographerProfile.value.reviewsAsUser!.length
                      : profileController.photographerProfile.value
                                  .reviewsAsUser!.length >
                              3
                          ? (3 + 1)
                          : profileController
                              .photographerProfile.value.reviewsAsUser!.length,
                  itemBuilder: (context, i) {
                    if (reviewController.showAllReviewsUser.value == false &&
                        profileController.photographerProfile.value
                                .reviewsAsUser!.length >
                            3 &&
                        i == 3) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                        ),
                        child: GestureDetector(
                          onTap: () async {
                            await reviewController
                                .fetchAllReviewsByUserId(profileController
                                    .photographerProfile.value!.id!)
                                .then((value) {
                              reviewController.allReviews = value;

                              profileController
                                  .photographerProfile.value.reviewsAsUser!
                                  .assignAll(reviewController
                                      .allReviews!.user!.reversed
                                      .toList());
                              reviewController
                                  .showAllReviewsPhotographer.value = true;
                            });
                            reviewController.showAllReviewsUser.value = true;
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
                            child: Center(
                              child: Text('Show all reviews',
                                  style: AppStyles.bodyBold()),
                            ),
                          ),
                        ),
                      );
                    } else {
                      return reviewCard(
                          profileController
                              .photographerProfile.value.reviewsAsUser![i],
                          false);
                    }
                  }),
            )
          : Center(
              child: Text(
                  ProfileController()
                          .isMe(profileController.photographerProfile.value.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                      color: ColorConsts.kBodyTextColor)),
            );

  Widget photographerReviews() =>
      Obx(() => profileController.photographerProfile.value.reviews != null
          ? profileController.photographerProfile.value.reviews!.isNotEmpty
              ? RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: photoScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: ListView.builder(
                      shrinkWrap: true,
                      controller: photoScrollController,
                      scrollDirection: Axis.vertical,
                      padding: EdgeInsets.only(right: 20),
                      itemCount:
                          reviewController.showAllReviewsPhotographer.value ==
                                  true
                              ? profileController
                                  .photographerProfile.value.reviews!.length
                              : profileController.photographerProfile.value
                                          .reviews!.length >
                                      3
                                  ? (3 + 1)
                                  : profileController.photographerProfile.value
                                      .reviews!.length,
                      itemBuilder: (context, i) {
                        if (reviewController.showAllReviewsPhotographer.value ==
                                false &&
                            profileController.photographerProfile.value!
                                    .reviews!.length >
                                3 &&
                            i == 3) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: GestureDetector(
                              onTap: () async {
                                await reviewController
                                    .fetchAllReviewsByUserId(profileController
                                        .photographerProfile.value!.id!)
                                    .then((value) {
                                  reviewController.allReviews = value;

                                  profileController
                                      .photographerProfile.value!.reviews!
                                      .assignAll(reviewController
                                          .allReviews!.photographer!.reversed
                                          .toList());

                                  reviewController
                                      .showAllReviewsPhotographer.value = true;
                                });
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
                                child: Center(
                                  child: Text('Show all reviews',
                                      style: AppStyles.bodyBold()),
                                ),
                              ),
                            ),
                          );
                        } else {
                          return reviewCard(
                              profileController
                                  .photographerProfile.value!.reviews![i],
                              true);
                        }
                      }),
                )
              : Center(
                  child: Text(
                      ProfileController().isMe(
                              profileController.photographerProfile.value!.id)
                          ? "You don't have any reviews at the moment"
                          : "This user has no reviews at the moment",
                      style: AppStyles.h10LightBold(
                        color: ColorConsts.kBodyTextColor,
                      )),
                )
          : SizedBox());
}
