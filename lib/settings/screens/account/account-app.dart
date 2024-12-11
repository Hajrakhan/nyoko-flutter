import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';

class AccountScreenApp extends StatelessWidget {
  const AccountScreenApp({super.key});

  @override
  Widget build(BuildContext context) {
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
              const SizedBox(
                height: 20,
              ),
              if (AuthController().isVerifiedPhotographer)
                settingTile(
                    title: 'Revenue',
                    icon: Icons.attach_money_outlined,
                    onTap: () {
                      Get.delete<AccountController>();
                      GoRouter.of(context).go(
                          '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.revenueScreenScreen}');
                    }),
              if (AuthController().isVerifiedPhotographer) divider(),
              settingTile(
                  title: 'Change Email Address',
                  icon: Icons.email_outlined,
                  onTap: () {
                    Get.delete<AccountController>();
                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.changeEmailScreen}');
                  }),
              divider(),
              settingTile(
                  title: 'Change Password',
                  icon: Icons.lock_outlined,
                  onTap: () {
                    Get.delete<AccountController>();

                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.changepasswordScreen}');
                  }),
              divider(),
              settingTile(
                  title: 'Change Username',
                  icon: Icons.person_outline,
                  onTap: () {
                    Get.delete<AccountController>();

                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.changeUsernameScreen}');
                  }),
              divider(),
              settingTile(
                  title: 'Change Currency',
                  icon: Icons.attach_money_outlined,
                  onTap: () {
                    Get.delete<AccountController>();
                    Get.delete<ProfileController>();

                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.changeCurrencyScreen}');
                  }),
              divider(),
              settingTile(
                  title: 'Blocked',
                  icon: Icons.block,
                  onTap: () {
                    Get.delete<AccountController>();

                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.blockedUsersScreen}');
                  }),
              divider(),
              settingTile(
                  title: 'Delete Account',
                  icon: Icons.delete,
                  onTap: () {
                    Get.delete<AccountController>();
                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}/${AppRoutes.deleteAccountScreen}');
                  }),
              divider()
            ],
          ),
        ),
      ),
    );
  }
}
