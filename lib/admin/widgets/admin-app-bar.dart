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
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AdminMyAppBar extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.find();
  bool isWeb;
  String? title;

  AdminMyAppBar({super.key, required this.isWeb, this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isWeb
                  ? AlignmentConstants.getHorizontalPaddingWeb(context)
                  : title != ""
                      ? 20
                      : 0),
          child: AppBar(
              automaticallyImplyLeading: false,
              leading: isWeb
                  ? null
                  : title == ""
                      ? backButton(context)
                      : null,
              titleSpacing: 0.0,
              centerTitle: false,
              backgroundColor: ColorConsts.kBackgroundColor,
              title: isWeb
                  ? InkWell(
                      onTap: () {
                        GoRouter.of(context).go('/${AppRoutes.adminHome}');
                      },
                      child: Text(AppString.appName,
                          style: WebStyles.h4BoldInter()))
                  : SettingsReusedWidgets.headingCommon(title!),
              actions: [
                if (isWeb)
                  actionButton('Photographers', () {
                    GoRouter.of(context).go('/${AppRoutes.adminPhotographers}');
                  }, 1),
                if (isWeb)
                  actionButton('Users', () {
                    GoRouter.of(context).go('/${AppRoutes.adminUsers}');
                  }, 1),
                PopupMenuButton<int>(
                    offset: const Offset(0, 60),
                    color: ColorConsts.kCardsColor,
                    icon: Icon(
                      isWeb ? Icons.more_horiz : Icons.more_vert,
                      color: ColorConsts.kHeadingsAndLogosColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                    ),
                    itemBuilder: (BuildContext context) {
                      return [
                        if (!isWeb)
                          popupMenuItem(
                              text: 'Approval Requests',
                              icon: Icons.pending_outlined,
                              onPressed: () async {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.adminHome}');
                              }),
                        if (!isWeb)
                          popupMenuItem(
                              text: 'Users',
                              iconPath: AppIcons.profileIconsvg,
                              onPressed: () async {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.adminUsers}');
                              }),
                        if (!isWeb)
                          popupMenuItem(
                              text: 'Photographers',
                              iconPath: AppIcons.profileIconsvg,
                              onPressed: () async {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.adminPhotographers}');
                              }),
                        popupMenuItem(
                            text: 'Logout',
                            iconPath: AppIcons.logoutIcon,
                            onPressed: () async {
                              Get.find<AuthController>().isLoggedIn.value =
                                  false;

                              await AuthController().logout(context);
                            }),
                      ];
                    }),
              ]),
        ),
      ],
    );
  }

  Widget actionButton(String text, Function onPressed, int? index,
      {bool anyNew = false}) {
    SettingController settingController = Get.find();

    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () {
        settingController.isSelected.value = index!;

        onPressed();
      },
      child: Stack(
        children: [
          Container(
            margin: EdgeInsets.only(right: 10),
            child: Text(text,
                style: settingController.isSelected.value == index
                    ? WebStyles.h6Bold(
                        color: ColorConsts.kHeadingsAndLogosColor)
                    : WebStyles.h6(color: ColorConsts.kBodyTextColor)),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<int> popupMenuItem({
    String? text,
    String? iconPath,
    IconData? icon,
    Function? onPressed,
  }) {
    return PopupMenuItem<int>(
        onTap: () {
          settingController.isSelected.value = 4;
          if (ProfileController().ableToRequest == true) {
            settingController.isProfileSubmittedForApproval();
          }

          onPressed!();
        },
        height: 0,
        padding: const EdgeInsets.only(left: 20, bottom: 2, top: 2),
        value: 1,
        child: Row(
          children: [
            iconPath == null
                ? Icon(
                    icon,
                    size: 15,
                    color: ColorConsts.kBodyTextColor,
                  )
                : SvgPicture.asset(
                    iconPath,
                    height: 15,
                    fit: BoxFit.fitWidth,
                    allowDrawingOutsideViewBox: true,
                  ),
            const SizedBox(
              width: 5,
            ),
            Text(
              text!,
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
            ),
          ],
        ));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
