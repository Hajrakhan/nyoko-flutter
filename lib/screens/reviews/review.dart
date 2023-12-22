import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';
import 'package:provider/provider.dart';

class ReviewsScreen extends StatefulWidget {
  //optional user id to get reviews for a specific user
  final String? userId;
  const ReviewsScreen({super.key, this.userId});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  List<Review> reviews = [];
  int count = 0;
  double avrage = 0.0;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(int.parse(widget.userId!))
        .then((value) {
      setState(() {
        avrage = value[0];
        count = value[1];
        loading = false;
      });
    });
    Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsByUserId(int.parse(widget.userId!))
        .then((value) {
      setState(() {
        reviews = value;
        loading = false;
      });
    });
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

    for (var i = 0; i < reviews.length; i++) {
      var star = reviews[i].rating.toString();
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
      var totalReviews = reviews.length;
      var starReviews =
          reviews.where((r) => r.rating.toString() == star).toList();
      var starReviewsCount = starReviews.length;
      var starReviewsPercentage = (starReviewsCount / totalReviews) * 100;
      reviewsPercentage
          .where((element) => element["star"] == star)
          .first["percentage"] = starReviewsPercentage.toStringAsFixed(0);
    }

    print(reviewsPercentage);

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 18),
                      child: Text("Average Rating",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: RatingBar(
                        initialRating: avrage,
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: true,
                        itemCount: 5,
                        itemSize: 50,
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 4.0),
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
                                      .where(
                                          (element) => element["star"] == "5")
                                      .isEmpty
                                  ? 0.0
                                  : double.parse(reviewsPercentage
                                          .where((element) =>
                                              element["star"] == "5")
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
                                      .where(
                                          (element) => element["star"] == "5")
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
                                      .where(
                                          (element) => element["star"] == "4")
                                      .isEmpty
                                  ? 0.0
                                  : double.parse(reviewsPercentage
                                          .where((element) =>
                                              element["star"] == "4")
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
                                      .where(
                                          (element) => element["star"] == "4")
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
                                      .where(
                                          (element) => element["star"] == "3")
                                      .isEmpty
                                  ? 0.0
                                  : double.parse(reviewsPercentage
                                          .where((element) =>
                                              element["star"] == "3")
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
                                      .where(
                                          (element) => element["star"] == "3")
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
                                      .where(
                                          (element) => element["star"] == "2")
                                      .isEmpty
                                  ? 0.0
                                  : double.parse(reviewsPercentage
                                          .where((element) =>
                                              element["star"] == "2")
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
                                      .where(
                                          (element) => element["star"] == "2")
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
                                      .where(
                                          (element) => element["star"] == "1")
                                      .isEmpty
                                  ? 0.0
                                  : double.parse(reviewsPercentage
                                          .where((element) =>
                                              element["star"] == "1")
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
                                      .where(
                                          (element) => element["star"] == "1")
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text("$count Reviews".toUpperCase(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: ColorConsts.kBodyTextColor,
                          )),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        children: [
                          for (var i = 0; i < reviews.length; i++)
                            reviewCard(reviews[i])
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
