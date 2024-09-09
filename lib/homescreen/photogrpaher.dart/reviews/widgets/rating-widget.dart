import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';

class RatingWidgets {
  static Widget app({int? totalReviews, String? rating}) {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          size: 16,
          color: ColorConsts.kPendingButtonColor,
        ),
        const SizedBox(width: 5),
        Text(
          '$rating ($totalReviews)',
          style: const TextStyle(
            fontSize: 12,
            fontFamily: kFontFamily,
            color: ColorConsts.kHeadingsAndLogosColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  static Widget web({String? rating}) {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          size: 16,
          color: ColorConsts.kPendingButtonColor,
        ),
        const SizedBox(width: 5),
        Text(rating!, style: WebStyles.h5()),
      ],
    );
  }
}
