import 'package:flutter/material.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:readmore/readmore.dart';

import '../../../Utils/consts/color_consts.dart';

Widget reviewCard(Review review) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: ColorConsts.kCardsColor,
      borderRadius: BorderRadius.circular(10),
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
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(review.userId!.profilePhoto ??
                      'https://www.pngitem.com/pimgs/m/146-1468479_my-profile-icon-blank-profile-picture-circle-hd.png'),
                ),
                const SizedBox(
                  width: 10,
                ),
                Column(
                  children: [
                    Text(
                      '${review.userId!.firstName} ${review.userId!.lastName}',
                      style: const TextStyle(
                          fontSize: 16,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w800,
                          color: ColorConsts.kTextColor),
                    ),
                    Text(
                      dateConverter(review.created!),
                      style: const TextStyle(
                          fontSize: 16,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w400,
                          color: ColorConsts.kTextColor),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.yellow,
                ),
                const SizedBox(
                  width: 5,
                ),
                Text(
                  review.rating.toString(),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ColorConsts.kTextColor),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        ReadMoreText(
          review.review!,
          trimLines: 3,
          colorClickableText: ColorConsts.kCardsColor,
          trimMode: TrimMode.Line,
          trimCollapsedText: 'Show more',
          trimExpandedText: 'Show less',
          style: const TextStyle(
              fontSize: 16,
              fontFamily: kFontFamily,
              fontWeight: FontWeight.w400,
              color: ColorConsts.kTextColor),
        ),
      ],
    ),
  );
}
