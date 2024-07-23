import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/bookings/reviews/reviews-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/settings/profile/widgets/review.dart';
import 'package:nyoko/bookings/reviews/widgets/reviewCard.dart';
import 'package:nyoko/settings/setting-controller.dart';

class ReviewSectionWidget extends StatelessWidget {
  ReviewSectionWidget({
    super.key,
    this.photographerProfile,
  });
  PhotographerFullProfile? photographerProfile;
  @override
  Widget build(BuildContext context) {
    ReviewsController reviewController = Get.put(ReviewsController());
    SettingController settingController = Get.find();
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileWidgets.profileHeading('Reviews'),
            ratingWidget(
              rating: reviewController.selectedIndex.value == 0
                  ? photographerProfile!.totalRating.toString()
                  : photographerProfile!.totalRatingAsUser.toString(),
              totalReviews: reviewController.selectedIndex.value == 0
                  ? photographerProfile!.totalReviews
                  : photographerProfile!.totalReviewsAsUser,
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              height: 470,
              child: settingController.isAbleToRequest(context) == true
                  ? photographerProfile!.reviewsAsUser == null
                      ? SizedBox()
                      : photographerProfile!.reviewsAsUser!.isNotEmpty
                          ? ListView.builder(
                              itemCount:
                                  photographerProfile!.reviewsAsUser!.length > 3
                                      ? (3 + 1)
                                      : photographerProfile!
                                          .reviewsAsUser!.length,
                              itemBuilder: (context, i) {
                                if (photographerProfile!.reviewsAsUser!.length >
                                        3 &&
                                    i == 3) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ReviewsScreen(
                                              ratingAsUser: photographerProfile!
                                                  .totalRatingAsUser,
                                              totalReviewsAsUser:
                                                  photographerProfile!
                                                      .totalReviewsAsUser,
                                              userId: photographerProfile!.id!
                                                  .toString(),
                                              rating: photographerProfile!
                                                  .totalRating,
                                              totalReviews: photographerProfile!
                                                  .totalReviews,
                                              selectedTab: 1,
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
                                          child: Text('Show all reviews',
                                              style: AppStyles.bodyBold()),
                                        ),
                                      ),
                                    ),
                                  );
                                } else {
                                  return reviewCard(
                                      photographerProfile!.reviewsAsUser![i],
                                      false);
                                }
                              })
                          : Center(
                              child: Text(
                                  ProfileController()
                                          .isMe(photographerProfile!.id)
                                      ? "You don't have any reviews at the moment"
                                      : "This user has no reviews at the moment.",
                                  style: AppStyles.captionLightBold(
                                      color: ColorConsts.kBodyTextColor)),
                            )
                  : ContainedTabBarView(
                      initialIndex: reviewController.selectedIndex.value,
                      onChange: (index) {
                        reviewController.selectedIndex.value = index;
                      },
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
                            text: 'As a Client',
                          ),
                        ),
                      ],
                      tabBarProperties: tabBarProperties,
                      views: [
                        photographerProfile!.reviews != null
                            ? photographerProfile!.reviews!.isNotEmpty
                                ? ListView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    itemCount:
                                        photographerProfile!.reviews!.length > 3
                                            ? (3 + 1)
                                            : photographerProfile!
                                                .reviews!.length,
                                    itemBuilder: (context, i) {
                                      if (photographerProfile!.reviews!.length >
                                              3 &&
                                          i == 3) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 10),
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => ReviewsScreen(
                                                      ratingAsUser:
                                                          photographerProfile!
                                                              .totalRatingAsUser,
                                                      totalReviewsAsUser:
                                                          photographerProfile!
                                                              .totalReviewsAsUser,
                                                      rating:
                                                          photographerProfile!
                                                              .totalRating,
                                                      totalReviews:
                                                          photographerProfile!
                                                              .totalReviews,
                                                      selectedTab: 0,
                                                      userId:
                                                          photographerProfile!
                                                              .id!
                                                              .toString()),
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
                                                child: Text('Show all reviews',
                                                    style:
                                                        AppStyles.bodyBold()),
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        return reviewCard(
                                            photographerProfile!.reviews![i],
                                            true);
                                      }
                                    })
                                : Center(
                                    child: Text(
                                        ProfileController()
                                                .isMe(photographerProfile!.id)
                                            ? "You don't have any reviews at the moment"
                                            : "This user has no reviews at the moment.",
                                        style: AppStyles.captionLightBold(
                                          color: ColorConsts.kBodyTextColor,
                                        )),
                                  )
                            : SizedBox(),
                        photographerProfile!.reviewsAsUser == null
                            ? SizedBox()
                            : photographerProfile!.reviewsAsUser!.isNotEmpty
                                ? ListView.builder(
                                    itemCount: photographerProfile!
                                                .reviewsAsUser!.length >
                                            3
                                        ? (3 + 1)
                                        : photographerProfile!
                                            .reviewsAsUser!.length,
                                    itemBuilder: (context, i) {
                                      if (photographerProfile!
                                                  .reviewsAsUser!.length >
                                              3 &&
                                          i == 3) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 10),
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      ReviewsScreen(
                                                    ratingAsUser:
                                                        photographerProfile!
                                                            .totalRatingAsUser,
                                                    totalReviewsAsUser:
                                                        photographerProfile!
                                                            .totalReviewsAsUser,
                                                    userId: photographerProfile!
                                                        .id!
                                                        .toString(),
                                                    rating: photographerProfile!
                                                        .totalRating,
                                                    totalReviews:
                                                        photographerProfile!
                                                            .totalReviews,
                                                    selectedTab: 1,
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
                                                child: Text('Show all reviews',
                                                    style:
                                                        AppStyles.bodyBold()),
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        return reviewCard(
                                            photographerProfile!
                                                .reviewsAsUser![i],
                                            false);
                                      }
                                    })
                                : Center(
                                    child: Text(
                                        ProfileController()
                                                .isMe(photographerProfile!.id)
                                            ? "You don't have any reviews at the moment"
                                            : "This user has no reviews at the moment.",
                                        style: AppStyles.captionLightBold(
                                            color: ColorConsts.kBodyTextColor)),
                                  )
                      ]),
            ),
          ],
        ));
  }
}
