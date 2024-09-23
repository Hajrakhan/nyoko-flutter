import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.put(SettingController());
  MyAppBar({super.key});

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
          ), //adjust the padding as you want
          child: AppBar(
            automaticallyImplyLeading: false,
            titleSpacing: 0.0,
            backgroundColor: Colors.black,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(AppString.appName, style: WebStyles.h4BoldInter()),
                const SizedBox(
                  width: 20,
                ),
                if (ProfileController().ableToRequest == true)
                  ElevatedButton(
                    onPressed: () {
                      GoRouter.of(context)
                          .push('/${AppRoutes.onBoardAsPhotographerScreen}');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 53, 50, 50),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 20),
                    ),
                    child: Text(
                      'Become a Photographer',
                      style: WebStyles.h10(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          letterSpacing: 0.9),
                    ),
                  ),
              ],
            ),
            actions: [
              actionButton('Bookings', () {
                PhotoshootController photoshootController = Get.find();
                photoshootController.getBookingsBe();
                GoRouter.of(context).push('/${AppRoutes.bookingsWeb}');
              }),
              actionButton('Notifications', () {
                GoRouter.of(context).push('/${AppRoutes.notificationUser}');
              }),
              actionButton('Inbox', () {
                GoRouter.of(context).push('/${AppRoutes.inboxScreen}');
              }),
              Theme(
                data: Theme.of(context).copyWith(
                  dividerTheme: const DividerThemeData(
                    color: Colors.black,
                  ),
                ),
                child: SizedBox(
                  height: 60,
                  child: PopupMenuButton<int>(
                    offset: const Offset(0, 60),
                    color: ColorConsts.kCardsColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                    ),
                    itemBuilder: (BuildContext context) {
                      return [
                        if (ProfileController().ableToRequest == false)
                          popupMenuItem(
                              text: 'Switch Account',
                              iconPath: AppIcons.switchAccount,
                              onPressed: () =>
                                  settingController.switchProfile(context)),
                        if (ProfileController().ableToRequest == false)
                          const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Profile',
                            iconPath: AppIcons.profileIcon,
                            onPressed: () {
                              GoRouter.of(context)
                                  .push('/${AppRoutes.profileScreenWeb}');
                            }),
                        const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Account',
                            iconPath: AppIcons.settingsIcon,
                            onPressed: () {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.accountScreen}');
                            }),
                        const PopupMenuDivider(),
                        ProfileController().isVerifiedPhotographer
                            ? popupMenuItem(
                                text: 'Packages',
                                iconPath: AppIcons.packagesIcon,
                                onPressed: () {
                                  GoRouter.of(context)
                                      .push('/${AppRoutes.packagesScreen}');
                                })
                            : popupMenuItem(
                                text: 'Saved Photographers',
                                icon: Icons.favorite),
                        const PopupMenuDivider(),
                        if (ProfileController().isVerifiedPhotographer)
                          popupMenuItem(
                              text: 'Calender',
                              iconPath: AppIcons.calenderIcon,
                              onPressed: () {
                                GoRouter.of(context)
                                    .push('/${AppRoutes.calenderScreen}');
                              }),
                        if (ProfileController().isVerifiedPhotographer)
                          const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Feedback',
                            iconPath: AppIcons.feedbackIcon,
                            onPressed: () {
                              settingController.clearFeilds();
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.feedbackScreen}');
                            }),
                        const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Invite Others',
                            iconPath: AppIcons.inviteIcon,
                            onPressed: () {
                              settingController.clearFeilds();
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.inviteScreen}');
                            }),
                        const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Privacy Policy',
                            iconPath: AppIcons.privacyPolicyIcon,
                            onPressed: () {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.privacyPolicyScreen}');
                            }),
                        const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Terms and conditions',
                            iconPath: AppIcons.termsandconditionsIcon,
                            onPressed: () {
                              GoRouter.of(context)
                                  .replace('/${AppRoutes.termsAndConditions}');
                            }),
                        const PopupMenuDivider(),
                        popupMenuItem(
                            text: 'Logout',
                            iconPath: AppIcons.logoutIcon,
                            onPressed: () {
                              AuthController().logout().then(
                                    (value) => {
                                      Notifications.disconnect(),
                                      Navigator.of(context)
                                          .popUntil((route) => route.isFirst),
                                      Get.delete<LoginController>(),
                                      Get.delete<PhotoshootController>(),
                                      Get.delete<NotificationController>(),
                                      Get.delete<BottombarController>(),
                                      Get.delete<ProfileController>(),
                                      Get.delete<NotificationController>(),
                                      Get.delete<ChatControllerGetx>(),
                                      Get.delete<HomeController>(),
                                      Get.delete<MessagingController>(),
                                      GoRouter.of(context).pushReplacement(
                                          '/${AppRoutes.loginScreen}')
                                    },
                                  );
                            }),
                      ];
                    },
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 10),
                      child: Text("Profile", style: WebStyles.h6()),
                    ),
                  ),
                ),
              )
            ],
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

  PopupMenuItem<int> popupMenuItem(
      {String? text, String? iconPath, IconData? icon, Function? onPressed}) {
    return PopupMenuItem<int>(
        onTap: () {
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
                    color: ColorConsts.kBodyTextColor,
                  )
                : SvgPicture.asset(
                    iconPath,
                    height: 20,
                    fit: BoxFit.fitWidth,
                    allowDrawingOutsideViewBox: true,
                  ),
            const SizedBox(
              width: 15,
            ),
            Text(
              text!,
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor),
            ),
          ],
        ));
  }

  Widget actionButton(String text, Function onPressed) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () => onPressed(),
      child: Text(text, style: WebStyles.h6()),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
