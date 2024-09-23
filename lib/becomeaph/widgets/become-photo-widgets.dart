import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/widgets/reused-widgets.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:shimmer/shimmer.dart';

class BecomePhotographerReusedWidgets {
  String checklistString = 'Complete these steps to become a photographer';
  Widget getImage(double height) {
    ProfileController profileController = Get.find();
    PackagesController packagesController = Get.find();

    return Obx(() {
      String s = '';
      int trueConditions = 0;

      bool profileCompleted =
          profileController.profile.value.profileImage != "" &&
              profileController.profile.value.coverImage != "" &&
              profileController.profile.value.firstName != "" &&
              profileController.profile.value.lastName != "" &&
              profileController.profile.value.homeLocation != "" &&
              profileController.profile.value.about != "";

      bool portfolioNotEmpty =
          profileController.portfolioController.portfolio.isNotEmpty;
      bool cardAttached = profileController.profile.value.cardAttached ?? false;
      bool packagesNotEmpty = packagesController.packages.isNotEmpty;

      if (profileCompleted) trueConditions++;
      if (portfolioNotEmpty) trueConditions++;
      if (cardAttached) trueConditions++;
      if (packagesNotEmpty) trueConditions++;

      if (trueConditions == 4) {
        s = 'assets/charts/checklist_100.png';
      } else if (trueConditions == 3) {
        s = 'assets/charts/checklist_75.png';
      } else if (trueConditions == 2) {
        s = 'assets/charts/checklist_50.png';
      } else if (trueConditions == 1) {
        s = 'assets/charts/checklist_25.png';
      } else if (trueConditions == 0) {
        s = 'assets/charts/checklist_0.png';
      }

      return Column(
        children: [
          Container(
            height: height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(s),
                fit: BoxFit.fitHeight,
              ),
            ),
          ),
          SizedBox(
            width: 243,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Text('0',
                      style: AppStyles.h10(
                          color: ColorConsts.kHeadingsAndLogosColor)),
                ),
                Text(
                  'Complete',
                  style:
                      AppStyles.h10SemiBold(color: ColorConsts.kBodyTextColor),
                ),
                Text('100',
                    style: AppStyles.h10(
                        color: ColorConsts.kHeadingsAndLogosColor)),
              ],
            ),
          ),
        ],
      );
    });
  }

  getError() {
    BecomePhotographerController becomePhotographerController = Get.find();
    return becomePhotographerController.error.value != ""
        ? Container(
            padding: const EdgeInsets.only(bottom: 10),
            child: InfoWidget(
              content: becomePhotographerController.error.value,
              type: becomePhotographerController.isError.value == true
                  ? AppString.error
                  : AppString.success,
            ),
          )
        : const SizedBox.shrink();
  }

  Widget getCheckBox(
      {String? text, bool? complete, Function? onPressed, bool isWeb = false}) {
    ProfileController profileController = Get.find();
    PackagesController packagesController = Get.find();
    return TextButton(
      onPressed: () {
        profileController.error.value = "";
        packagesController.error.value = '';
        profileController.portfolioController.error.value = "";
        onPressed!();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            width: isWeb ? 0 : 20,
          ),
          SvgPicture.asset(
            complete == true
                ? 'assets/icons/checkbox.svg'
                : 'assets/icons/checkbox_unchecked.svg',
            height: 25,
            width: 27,
          ),
          const SizedBox(width: 16),
          Text(text!,
              style: isWeb
                  ? AppStyles.bodyLarge(
                      color: ColorConsts.kHeadingsAndLogosColor)
                  : AppStyles.bodySemiBold(
                      color: ColorConsts.kHeadingsAndLogosColor,
                    )),
          Text(' *',
              style: AppStyles.smallBodySemiBold(
                ColorConsts.kCancelButtonColor,
              )),
        ],
      ),
    );
  }

  Widget loadin() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Shimmer.fromColors(
          baseColor: Colors.black26,
          highlightColor: Colors.grey[300]!,
          child: Container(
            width: double.infinity,
            height: 30,
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(AlignmentConstants.borderRadius),
              ),
            ),
          ),
        ),
      );
}
