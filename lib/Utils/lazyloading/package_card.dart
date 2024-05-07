import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget shimmerPackageCard(BuildContext context) {
  return Shimmer.fromColors(
    baseColor: ColorConsts.kCardsColor,
    highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
    direction: ShimmerDirection.ltr,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
          vertical: AlignmentConstants.spaceBetweenCards),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
              color: ColorConsts.kCardsColor.withOpacity(0.5),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    color: ColorConsts.kCardsColor.withOpacity(0.5),
                  ),
                ),
                Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    color: ColorConsts.kCardsColor.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    color: ColorConsts.kCardsColor.withOpacity(0.5),
                  ),
                ),
                Container(
                  height: 20,
                  width: 100,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    color: ColorConsts.kCardsColor.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            height: 10,
          ),
        ],
      ),
    ),
  );
}
