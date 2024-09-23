import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:shimmer/shimmer.dart';

class PackagesWidgets {
  static Widget pkgCoverButton(BuildContext context, Function() onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: AlignmentConstants.packageImageHeight,
        margin: const EdgeInsets.symmetric(vertical: 10),
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          //dash border
          border: Border.all(
              color: ColorConsts.kCardsColor,
              width: 2,
              style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.add_box_outlined,
              color: ColorConsts.kAcceptButtonColor,
              size: AlignmentConstants.plusIconSize,
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              'Add Cover Image',
              style: TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 15,
                fontFamily: kFontFamily,
              ),
            ),
            SizedBox(
              height: 7,
            ),
            Text(
              'This image will be displayed on your package.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 14,
                fontFamily: kFontFamily,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget coverImage(int index) {
    PackagesController packagesController = Get.find();

    return Hero(
      tag:
          'packageImage${packagesController.packages[index].bookingItem?.coverImage}',
      child: CachedNetworkImage(
        imageUrl:
            packagesController.packages[index].bookingItem?.coverImage ?? "",
        placeholder: (context, url) => Center(
          child: Shimmer.fromColors(
            baseColor: Colors.black,
            highlightColor: Colors.grey,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.4,
              child: const Icon(
                Icons.image,
                size: 50,
              ),
            ),
          ),
        ),
        imageBuilder: (context, imageProvider) => Container(
          height: MediaQuery.of(context).size.height * 0.4,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            image: DecorationImage(
              image: imageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
