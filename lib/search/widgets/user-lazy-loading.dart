import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget userCardLazyLoading() => Shimmer.fromColors(
      baseColor: ColorConsts.kBackgroundColor,
      highlightColor: ColorConsts.kCardsColor,
      child: Column(
        children: [
          //search bar like skeleton
          Container(
            margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards,
            ),
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards,
            ),
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius:
                  BorderRadius.circular(AlignmentConstants.borderRadius),
            ),
          ),
        ],
      ),
    );
