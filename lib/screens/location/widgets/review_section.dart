import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/screens/location/controller/review_controller.dart';
import 'package:nyoko/screens/location/widgets/review_card.dart';
import 'package:nyoko/screens/location/widgets/review_summary_card.dart';
import 'package:nyoko/screens/location/widgets/add_review_dialog.dart';
import 'package:nyoko/splash/auth_controller.dart';

class ReviewSection extends StatelessWidget {
  final String locationId;
  final String? googlePlacesId;

  const ReviewSection({
    Key? key,
    required this.locationId,
    this.googlePlacesId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ReviewController controller = Get.put(ReviewController());
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    // Initialize reviews when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchReviews(locationId, googlePlacesId: googlePlacesId);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Reviews Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reviews',
              style: TextStyle(
                fontSize: isTablet ? 28 : 24,
                fontWeight: FontWeight.bold,
                color: ColorConsts.kTextColor,
              ),
            ),
            Row(
              children: [
                // Add Review Button (only show if user is logged in)
                // Rating display
                Obx(() {
                  if (controller.reviewSummary.value != null) {
                    return Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: isTablet ? 24 : 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          controller.reviewSummary.value!.averageRating
                              .toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: ColorConsts.kTextColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${controller.reviewSummary.value!.totalReviews})',
                          style: TextStyle(
                            fontSize: isTablet ? 16 : 14,
                            color: ColorConsts.kBodyTextColor,
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ],
        ),

        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          Obx(() {
            final authController = Get.find<AuthController>();
            if (authController.isLoggedIn.value &&
                !controller.localReviews
                    .map((e) => e.userId)
                    .contains(authController.getUserId.toString())) {
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _showAddReviewDialog(context, locationId, googlePlacesId),
                  icon: Icon(
                    Icons.add,
                    size: isTablet ? 18 : 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    'Add Review',
                    style: TextStyle(
                      fontSize: isTablet ? 14 : 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConsts.blueColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 16 : 12,
                      vertical: isTablet ? 12 : 8,
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ]),
        const SizedBox(height: 8),

        // Review Summary Card
        Obx(() {
          if (controller.reviewSummary.value != null) {
            return ReviewSummaryCard(
              summary: controller.reviewSummary.value!,
              isTablet: isTablet,
            );
          }
          return const SizedBox.shrink();
        }),

        const SizedBox(height: 20),

        // Review Tabs
        _buildReviewTabs(controller, isTablet),

        // Reviews List
        Obx(() {
          if (controller.isLoading.value) {
            return const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(
                child: CircularProgressIndicator(
                  color: ColorConsts.blueColor,
                ),
              ),
            );
          }

          if (controller.error.value.isNotEmpty) {
            return Center(
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: ColorConsts.kCancelButtonColor,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.error.value,
                    style: TextStyle(
                      color: ColorConsts.kCancelButtonColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.fetchReviews(locationId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConsts.blueColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          final filteredReviews = controller.getFilteredReviews();

          if (filteredReviews.isEmpty) {
            return const Center(
                child: Padding(
              padding: EdgeInsets.only(top: 30),
              child: Column(
                children: [
                  Icon(
                    Icons.reviews_outlined,
                    color: ColorConsts.kBodyTextColor,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reviews found',
                    style: TextStyle(
                      color: ColorConsts.kBodyTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ));
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredReviews.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return ReviewCard(
                review: filteredReviews[index],
                isTablet: isTablet,
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildReviewTabs(ReviewController controller, bool isTablet) {
    final tabs = ['all', 'app', 'google', 'tripadvisor'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          return Obx(() {
            final isSelected = controller.selectedTab.value == tab;
            return Container(
              margin: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => controller.changeTab(tab),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 20 : 16,
                    vertical: isTablet ? 12 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConsts.blueColor
                        : ColorConsts.kInputFieldColor,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSelected
                          ? ColorConsts.blueColor
                          : ColorConsts.kTextColor.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tab != 'all') ...[
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : ColorConsts.kTextColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getTabIcon(tab),
                            size: 10,
                            color: isSelected
                                ? ColorConsts.blueColor
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        controller.getTabDisplayName(tab),
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : ColorConsts.kTextColor,
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          });
        }).toList(),
      ),
    );
  }

  IconData _getTabIcon(String tab) {
    switch (tab) {
      case 'app':
        return Icons.phone_android;
      case 'google':
        return Icons.map;
      case 'tripadvisor':
        return Icons.travel_explore;
      default:
        return Icons.reviews;
    }
  }

  void _showAddReviewDialog(
      BuildContext context, String locationId, String? googlePlacesId) {
    showDialog(
      context: context,
      builder: (context) => AddReviewDialog(
        locationId: locationId,
        googlePlacesId: googlePlacesId,
      ),
    );
  }
}
