import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:shimmer/shimmer.dart';

class PackagesWidgets {
  static Widget pkgCoverButton(BuildContext context, Function() onTap,
      {isWeb = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: AlignmentConstants.packageImageHeight,
        margin: EdgeInsets.symmetric(vertical: isWeb == true ? 0 : 10),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/addicon.svg',
              height: 30,
            ),
            const SizedBox(
              height: 10,
            ),
            const Text(
              'Add Cover Image',
              style: TextStyle(
                color: ColorConsts.kHeadingsAndLogosColor,
                fontSize: 15,
                fontFamily: kFontFamily,
              ),
            ),
            const SizedBox(
              height: 7,
            ),
            const Text(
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
            borderRadius: const BorderRadius.all(
              Radius.circular(AlignmentConstants.borderRadius),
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

  Widget createpkgButton(BuildContext context, Function() onPressedbtn) {
    return TextButton(
      onPressed: onPressedbtn,
      style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
              vertical: AlignmentConstants.spaceBetweenCards),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      child: Container(
        height: 200,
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/addicon.svg',
              height: 30,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 20, bottom: 10),
              child: Text(
                'Add Package',
                style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontSize: 15,
                  fontFamily: kFontFamily,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
