import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AdminMyAppBar extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.find();
  bool isLoggedIn;
  AdminMyAppBar({super.key, this.isLoggedIn = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: 5,
            bottom: 5,
            left: AlignmentConstants.getHorizontalPaddingWeb(context),
            right: AlignmentConstants.getHorizontalPaddingWeb(context),
          ),
          child: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 0.0,
            backgroundColor: Colors.black,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InkWell(
                    onTap: () {
                      settingController.isSelected.value = 0;
                      if (isLoggedIn == true) {
                        GoRouter.of(context)
                            .pushReplacement('/${AppRoutes.adminHome}');
                      } else {
                        GoRouter.of(context)
                            .pushReplacement('/${AppRoutes.loginScreen}');
                      }
                    },
                    child: Text(AppString.appName,
                        style: WebStyles.h4BoldInter())),
              ],
            ),
            actions: isLoggedIn == true
                ? [
                    actionButton('Logout', () async {
                      await AuthController().logout(context);
                    }, 1),
                  ]
                : [],
          ),
        ),
        const Divider(
          color: ColorConsts.kCardsColor,
          thickness: 1,
          height: 0,
        ),
      ],
    );
  }

  Widget actionButton(String text, Function onPressed, int? index) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () {
        settingController.isSelected.value = index!;
        if (ProfileController().ableToRequest == true) {
          settingController.isProfileSubmittedForApproval();
        }
        onPressed();
      },
      child: Text(text,
          style: settingController.isSelected.value == index
              ? WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)
              : WebStyles.h6(color: ColorConsts.kBodyTextColor)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
