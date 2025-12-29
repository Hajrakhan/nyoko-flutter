import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/location/controller/review_controller.dart';

class RatingDisplay extends StatelessWidget {
  RatingDisplay({super.key, required this.isTablet});
  final bool isTablet;
  final ReviewController reviewController = Get.put(ReviewController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (reviewController.reviewSummary.value != null) {
        return Row(
          children: [
            Icon(
              Icons.star,
              color: Colors.amber,
              size: isTablet ? 24 : 20,
            ),
            const SizedBox(width: 4),
            Text(
              reviewController.reviewSummary.value!.averageRating
                  .toStringAsFixed(1),
              style: TextStyle(
                fontSize: isTablet ? 20 : 16,
                fontWeight: FontWeight.bold,
                color: ColorConsts.kTextColor,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '(${reviewController.reviewSummary.value!.totalReviews})',
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: ColorConsts.kBodyTextColor,
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }
}
