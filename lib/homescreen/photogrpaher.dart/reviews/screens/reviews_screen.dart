import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/models/reviews.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/profile-tab.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/settings/setting-controller.dart';

import '../../../../models/photogapherProfile.dart';

class ReviewsScreen extends StatefulWidget {
  //optional user id to get reviews for a specific user
  final String? userId;
  int? totalReviews = 0;
  int? totalReviewsAsUser;
  double? ratingAsUser;
  double? rating = 0.0;
  bool? dataVerified;
  int? selectedTab;
  ReviewsScreen(
      {super.key,
      this.dataVerified,
      this.totalReviewsAsUser,
      this.ratingAsUser,
      this.userId,
      this.rating,
      this.totalReviews,
      this.selectedTab});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  ReviewsController reviewController = Get.put(ReviewsController());
  SettingController settingController = Get.put(SettingController());
  bool loading = true;
  @override
  void initState() {
    EasyLoading.show(status: 'Loading');
    reviewController
        .fetchAllReviewsByUserId(int.parse(widget.userId!))
        .then((value) {
      reviewController.allReviews = value;
      loading = false;
      if (widget.selectedTab == 0) {
        reviewController.reviews = reviewController.allReviews!.photographer!;
      } else {
        reviewController.reviews = reviewController.allReviews!.user!;
      }
      EasyLoading.dismiss();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //reviews percentage of eatch star { starr="5", percentage="80"}
    List<Map<String, String>> reviewsPercentage = [
      {"star": "5", "percentage": "0"},
      {"star": "4", "percentage": "0"},
      {"star": "3", "percentage": "0"},
      {"star": "2", "percentage": "0"},
      {"star": "1", "percentage": "0"},
    ];

    return Scaffold(
        appBar: AppBar(),
        body: Obx(() {
          if (reviewController.loading.value == true) {
            return SizedBox();
          } else {
            List<Review>? reviewList = widget.selectedTab == 0
                ? reviewController.reviewsByUserId!.photographer
                : reviewController.reviewsByUserId!.user!;
            for (var i = 0; i < reviewList!.length; i++) {
              var star = reviewList[i].rating.toString();
              var found = false;
              for (var j = 0; j < reviewsPercentage.length; j++) {
                if (reviewsPercentage[j]["star"] == star) {
                  found = true;
                  break;
                }
              }
              if (!found) {
                reviewsPercentage.add({"star": star, "percentage": "0"});
              }
              var totalReviews = reviewList.length;
              var starReviews =
                  reviewList.where((r) => r.rating.toString() == star).toList();
              var starReviewsCount = starReviews.length;
              var starReviewsPercentage =
                  (starReviewsCount / totalReviews) * 100;
              reviewsPercentage
                      .where((element) => element["star"] == star)
                      .first["percentage"] =
                  starReviewsPercentage.toStringAsFixed(0);
            }
            return Container(
              padding: const EdgeInsets.only(
                  left: AlignmentConstants.horizontalPadding,
                  right: AlignmentConstants.horizontalPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                    child: Text("Average Rating",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        )),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: RatingBar(
                      initialRating: widget.selectedTab == 0
                          ? widget.rating!
                          : widget.ratingAsUser!,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      itemCount: 5,
                      itemSize: 50,
                      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                      onRatingUpdate: (rating) {},
                      ratingWidget: RatingWidget(
                        full: const Icon(Icons.star,
                            color: ColorConsts.kPendingButtonColor),
                        empty: const Icon(Icons.star_border,
                            color: ColorConsts.kExtraColor),
                        half: const Icon(Icons.star_half,
                            color: ColorConsts.kPendingButtonColor),
                      ),
                    ),
                  ),
                  ratingDivision(reviewsPercentage),
                  RatingWidgets.app(
                      totalReviews: widget.selectedTab == 0
                          ? widget.totalReviews
                          : widget.totalReviewsAsUser,
                      rating: widget.selectedTab == 0
                          ? widget.rating.toString()
                          : widget.ratingAsUser.toString()),
                  const SizedBox(
                    height: 20,
                  ),
                  Expanded(
                    flex: 9,
                    child: ContainedTabBarView(
                        onChange: (index) {
                          setState(() {
                            widget.selectedTab = index;
                            if (widget.selectedTab == 0) {
                              reviewController.reviews =
                                  reviewController.allReviews!.photographer!;
                            } else {
                              reviewController.reviews =
                                  reviewController.allReviews!.user!;
                            }
                          });
                        },
                        initialIndex: widget.selectedTab!,
                        tabs: [
                          if (settingController.isAbleToRequest(context) !=
                              true)
                            if (widget.dataVerified == false)
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.42,
                                child: const Tab(
                                  text: 'As a Photographer',
                                ),
                              ),
                          SizedBox(
                            width: settingController.isAbleToRequest(context) !=
                                    true
                                ? MediaQuery.of(context).size.width * 0.46
                                : MediaQuery.of(context).size.width * 0.9,
                            child: const Tab(
                              text: 'As a Client',
                            ),
                          ),
                        ],
                        tabBarProperties: TabBarPropertiesGet.app,
                        views: [
                          if (settingController.isAbleToRequest(context) !=
                              true)
                            reviewController
                                    .reviewsByUserId!.photographer!.isNotEmpty
                                ? ListView.builder(
                                    itemCount: reviewController
                                        .reviewsByUserId!.photographer!.length,
                                    itemBuilder: (context, i) {
                                      return reviewCard(
                                          reviewController.reviewsByUserId!
                                              .photographer![i],
                                          true);
                                    })
                                : Center(
                                    child: Text(
                                        ProfileController()
                                                .isMe(int.parse(widget.userId!))
                                            ? "You don't have any reviews at the moment"
                                            : "This user has no reviews at the moment",
                                        style: AppStyles.h10LightBold(
                                          color: ColorConsts.kBodyTextColor,
                                        )),
                                  ),

                          reviewController.reviewsByUserId!.user!.isNotEmpty
                              ? ListView.builder(
                                  itemCount: reviewController
                                      .reviewsByUserId!.user!.length,
                                  itemBuilder: (context, i) {
                                    return reviewCard(
                                        reviewController
                                            .reviewsByUserId!.user![i],
                                        false);
                                  })
                              : Center(
                                  child: Text("No reviews",
                                      style: AppStyles.h10LightBold(
                                        color: ColorConsts.kBodyTextColor,
                                      )),
                                )
                          // Text('From Photographer')
                        ]),
                  )
                ],
              ),
            );
          }
        }));
  }

  Widget ratingDivision(reviewsPercentage) => Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text("5 Star",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: reviewsPercentage
                            .where((element) => element["star"] == "5")
                            .isEmpty
                        ? 0.0
                        : double.parse(reviewsPercentage
                                .where((element) => element["star"] == "5")
                                .first["percentage"]
                                .toString()) /
                            100,
                    backgroundColor: ColorConsts.kCardsColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    reviewsPercentage
                            .where((element) => element["star"] == "5")
                            .isEmpty
                        ? "0%"
                        : "${reviewsPercentage.where((element) => element["star"] == "5").first["percentage"]}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text("4 Star",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: reviewsPercentage
                            .where((element) => element["star"] == "4")
                            .isEmpty
                        ? 0.0
                        : double.parse(reviewsPercentage
                                .where((element) => element["star"] == "4")
                                .first["percentage"]
                                .toString()) /
                            100,
                    backgroundColor: ColorConsts.kCardsColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    reviewsPercentage
                            .where((element) => element["star"] == "4")
                            .isEmpty
                        ? "0%"
                        : "${reviewsPercentage.where((element) => element["star"] == "4").first["percentage"]}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text("3 Star",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: reviewsPercentage
                            .where((element) => element["star"] == "3")
                            .isEmpty
                        ? 0.0
                        : double.parse(reviewsPercentage
                                .where((element) => element["star"] == "3")
                                .first["percentage"]
                                .toString()) /
                            100,
                    backgroundColor: ColorConsts.kCardsColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    reviewsPercentage
                            .where((element) => element["star"] == "3")
                            .isEmpty
                        ? "0%"
                        : "${reviewsPercentage.where((element) => element["star"] == "3").first["percentage"]}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text("2 Star",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: reviewsPercentage
                            .where((element) => element["star"] == "2")
                            .isEmpty
                        ? 0.0
                        : double.parse(reviewsPercentage
                                .where((element) => element["star"] == "2")
                                .first["percentage"]
                                .toString()) /
                            100,
                    backgroundColor: ColorConsts.kCardsColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    reviewsPercentage
                            .where((element) => element["star"] == "2")
                            .isEmpty
                        ? "0%"
                        : "${reviewsPercentage.where((element) => element["star"] == "2").first["percentage"]}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Text("1 Star",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
                const SizedBox(width: 10),
                Expanded(
                  child: LinearProgressIndicator(
                    value: reviewsPercentage
                            .where((element) => element["star"] == "1")
                            .isEmpty
                        ? 0.0
                        : double.parse(reviewsPercentage
                                .where((element) => element["star"] == "1")
                                .first["percentage"]
                                .toString()) /
                            100,
                    backgroundColor: ColorConsts.kCardsColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                    reviewsPercentage
                            .where((element) => element["star"] == "1")
                            .isEmpty
                        ? "0%"
                        : "${reviewsPercentage.where((element) => element["star"] == "1").first["percentage"]}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      );
}
