import 'package:flutter/material.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/models/review.dart';
import 'package:qap/screens/location/controller/location_controller.dart';

class ReviewSummaryCard extends StatelessWidget {
  final ReviewSummary summary;
  final bool isTablet;
  LocationController locationController;
  ReviewSummaryCard({
    Key? key,
    required this.locationController,
    required this.summary,
    required this.isTablet,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 24 : 14),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorConsts.kBodyTextColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Rating
          Row(
            children: [
              _buildStarRating(
                  double.parse(locationController.getRating()), isTablet),
              const SizedBox(width: 12),
              Text(
                locationController.getRating(),
                style: TextStyle(
                  fontSize: isTablet ? 32 : 24,
                  fontWeight: FontWeight.bold,
                  color: ColorConsts.kTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'out of 5',
                style: TextStyle(
                  fontSize: isTablet ? 18 : 14,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Rating Distribution
          _buildRatingDistribution(isTablet),
        ],
      ),
    );
  }

  Widget _buildStarRating(double rating, bool isTablet) {
    return Row(
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isFilled = starIndex <= rating;
        final isHalfFilled = starIndex - 0.5 <= rating && starIndex > rating;

        return Icon(
          isFilled
              ? Icons.star
              : isHalfFilled
                  ? Icons.star_half
                  : Icons.star_border,
          color: Colors.amber,
          size: isTablet ? 28 : 20,
        );
      }),
    );
  }

  Widget _buildRatingDistribution(bool isTablet) {
    return Column(
      children: List.generate(5, (index) {
        final rating = 5 - index;
        final count = summary.ratingDistribution[rating] ?? 0;
        final percentage = locationController.totalReviews() > 0
            ? (count / locationController.totalReviews()) * 100
            : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                '$rating',
                style: TextStyle(
                  fontSize: isTablet ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  color: ColorConsts.kTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.star,
                color: Colors.amber,
                size: isTablet ? 20 : 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: isTablet ? 12 : 8,
                  decoration: BoxDecoration(
                    color: ColorConsts.kBodyTextColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: isTablet ? 14 : 12,
                  color: ColorConsts.kBodyTextColor,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
