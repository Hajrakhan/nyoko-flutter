import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:shimmer/shimmer.dart';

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

Widget reviewLazyLoadin() => Shimmer.fromColors(
    baseColor: Colors.grey.withOpacity(0.5),
    highlightColor: Colors.grey.withOpacity(0.3),
    child: Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AlignmentConstants.paddingInsideCards, vertical: 18),
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        border: Border.all(color: ColorConsts.kCardsColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      constraints: const BoxConstraints(minHeight: 100),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: ColorConsts.kCardsColor,
                    child: Icon(
                      Icons.person,
                      color: Colors.black,
                      size: 25,
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '',
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          "",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: ColorConsts.kPendingButtonColor,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Text(
                    "",
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 26,
          ),
        ],
      ),
    ));
