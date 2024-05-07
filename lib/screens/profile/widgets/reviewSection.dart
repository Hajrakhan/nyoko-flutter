import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/consts/tab_bar_properties.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/screens/profile/widgets/profile.dart';
import 'package:nyoko/screens/reviews/review.dart';
import 'package:nyoko/screens/reviews/widgets/reviewCard.dart';

class ReviewSectionWidget extends StatefulWidget {
  ReviewSectionWidget({
    super.key,
    this.photographerProfile,
  });
  PhotographerFullProfile? photographerProfile;

  @override
  State<ReviewSectionWidget> createState() => _ReviewSectionWidgetState();
}

class _ReviewSectionWidgetState extends State<ReviewSectionWidget> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        reviewHeading(),
        ratingWidget(
          rating: selectedIndex == 0
              ? widget.photographerProfile!.totalRating.toString()
              : widget.photographerProfile!.totalRatingAsUser.toString(),
          totalReviews: selectedIndex == 0
              ? widget.photographerProfile!.totalReviews
              : widget.photographerProfile!.totalReviewsAsUser,
        ),
        const SizedBox(
          height: 20,
        ),
        Container(
          height: 470,
          child: ContainedTabBarView(
              initialIndex: selectedIndex,
              onChange: (index) {
                setState(() {
                  selectedIndex = index;
                });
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
                widget.photographerProfile!.reviews!.isNotEmpty
                    ? ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        itemCount:
                            widget.photographerProfile!.reviews!.length > 3
                                ? (3 + 1)
                                : widget.photographerProfile!.reviews!.length,
                        itemBuilder: (context, i) {
                          if (widget.photographerProfile!.reviews!.length > 3 &&
                              i == 3) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReviewsScreen(
                                          ratingAsUser: widget
                                              .photographerProfile!
                                              .totalRatingAsUser,
                                          totalReviewsAsUser: widget
                                              .photographerProfile!
                                              .totalReviewsAsUser,
                                          rating: widget
                                              .photographerProfile!.totalRating,
                                          totalReviews: widget
                                              .photographerProfile!
                                              .totalReviews,
                                          selectedTab: 0,
                                          userId: widget
                                              .photographerProfile!.id!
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
                                widget.photographerProfile!.reviews![i], true);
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
                widget.photographerProfile!.reviewsAsUser!.isNotEmpty
                    ? ListView.builder(
                        itemCount: widget.photographerProfile!.reviewsAsUser!
                                    .length >
                                3
                            ? (3 + 1)
                            : widget.photographerProfile!.reviewsAsUser!.length,
                        itemBuilder: (context, i) {
                          if (widget.photographerProfile!.reviewsAsUser!
                                      .length >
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
                                        ratingAsUser: widget
                                            .photographerProfile!
                                            .totalRatingAsUser,
                                        totalReviewsAsUser: widget
                                            .photographerProfile!
                                            .totalReviewsAsUser,
                                        userId: widget.photographerProfile!.id!
                                            .toString(),
                                        rating: widget
                                            .photographerProfile!.totalRating,
                                        totalReviews: widget
                                            .photographerProfile!.totalReviews,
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
                                widget.photographerProfile!.reviewsAsUser![i],
                                false);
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
