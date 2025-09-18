import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

class UserCardLazyLoading {
  static Widget web(context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.73,
      width: double.infinity,
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 50),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // Adjusted to fit more cards per row
          mainAxisSpacing: 16.0,
          crossAxisSpacing: 16.0,
          childAspectRatio: 4 / 3, // Adjusted for a more compact card
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: ColorConsts.kBackgroundColor,
            highlightColor: ColorConsts.kCardsColor,
            child: Container(
              margin: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards,
              ),
              height: 200,
              width: 300,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget app() {
    return Shimmer.fromColors(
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
  }
}
