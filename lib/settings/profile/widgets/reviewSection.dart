import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';

class ReviewSectionWidget extends StatelessWidget {
  ReviewSectionWidget({
    super.key,
    this.photographerProfile,
  });
  PhotographerFullProfile? photographerProfile;
  @override
  Widget build(BuildContext context) {
    ReviewController reviewController = Get.put(ReviewController());
    return Column(
      children: [
        reviewHeading(),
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
          child: ContainedTabBarView(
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
                    text: 'As a user',
                  ),
                ),
              ],
              tabBarProperties: tabBarProperties,
              views: [
                photographerProfile!.reviews!.isNotEmpty
                    ? ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        itemCount: photographerProfile!.reviews!.length > 3
                            ? (3 + 1)
                            : photographerProfile!.reviews!.length,
                        itemBuilder: (context, i) {
                          if (photographerProfile!.reviews!.length > 3 &&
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
                                          rating:
                                              photographerProfile!.totalRating,
                                          totalReviews:
                                              photographerProfile!.totalReviews,
                                          selectedTab: 0,
                                          userId: photographerProfile!.id!
                                              .toString()),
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
                                photographerProfile!.reviews![i], true);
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
                photographerProfile!.reviewsAsUser!.isNotEmpty
                    ? ListView.builder(
                        itemCount:
                            photographerProfile!.reviewsAsUser!.length > 3
                                ? (3 + 1)
                                : photographerProfile!.reviewsAsUser!.length,
                        itemBuilder: (context, i) {
                          if (photographerProfile!.reviewsAsUser!.length > 3 &&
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
                                        totalReviewsAsUser: photographerProfile!
                                            .totalReviewsAsUser,
                                        userId:
                                            photographerProfile!.id!.toString(),
                                        rating:
                                            photographerProfile!.totalRating,
                                        totalReviews:
                                            photographerProfile!.totalReviews,
                                        selectedTab: 1,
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
                                photographerProfile!.reviewsAsUser![i], false);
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

class ReviewController extends GetxController {
  RxInt selectedIndex = 0.obs;
}
