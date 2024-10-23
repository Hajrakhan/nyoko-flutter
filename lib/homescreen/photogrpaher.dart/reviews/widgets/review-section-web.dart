import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';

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

  PhotographerController photographerController = Get.find();

  @override
  Widget build(BuildContext context) {
    reviewController.showAllReviewsPhotographer.value = false;
    reviewController.showAllReviewsUser.value = false;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeading.web('Reviews'),
            RatingWidgets.web(
              rating: photographerController
                          .photographerProfile.value.dataVerified ==
                      false
                  ? "${photographerController.photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${photographerController.photographerProfile.value.totalReviewsAsUser})"
                  : reviewController.selectedIndex.value == 0
                      ? "${photographerController.photographerProfile.value.totalRating!.toStringAsFixed(1)} (${photographerController.photographerProfile.value.totalReviews})"
                      : "${photographerController.photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${photographerController.photographerProfile.value.totalReviewsAsUser})",
            ),
            const SizedBox(
              height: 20,
            ),
            SizedBox(
              height: reviewController.selectedIndex.value == 0
                  ? 300 +
                      photographerController
                              .photographerProfile.value.totalRatingAsUser!
                              .toInt() *
                          10
                  : 300 +
                      photographerController
                              .photographerProfile.value.totalRating!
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
                    if (photographerController
                            .photographerProfile.value.dataVerified ==
                        true)
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.2,
                        child: const Tab(
                          text: 'As a Photographer',
                        ),
                      ),
                    SizedBox(
                      width: photographerController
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
                    if (photographerController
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

  Widget userReviews() => photographerController
              .photographerProfile.value.reviewsAsUser ==
          null
      ? const SizedBox()
      : photographerController
              .photographerProfile.value.reviewsAsUser!.isNotEmpty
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
                      ? photographerController
                          .photographerProfile.value.reviewsAsUser!.length
                      : photographerController.photographerProfile.value
                                  .reviewsAsUser!.length >
                              3
                          ? (3 + 1)
                          : photographerController
                              .photographerProfile.value.reviewsAsUser!.length,
                  itemBuilder: (context, i) {
                    if (reviewController.showAllReviewsUser.value == false &&
                        photographerController.photographerProfile.value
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
                                .fetchAllReviewsByUserId(photographerController
                                    .photographerProfile.value!.id!)
                                .then((value) {
                              reviewController.allReviews = value;

                              photographerController
                                  .photographerProfile.value!.reviews!
                                  .assignAll(reviewController
                                      .allReviews!.photographer!);
                              photographerController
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
                          photographerController
                              .photographerProfile.value.reviewsAsUser![i],
                          false);
                    }
                  }),
            )
          : Center(
              child: Text(
                  ProfileController().isMe(
                          photographerController.photographerProfile.value.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                      color: ColorConsts.kBodyTextColor)),
            );

  Widget photographerReviews() =>
      Obx(() => photographerController.photographerProfile.value.reviews != null
          ? photographerController.photographerProfile.value.reviews!.isNotEmpty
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
                              ? photographerController
                                  .photographerProfile.value.reviews!.length
                              : photographerController.photographerProfile.value
                                          .reviews!.length >
                                      3
                                  ? (3 + 1)
                                  : photographerController.photographerProfile
                                      .value.reviews!.length,
                      itemBuilder: (context, i) {
                        if (reviewController.showAllReviewsPhotographer.value ==
                                false &&
                            photographerController.photographerProfile.value!
                                    .reviews!.length >
                                3 &&
                            i == 3) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: GestureDetector(
                              onTap: () async {
                                await reviewController
                                    .fetchAllReviewsByUserId(
                                        photographerController
                                            .photographerProfile.value!.id!)
                                    .then((value) {
                                  reviewController.allReviews = value;

                                  photographerController
                                      .photographerProfile.value!.reviews!
                                      .assignAll(reviewController
                                          .allReviews!.photographer!);
                                  photographerController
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
                              photographerController
                                  .photographerProfile.value!.reviews![i],
                              true);
                        }
                      }),
                )
              : Center(
                  child: Text(
                      ProfileController().isMe(photographerController
                              .photographerProfile.value!.id)
                          ? "You don't have any reviews at the moment"
                          : "This user has no reviews at the moment",
                      style: AppStyles.h10LightBold(
                        color: ColorConsts.kBodyTextColor,
                      )),
                )
          : SizedBox());
}
