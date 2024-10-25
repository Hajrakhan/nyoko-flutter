import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/widgets/about-section.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/screens/reviews_screen.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/settings/setting-controller.dart';

class ReviewSectionWidget extends StatefulWidget {
  const ReviewSectionWidget({super.key, required this.photographerProfile});
  final PhotographerFullProfile photographerProfile;
  @override
  State<ReviewSectionWidget> createState() => _ReviewSectionWidgetState();
}

class _ReviewSectionWidgetState extends State<ReviewSectionWidget> {
  late PhotographerFullProfile photographerProfile;
  int selectedIndex = 0;
  @override
  void initState() {
    super.initState();
    photographerProfile = widget.photographerProfile;
  }

  @override
  Widget build(BuildContext context) {
    ReviewsController reviewController = Get.put(ReviewsController());
    SettingController settingController = Get.find();

    return Obx(() => Column(
          children: [
            ProfileHeading.app('Reviews'),
            RatingWidgets.app(
              rating: photographerProfile.dataVerified == false
                  ? photographerProfile.totalRatingAsUser!.toStringAsFixed(1)
                  : reviewController.selectedIndex.value == 0
                      ? photographerProfile.totalRating!.toStringAsFixed(1)
                      : photographerProfile.totalRatingAsUser!
                          .toStringAsFixed(1),
              totalReviews: photographerProfile.dataVerified == false
                  ? photographerProfile.totalReviewsAsUser!
                  : reviewController.selectedIndex.value == 0
                      ? photographerProfile.totalReviews
                      : photographerProfile.totalReviewsAsUser,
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
                    if (ProfileController().ableToRequest != true)
                      if (photographerProfile!.dataVerified == true)
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.42,
                          child: const Tab(
                            text: 'As a Photographer',
                          ),
                        ),
                    SizedBox(
                      width: ProfileController().ableToRequest != false ||
                              photographerProfile!.dataVerified == false
                          ? MediaQuery.of(context).size.width * 0.9
                          : MediaQuery.of(context).size.width * 0.46,
                      child: const Tab(
                        text: 'As a Photographer',
                      ),
                    ),
                  ],
                  tabBarProperties: TabBarPropertiesGet.app,
                  views: [
                    if (ProfileController().ableToRequest != true)
                      if (photographerProfile!.dataVerified == true)
                        photographerReviews(),
                    userReviews()
                  ]),
            ),
          ],
        ));
  }

  Widget userReviews() => photographerProfile.reviewsAsUser == null
      ? const SizedBox()
      : photographerProfile.reviewsAsUser!.isNotEmpty
          ? ListView.builder(
              itemCount: photographerProfile.reviewsAsUser!.length > 3
                  ? (3 + 1)
                  : photographerProfile.reviewsAsUser!.length,
              itemBuilder: (context, i) {
                if (photographerProfile.reviewsAsUser!.length > 3 && i == 3) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewsScreen(
                              dataVerified: photographerProfile.dataVerified,
                              ratingAsUser:
                                  photographerProfile.totalRatingAsUser,
                              totalReviewsAsUser:
                                  photographerProfile.totalReviewsAsUser,
                              userId: photographerProfile.id!.toString(),
                              rating: photographerProfile.totalRating,
                              totalReviews: photographerProfile.totalReviews,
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
                        child: Center(
                          child: Text('Show all reviews',
                              style: AppStyles.bodyBold()),
                        ),
                      ),
                    ),
                  );
                } else {
                  return reviewCard(
                      photographerProfile.reviewsAsUser![i], false);
                }
              })
          : Center(
              child: Text(
                  ProfileController().isMe(photographerProfile.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                      color: ColorConsts.kBodyTextColor)),
            );
  Widget photographerReviews() => photographerProfile.reviews != null
      ? photographerProfile.reviews!.isNotEmpty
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
                                dataVerified: photographerProfile.dataVerified,
                                ratingAsUser:
                                    photographerProfile.totalRatingAsUser,
                                totalReviewsAsUser:
                                    photographerProfile.totalReviewsAsUser,
                                rating: photographerProfile.totalRating,
                                totalReviews: photographerProfile.totalReviews,
                                selectedTab: 0,
                                userId: photographerProfile.id!.toString()),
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
                        child: Center(
                          child: Text('Show all reviews',
                              style: AppStyles.bodyBold()),
                        ),
                      ),
                    ),
                  );
                } else {
                  return reviewCard(photographerProfile.reviews![i], true);
                }
              })
          : Center(
              child: Text(
                  ProfileController().isMe(photographerProfile.id)
                      ? "You don't have any reviews at the moment"
                      : "This user has no reviews at the moment",
                  style: AppStyles.h10LightBold(
                    color: ColorConsts.kBodyTextColor,
                  )),
            )
      : const SizedBox();
}
