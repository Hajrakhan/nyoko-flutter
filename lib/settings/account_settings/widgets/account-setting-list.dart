import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AccountSettinWidgets {
  settingsList(context) {
    return Container(
      child: Obx(() => Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(child: WebReusedWidgets.headingWidget("Account")),
              const SizedBox(
                height: 20,
              ),
              if (AuthController().isVerifiedPhotographer)
                listTile(
                    number: 0,
                    title: "Revenue",
                    iconPath: AppIcons.emailIcon,
                    onTap: () {}),
              listTile(
                  number: 1,
                  title: "Change Email Address",
                  iconPath: AppIcons.emailIcon,
                  onTap: () {}),
              listTile(
                  number: 2,
                  title: "Change Password",
                  iconPath: AppIcons.passwordIcon,
                  onTap: () {}),
              listTile(
                  number: 3,
                  title: "Change Username",
                  iconPath: AppIcons.usernameIcon,
                  onTap: () {}),
              listTile(
                  number: 4,
                  title: "Change Currency",
                  iconPath: AppIcons.currencyIcon,
                  onTap: () {}),
              listTile(
                  number: 5,
                  title: "Blocked",
                  iconPath: AppIcons.blockIcon,
                  onTap: () {}),
              listTile(
                  number: 6,
                  title: "Delete Account",
                  iconPath: AppIcons.deleteIcon,
                  onTap: () {}),
            ],
          )),
    );
  }

  Widget listTile({
    title,
    iconPath,
    int? number,
    required Function() onTap,
  }) {
    AccountController accountController = Get.find();
    return InkWell(
      onTap: () {
        accountController.restartController();

        accountController.isSelected.value = number!;
      },
      child: Row(
        children: [
          SvgPicture.asset(
            iconPath!,
            height: 20,
            fit: BoxFit.fitWidth,
            allowDrawingOutsideViewBox: true,
          ),
          const SizedBox(
            width: 10,
          ),
          Container(
              padding: const EdgeInsets.only(
                bottom: 3,
              ),
              decoration: number == accountController.isSelected.value
                  ? const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      width: 1.0, // This would be the width of the underline
                    )))
                  : null,
              margin: const EdgeInsets.symmetric(vertical: 7),
              child: Text(title!,
                  style: WebStyles.h6Bold(
                      color: number == accountController.isSelected.value
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.kBodyTextColor))),
        ],
      ),
    );
  }
}
