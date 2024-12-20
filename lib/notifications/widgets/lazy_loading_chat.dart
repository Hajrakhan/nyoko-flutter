import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget chatLazyLoading() {
  return Column(
    children: [
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Container(
        margin: const EdgeInsets.symmetric(
            vertical: AlignmentConstants.spaceBetweenCards),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConsts.kHeadingsAndLogosColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: double.infinity,
                    height: 10,
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
