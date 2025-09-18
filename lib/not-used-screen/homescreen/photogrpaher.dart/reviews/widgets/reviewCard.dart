import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:readmore/readmore.dart';

import '../../../../../Utils/consts/color_consts.dart';

Widget reviewCard(Review review, bool asPhotographer) {
  return Container(
    padding: const EdgeInsets.symmetric(
        horizontal: AlignmentConstants.paddingInsideCards, vertical: 18),
    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      border: Border.all(color: ColorConsts.kCardsColor, width: 1),
    ),
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(minHeight: 100),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                defaultUserIcon(
                  size: 35,
                ),
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        AuthController().getMyId() == review.userId!.id
                            ? asPhotographer == true
                                ? '${review.userId!.firstName}'.capitalize!
                                : '${review.photographerId!.firstName}'
                                    .capitalize!
                            : "QPC",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        dateConverter(review.created!),
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w400,
                          color: ColorConsts.darkGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: ColorConsts.kPendingButtonColor,
                ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  asPhotographer == true
                      ? review.rating!.toStringAsFixed(1)
                      : review.photographerRating!.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(
          height: 26,
        ),
        ReadMoreText(
          asPhotographer ? review.review! : review.reviewReply!,
          trimLines: 3,
          colorClickableText: ColorConsts.kCardsColor,
          trimMode: TrimMode.Line,
          trimCollapsedText: 'Show more',
          trimExpandedText: 'Show less',
          style: const TextStyle(
            fontSize: 14,
            fontFamily: kFontFamily,
            fontWeight: FontWeight.w400,
            color: ColorConsts.kBodyTextColor,
          ),
        ),
      ],
    ),
  );
}
