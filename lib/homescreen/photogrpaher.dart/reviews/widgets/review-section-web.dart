import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/settings/setting-controller.dart';

class ReviewSectionWeb extends StatelessWidget {
  ReviewSectionWeb({
    super.key,
    this.photographerProfile,
  });
  PhotographerFullProfile? photographerProfile;
  ReviewsController reviewController = Get.put(ReviewsController());
  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find();
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeading.web('Reviews'),
            RatingWidgets.web(
              rating: reviewController.selectedIndex.value == 0
                  ? "${photographerProfile!.totalRating!.toStringAsFixed(1)} (${photographerProfile!.totalReviews})"
                  : "${photographerProfile!.totalRatingAsUser!.toStringAsFixed(1)} (${photographerProfile!.totalReviewsAsUser})",
            ),
            const SizedBox(
              height: 20,
            ),
            Container(
              height: reviewController.selectedIndex.value == 0
                  ? 300 + photographerProfile!.totalRatingAsUser!.toInt() * 10
                  : 300 + photographerProfile!.totalRating!.toInt() * 10,
              child: ContainedTabBarView(
                  tabBarViewProperties: const TabBarViewProperties(
                      physics: NeverScrollableScrollPhysics()),
                  initialIndex: reviewController.selectedIndex.value,
                  onChange: (index) {
                    reviewController.selectedIndex.value = index;
                  },
                  tabs: [
                    if (ProfileController().ableToRequest != true)
                      if (photographerProfile!.dataVerified == true)
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: const Tab(
                            text: 'As a Photographer',
                          ),
                        ),
                    SizedBox(
                      width: ProfileController().ableToRequest != false ||
                              photographerProfile!.dataVerified == false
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
                      if (photographerProfile!.dataVerified == true)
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

  Widget userReviews() => photographerProfile!.reviewsAsUser == null
      ? const SizedBox()
      : photographerProfile!.reviewsAsUser!.isNotEmpty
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
                      ? photographerProfile!.reviewsAsUser!.length
                      : photographerProfile!.reviewsAsUser!.length > 3
                          ? (3 + 1)
                          : photographerProfile!.reviewsAsUser!.length,
                  itemBuilder: (context, i) {
                    if (reviewController.showAllReviewsUser.value == false &&
                        photographerProfile!.reviewsAsUser!.length > 3 &&
                        i == 3) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                        ),
                        child: GestureDetector(
                          onTap: () {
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
                          photographerProfile!.reviewsAsUser![i], false);
                    }
                  }),
            )
          : Center(
              child: Text(
                  ProfileController().isMe(photographerProfile!.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                      color: ColorConsts.kBodyTextColor)),
            );
  Widget photographerReviews() => photographerProfile!.reviews != null
      ? photographerProfile!.reviews!.isNotEmpty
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
                      reviewController.showAllReviewsPhotographer.value == true
                          ? photographerProfile!.reviewsAsUser!.length
                          : photographerProfile!.reviews!.length > 3
                              ? (3 + 1)
                              : photographerProfile!.reviews!.length,
                  itemBuilder: (context, i) {
                    if (reviewController.showAllReviewsPhotographer.value ==
                            false &&
                        photographerProfile!.reviews!.length > 3 &&
                        i == 3) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: GestureDetector(
                          onTap: () {
                            reviewController.showAllReviewsPhotographer.value =
                                true;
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
                      return reviewCard(photographerProfile!.reviews![i], true);
                    }
                  }),
            )
          : Center(
              child: Text(
                  ProfileController().isMe(photographerProfile!.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                    color: ColorConsts.kBodyTextColor,
                  )),
            )
      : SizedBox();
}
