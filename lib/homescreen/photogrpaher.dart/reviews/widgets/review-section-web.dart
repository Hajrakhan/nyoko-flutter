import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/settings/setting-controller.dart';

class ReviewSectionWeb extends StatefulWidget {
  ReviewSectionWeb({
    super.key,
    // this.photographerProfile,
  });

  @override
  State<ReviewSectionWeb> createState() => _ReviewSectionWebState();
}

class _ReviewSectionWebState extends State<ReviewSectionWeb> {
  // PhotographerFullProfile? photographerProfile;
  ReviewsController reviewController = Get.put(ReviewsController());

  final yourScrollController = ScrollController();

  PhotographerController profileController = Get.find();

  @override
  Widget build(BuildContext context) {
    reviewController.showAllReviewsPhotographer.value = false;
    reviewController.showAllReviewsUser.value = false;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeading.web('Reviews'),
            RatingWidgets.web(
              rating: reviewController.selectedIndex.value == 0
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
                    if (ProfileController().ableToRequest != true)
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
                      width: ProfileController().ableToRequest != false ||
                              profileController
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
                    if (ProfileController().ableToRequest != true)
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
              controller: yourScrollController,
              thickness: 10,
              trackVisibility: true,
              child: ListView.builder(
                  controller: yourScrollController,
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
                                  .photographerProfile.value!.reviews!
                                  .assignAll(reviewController
                                      .allReviews!.photographer!);
                              profileController
                                  .photographerProfile.value.reviewsAsUser!
                                  .assignAll(
                                      reviewController.allReviews!.user!);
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
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: ListView.builder(
                      shrinkWrap: true,
                      controller: yourScrollController,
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
                                          .allReviews!.photographer!);
                                  profileController
                                      .photographerProfile.value.reviewsAsUser!
                                      .assignAll(
                                          reviewController.allReviews!.user!);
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
