import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/location/controller/location_controller.dart';
import 'package:qap/screens/location/controller/review_controller.dart';
import 'package:qap/screens/location/widgets/review_card.dart';
import 'package:qap/screens/location/widgets/review_summary_card.dart';
import 'package:qap/screens/location/widgets/add_review_dialog.dart';
import 'package:qap/splash/auth_controller.dart';
import 'package:qap/backend/analytics.dart';

class ReviewSection extends StatelessWidget {
  final String locationId;
  final String? googlePlacesId;
  LocationController locationController;

  ReviewSection({
    Key? key,
    required this.locationId,
    required this.locationController,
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
                  if (locationController.getRating() != null) {
                    return Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: isTablet ? 24 : 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          locationController.getRating(),
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: ColorConsts.kTextColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${locationController.totalReviews()})',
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
                  onPressed: () {
                    Analytics.trackCustomEvent('review_add_button_click', 'review', metadata: {
                      'location_id': locationId,
                      'google_places_id': googlePlacesId,
                    });
                    _showAddReviewDialog(context, locationId, googlePlacesId);
                  },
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
              locationController: locationController,
              summary: controller.reviewSummary.value!,
              isTablet: isTablet,
            );
          }
          return const SizedBox.shrink();
        }),

        const SizedBox(height: 10),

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
                    onPressed: () {
                      Analytics.trackCustomEvent('review_fetch_retry', 'review', metadata: {
                        'location_id': locationId,
                        'google_places_id': googlePlacesId,
                        'error': controller.error.value,
                      });
                      controller.fetchReviews(locationId);
                    },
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
