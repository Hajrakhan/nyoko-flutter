import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerNotification extends StatelessWidget {
  const ShimmerNotification({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: ColorConsts.kCardsColor,
      highlightColor: ColorConsts.kBodyTextColor.withOpacity(0.3),
      direction: ShimmerDirection.ltr,
      child: Container(
        width: double.infinity,
        height: 50,
        margin: const EdgeInsets.only(right: 0, top: 5, bottom: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: ColorConsts.kCardsColor.withOpacity(0.5),
              child: const Icon(
                Icons.notifications,
                color: Colors.white,
                size: 15,
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Container(
              height: 20,
              margin: const EdgeInsets.only(top: 5),
              width: MediaQuery.of(context).size.width * 0.63,
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
                color: ColorConsts.kCardsColor.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
