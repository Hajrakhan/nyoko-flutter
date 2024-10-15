import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/become-photo-controller.dart';

class AddIdCard {
  String uploadIdCardString = 'Add your ID card';

  view(context, isWeb, Function onPressed, Function uploadIdCard) {
    BecomePhotographerController controller = Get.find();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment:
            isWeb ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          ReusedWidgets.headingWidget(uploadIdCardString),
          const SizedBox(height: 10),
          Center(
            child: Text(
                'Ensure your ID card is included for documentation and verification purposes. This helps us check that you are really you.',
                textAlign: isWeb ? TextAlign.center : TextAlign.start,
                style: AppStyles.smallBody(ColorConsts.kBodyTextColor)),
          ),
          const SizedBox(height: 20),
          controller.profileController.error.value != ""
              ? Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InfoWidget(
                    content: controller.profileController.error.value,
                    type: controller.profileController.isError.value == true
                        ? AppString.error
                        : AppString.success,
                  ),
                )
              : const SizedBox.shrink(),
          const SizedBox(height: 10),
          Obx(() => Stack(
                children: [
                  controller.nationalId.value != ""
                      ? GestureDetector(
                          onTap: () => uploadIdCard(),
                          child: kIsWeb
                              ? Container(
                                  height: 250,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Image.network(
                                    controller.nationalId.value,
                                    fit: BoxFit.fitWidth,
                                  ),
                                )
                              : Container(
                                  height: 250,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: DecorationImage(
                                      image: FileImage(
                                          File(controller.nationalId.value)),
                                      fit: BoxFit.fitWidth,
                                    ),
                                  ),
                                ),
                        )
                      : controller.profileController.profile.value.idCard !=
                                  "" &&
                              controller
                                      .profileController.profile.value.idCard !=
                                  null
                          ? GestureDetector(
                              onTap: () => uploadIdCard(),
                              child: Container(
                                  height: 250,
                                  width: double.infinity,
                                  child: CachedNetworkImage(
                                      fit: BoxFit.fitWidth,
                                      imageUrl: controller.profileController
                                          .profile.value.idCard!)),
                            )
                          : Container(
                              height: 250,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(
                                  image: controller.nationalId.value == ''
                                      ? const AssetImage(
                                          'assets/idacrd-placeholder.png')
                                      : FileImage(
                                              File(controller.nationalId.value))
                                          as ImageProvider,
                                  fit: BoxFit.fitWidth,
                                ),
                              ),
                            ),
                ],
              )),
          const SizedBox(height: 20),
          buttonCustom(
              context: context,
              title: controller.nationalId.value != "" ||
                      controller.profileController.profile.value.idCard != null
                  ? "Next"
                  : "Upload ID Card",
              onPressed: () => onPressed()),
          const SizedBox(
            height: 30,
          )
        ],
      ),
    );
  }
}
