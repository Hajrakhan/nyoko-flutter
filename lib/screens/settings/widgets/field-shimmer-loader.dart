import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget textFieldLoading() {
  return Container(
    width: double.infinity,
    height: 50,
    decoration: BoxDecoration(
      color: ColorConsts.kCardsColor,
      borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
    ),
    child: Shimmer.fromColors(
        baseColor: Colors.black26,
        highlightColor: Colors.grey[700]!,
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: const BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius),
            ),
          ),
        )),
  );
}
