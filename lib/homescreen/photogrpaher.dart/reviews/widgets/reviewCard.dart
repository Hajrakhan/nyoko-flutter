import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/reused-widgets/default_user_icon.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:readmore/readmore.dart';

import '../../../../Utils/consts/color_consts.dart';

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
                if (asPhotographer == true)
                  review.userId!.profilePhoto == null
                      ? defaultUserIcon(
                          size: 35,
                        )
                      : CircleAvatar(
                          radius: 35,
                          backgroundImage: NetworkImage(review
                                  .userId!.profilePhoto ??
                              'https://www.pngitem.com/pimgs/m/146-1468479_my-profile-icon-blank-profile-picture-circle-hd.png'),
                        )
                else
                  review.photographerId!.profilePhoto == null
                      ? defaultUserIcon(
                          size: 35,
                        )
                      : CircleAvatar(
                          radius: 35,
                          backgroundImage: NetworkImage(review
                                  .photographerId!.profilePhoto ??
                              'https://www.pngitem.com/pimgs/m/146-1468479_my-profile-icon-blank-profile-picture-circle-hd.png'),
                        ),
                const SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        asPhotographer == true
                            ? '${review.userId!.firstName} ${review.userId!.lastName}'
                                .capitalize!
                            : '${review.photographerId!.firstName} ${review.photographerId!.lastName}'
                                .capitalize!,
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
