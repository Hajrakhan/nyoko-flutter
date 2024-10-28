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
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.find();
  bool showButtons;
  MyAppBar({super.key, this.showButtons = true});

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
                InkWell(
                    onTap: () {
                      settingController.isSelected.value = 0;
                      if (showButtons == false) {
                      } else if (ProfileController().isVerifiedPhotographer) {
                        GoRouter.of(context).pushReplacement(
                            '/${AppRoutes.dashbaordScreenWeb}');
                      } else {
                        GoRouter.of(context)
                            .pushReplacement('/${AppRoutes.homeScreenWeb}');
                      }
                    },
                    child: Text(AppString.appName,
                        style: WebStyles.h4BoldInter())),
                const SizedBox(
                  width: 20,
                ),
                if (showButtons == true) getButton(context)
              ],
            ),
            actions: showButtons == true
                ? [
                    actionButton('Bookings', () {
                      PhotoshootController photoshootController = Get.find();
                      photoshootController.getBookingsBe();
                      GoRouter.of(context).push('/${AppRoutes.bookingsWeb}');
                    }, 1),
                    actionButton('Home-2', () {
                      DashboardController photoshootController =
                          Get.put(DashboardController());
                      photoshootController.getDashboardData();
                      GoRouter.of(context)
                          .push('/${AppRoutes.dashbaordScreenWeb2}');
                    }, 5),
                    actionButton('Home-web', () {
                      DashboardController photoshootController =
                          Get.put(DashboardController());
                      photoshootController.getDashboardData();
                      GoRouter.of(context)
                          .push('/${AppRoutes.dashbaordScreenWeb}');
                    }, 6),
                    // actionButton('Notifications', () {
                    //   GoRouter.of(context)
                    //       .push('/${AppRoutes.notificationUser}');
                    // }, 2),
                    actionButton('Inbox', () {
                      Get.delete<MessagingController>();
                      Get.delete<ChatControllerGetx>();

                      GoRouter.of(context).push('/${AppRoutes.inboxScreenWeb}');
                    }, 3),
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
                                    onPressed: () {
                                      settingController.switchProfile(
                                          context, true);
                                    }),
                              if (ProfileController().ableToRequest == false)
                                const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Profile',
                                  iconPath: AppIcons.profileIcon,
                                  onPressed: () {
                                    Get.delete<ProfileController>();

                                    GoRouter.of(context)
                                        .push('/${AppRoutes.profileScreenWeb}');
                                  }),
                              const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Account',
                                  iconPath: AppIcons.settingsIcon,
                                  onPressed: () {
                                    Get.delete<AccountController>();

                                    GoRouter.of(context)
                                        .push('/${AppRoutes.accountScreenWeb}');
                                  }),
                              const PopupMenuDivider(),
                              ProfileController().isVerifiedPhotographer
                                  ? popupMenuItem(
                                      text: 'Packages',
                                      iconPath: AppIcons.packagesIcon,
                                      onPressed: () {
                                        Get.put(PackagesController());
                                        GoRouter.of(context).push(
                                            '/${AppRoutes.packagesScreen}');
                                      })
                                  : popupMenuItem(
                                      text: 'Saved Photographers',
                                      icon: Icons.favorite,
                                      onPressed: () {
                                        GoRouter.of(context).push(
                                            '/${AppRoutes.bookmarkedUserScreen}');
                                      }),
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
                                    GoRouter.of(context).replace(
                                        '/${AppRoutes.feedbackScreen}');
                                  }),
                              const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Invite Others',
                                  iconPath: AppIcons.inviteIcon,
                                  onPressed: () {
                                    settingController.clearFeilds();
                                    GoRouter.of(context).replace(
                                        '/${AppRoutes.sendinviteScreen}');
                                  }),
                              const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Privacy Policy',
                                  iconPath: AppIcons.privacyPolicyIcon,
                                  onPressed: () {
                                    GoRouter.of(context).replace(
                                        '/${AppRoutes.privacyPolicyScreen}');
                                  }),
                              const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Terms and conditions',
                                  iconPath: AppIcons.termsandconditionsIcon,
                                  onPressed: () {
                                    GoRouter.of(context).replace(
                                        '/${AppRoutes.termsAndConditions}');
                                  }),
                              const PopupMenuDivider(),
                              popupMenuItem(
                                  text: 'Logout',
                                  iconPath: AppIcons.logoutIcon,
                                  onPressed: () {
                                    AuthController().logout().then(
                                          (value) => {
                                            Notifications.disconnect(),
                                            Navigator.of(context).popUntil(
                                                (route) => route.isFirst),
                                            Get.delete<LoginController>(),
                                            Get.delete<PhotoshootController>(),
                                            Get.delete<
                                                NotificationController>(),
                                            Get.delete<BottombarController>(),
                                            Get.delete<ProfileController>(),
                                            Get.delete<
                                                NotificationController>(),
                                            Get.delete<ChatControllerGetx>(),
                                            Get.delete<HomeController>(),
                                            Get.delete<MessagingController>(),
                                            settingController.isSelected.value =
                                                0,
                                            GoRouter.of(context)
                                                .pushReplacement(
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
                            child: Text("Profile",
                                style: settingController.isSelected.value == 4
                                    ? WebStyles.h6Bold(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor)
                                    : WebStyles.h6(
                                        color: ColorConsts.kBodyTextColor)),
                          ),
                        ),
                      ),
                    )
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

  Widget getButton(context) {
    return ProfileController().ableToRequest == false
        ? toggleButton()
        : settingController.isAbleToRequest.value == "approved"
            ? toggleButton()
            : ElevatedButton(
                onPressed: () async {
                  if (settingController.isAbleToRequest.value ==
                      "not approved") {
                    return alertBox(
                        width: MediaQuery.of(context).size.width * 0.4,
                        context: context,
                        widget: MessageBecomePhotographer().profileInReview(
                          context,
                          true,
                        ));
                  } else {
                    GoRouter.of(context)
                        .push('/${AppRoutes.onBoardAsPhotographerScreen}');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 53, 50, 50),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                ),
                child: FittedBox(
                  // Adjust text size to fit the button
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Become a Photographer',
                    style: WebStyles.h10(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        letterSpacing: 0.9),
                  ),
                ),
              );
  }

  toggleButton() {
    return PopupMenuButton<int>(
      offset: const Offset(0, 45),
      padding: EdgeInsets.zero,
      color: ColorConsts.kCardsColor,
      constraints: const BoxConstraints.expand(width: 210, height: 45),
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem<int>(
              onTap: () {
                settingController.isSelected.value = 4;
                settingController.switchProfile(context, true);
              },
              height: 0,
              padding: EdgeInsets.zero,
              value: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5),
                alignment: Alignment.center,
                child: Text(
                  !ProfileController().isVerifiedPhotographer
                      ? "Photographer Mode"
                      : "Client Mode",
                  style: WebStyles.h10(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      letterSpacing: 0.9),
                ),
              ))
        ];
      },
      child: Container(
        width: 210,
        padding: const EdgeInsets.symmetric(vertical: 14),
        color: ColorConsts.kCardsColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              ProfileController().isVerifiedPhotographer
                  ? "Photographer Mode"
                  : "Client Mode",
              style: WebStyles.h10(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  letterSpacing: 0.9),
            ),
            const SizedBox(
              width: 5,
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 15,
            )
          ],
        ),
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

  Widget actionButton(String text, Function onPressed, int? index) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () {
        if (settingController.isSelected.value != index) {
          settingController.isSelected.value = index!;
          if (ProfileController().ableToRequest == true) {
            settingController.isProfileSubmittedForApproval();
          }
          onPressed();
        } else {
          print("Tab $index is already selected");
        }
      },
      child: Text(text,
          style: settingController.isSelected.value == index
              ? WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)
              : WebStyles.h6(color: ColorConsts.kBodyTextColor)),
    );
  }

  Widget switchAccount(context, text) => ElevatedButton(
        onPressed: () {
          GoRouter.of(context)
              .push('/${AppRoutes.onBoardAsPhotographerScreen}');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 53, 50, 50),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        ),
        child: Text(
          text,
          style: WebStyles.h10(
              color: ColorConsts.kHeadingsAndLogosColor, letterSpacing: 0.9),
        ),
      );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
