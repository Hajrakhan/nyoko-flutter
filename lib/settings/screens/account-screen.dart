import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/account_settings/screens/blocked_users_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_email_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_password_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_username_screen.dart';
import 'package:nyoko/settings/account_settings/screens/change_currency.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/account_settings/screens/revenue.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.put(SettingController());
    return Scaffold(
      appBar: AppBar(
        leading: backButton((context)),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(
                  vertical: AlignmentConstants.spaceBetweenCards,
                ),
                child: const Text("Account",
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: ColorConsts.kHeadingsAndLogosColor,
                    )),
              ),
              SizedBox(
                height: 20,
              ),
              if (settingController.isPhotographer)
                settingTile(
                    title: 'Revenue',
                    icon: const Icon(
                      Icons.attach_money_outlined,
                      color: ColorConsts.kBodyTextColor,
                    ),
                    onTap: () {
                      Get.delete<AccountController>();

                      PersistentNavBarNavigator.pushNewScreen(context,
                          screen: const RevenueScreen());
                    }),
              if (settingController.isPhotographer) divider(),
              settingTile(
                  title: 'Change Email Address',
                  icon: const Icon(
                    Icons.email_outlined,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeEmailScreen());
                  }),
              divider(),
              settingTile(
                  title: 'Change Password',
                  icon: const Icon(
                    Icons.lock_outlined,
                    weight: 0.001,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();

                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangePassword());
                  }),
              divider(),
              settingTile(
                  title: 'Change Username',
                  icon: const Icon(
                    Icons.person_outline,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();

                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeUsernameScreen());
                  }),
              divider(),
              settingTile(
                  title: 'Change Currency',
                  icon: const Icon(
                    Icons.attach_money_outlined,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();
                    Get.delete<ProfileController>();

                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: ChangeCurrency());
                  }),
              divider(),
              settingTile(
                  title: 'Blocked',
                  icon: const Icon(
                    Icons.block,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();

                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: BlockedUsersScreen());
                  }),
              divider(),
              settingTile(
                  title: 'Delete Account',
                  icon: const Icon(
                    Icons.delete,
                    color: ColorConsts.kBodyTextColor,
                  ),
                  onTap: () {
                    Get.delete<AccountController>();

                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: DeleteAccount());
                  }),
              divider()
            ],
          ),
        ),
      ),
    );
  }
}
