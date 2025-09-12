import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/controller/reviews-controller.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/widgets/reviewCard.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/reviews/widgets/rating-widget.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import '../../../../../models/photogapherProfile.dart';

// ignore: must_be_immutable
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
  SettingController settingController = Get.find();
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
    return Scaffold(
        appBar: AppBar(),
        body: Obx(() {
          if (reviewController.loading.value == true) {
            return const SizedBox();
          } else {
            List<Review>? reviewList = widget.dataVerified == true
                ? widget.selectedTab == 0
                    ? reviewController.reviewsByUserId!.photographer
                    : reviewController.reviewsByUserId!.user!
                : reviewController.reviewsByUserId!.user;
            double rating = widget.dataVerified == true
                ? widget.selectedTab == 0
                    ? widget.rating!
                    : widget.ratingAsUser!
                : widget.ratingAsUser!;

            List<Map<String, String>> reviewsPercentage =
                calculateReviewPercentages(reviewList ?? []);

            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AlignmentConstants.horizontalPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAverageRatingSection(),
                  RatingBarWidget(rating: rating),
                  RatingDivisionWidget(reviewsPercentage: reviewsPercentage),
                  _buildRatingWidget(),
                  const SizedBox(height: 20),
                  Expanded(
                    flex: 9,
                    child: _buildReviewTabs(),
                  )
                ],
              ),
            );
          }
        }));
  }

  Widget _buildAverageRatingSection() {
    return const Padding(
      padding: EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Text("Average Rating",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          )),
    );
  }

  Widget _buildRatingWidget() {
    if (widget.dataVerified == true) {
      return RatingWidgets.app(
        totalReviews: widget.selectedTab == 0
            ? widget.totalReviews
            : widget.totalReviewsAsUser,
        rating: widget.selectedTab == 0
            ? widget.rating!.toStringAsFixed(1)
            : widget.ratingAsUser!.toStringAsFixed(1),
      );
    } else {
      return RatingWidgets.app(
        totalReviews: widget.totalReviewsAsUser,
        rating: widget.ratingAsUser!.toStringAsFixed(1),
      );
    }
  }

  Widget _buildReviewTabs() {
    return ContainedTabBarView(
      onChange: _handleTabChange,
      initialIndex: widget.dataVerified == true ? widget.selectedTab! : 0,
      tabs: _buildTabHeaders(),
      tabBarProperties: TabBarPropertiesGet.app(),
      views: _buildTabViews(),
    );
  }

  List<Widget> _buildTabHeaders() {
    List<Widget> tabs = [];

    if (widget.dataVerified == true) {
      tabs.add(_buildTabHeader('As a Photographer', 0.42));
      tabs.add(_buildTabHeader('As a Client', 0.46));
    } else {
      tabs.add(_buildTabHeader('As a Client', 0.9));
    }
    return tabs;
  }

  Widget _buildTabHeader(String text, double widthFactor) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * widthFactor,
      child: Tab(text: text),
    );
  }

  List<Widget> _buildTabViews() {
    List<Widget> views = [];
    if (widget.dataVerified == true) {
      views.add(ReviewListWidget(
        reviews: reviewController.reviewsByUserId!.photographer!,
        isPhotographer: true,
        userId: widget.userId!,
      ));
    }
    views.add(ReviewListWidget(
      reviews: reviewController.reviewsByUserId!.user!,
      isPhotographer: false,
      userId: widget.userId!,
    ));
    return views;
  }

  void _handleTabChange(int index) {
    setState(() {
      widget.selectedTab = widget.dataVerified == true ? index : 0;
      reviewController.reviews = widget.dataVerified == true && index == 0
          ? reviewController.allReviews!.photographer!
          : reviewController.allReviews!.user!;
    });
  }

  List<Map<String, String>> calculateReviewPercentages(
      List<Review> reviewList) {
    List<Map<String, String>> reviewsPercentage = [
      {"star": "5", "percentage": "0"},
      {"star": "4", "percentage": "0"},
      {"star": "3", "percentage": "0"},
      {"star": "2", "percentage": "0"},
      {"star": "1", "percentage": "0"},
    ];

    for (var i = 0; i < reviewList.length; i++) {
      var star = AuthController().isVerifiedPhotographer
          ? reviewList[i].rating.toString()
          : reviewList[i].photographerRating.toString();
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
      var starReviews = reviewList
          .where((r) =>
              (AuthController().isVerifiedPhotographer
                  ? r.rating.toString()
                  : r.photographerRating.toString()) ==
              star)
          .toList();
      var starReviewsCount = starReviews.length;
      var starReviewsPercentage = (starReviewsCount / totalReviews) * 100;
      reviewsPercentage
          .where((element) => element["star"] == star)
          .first["percentage"] = starReviewsPercentage.toStringAsFixed(0);
    }
    return reviewsPercentage;
  }
}

// Create separate files for these widgets
class RatingBarWidget extends StatelessWidget {
  final double rating;

  const RatingBarWidget({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    // print(rating);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: RatingBar(
        initialRating: rating,
        minRating: 1,
        direction: Axis.horizontal,
        allowHalfRating: true,
        itemCount: 5,
        itemSize: 50,
        itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
        onRatingUpdate: (rating) {},
        ratingWidget: RatingWidget(
          full: const Icon(Icons.star, color: ColorConsts.kPendingButtonColor),
          empty: const Icon(Icons.star_border, color: ColorConsts.kExtraColor),
          half: const Icon(Icons.star_half,
              color: ColorConsts.kPendingButtonColor),
        ),
      ),
    );
  }
}

class RatingDivisionWidget extends StatelessWidget {
  final List<Map<String, String>> reviewsPercentage;

  const RatingDivisionWidget({super.key, required this.reviewsPercentage});

  @override
  Widget build(BuildContext context) {
    print(reviewsPercentage);
    return Column(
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
}

class ReviewListWidget extends StatelessWidget {
  final List<Review> reviews;
  final bool isPhotographer;
  final String userId;

  const ReviewListWidget({
    super.key,
    required this.reviews,
    required this.isPhotographer,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    print("mnjhbvgcfvhjio ${ProfileController().isMe(int.parse(userId))}");
    if (reviews.isEmpty) {
      return Center(
        child: Text(
          ProfileController().isMe(int.parse(userId)) == true
              ? "You don't have any reviews at the moment"
              : isPhotographer
                  ? "This photographer has no reviews at the moment"
                  : "This user has no reviews at the moment",
          style: AppStyles.h10LightBold(
            color: const Color.fromARGB(255, 180, 179, 179),
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: reviews.length,
      itemBuilder: (context, i) {
        return reviewCard(reviews[i], isPhotographer);
      },
    );
  }
}
