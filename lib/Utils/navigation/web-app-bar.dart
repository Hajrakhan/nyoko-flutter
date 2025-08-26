import 'package:flutter/foundation.dart';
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
import 'package:nyoko/Utils/reused-widgets/custom-dialogue.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/becomeaph/widgets/message.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.find();
  MyAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      Get.find<ChatControllerGetx>().getUnreadMessagesCount();
    }
    return !kIsWeb
        ? SizedBox()
        : Obx(() => Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    bottom: 5,
                    top: 5,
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
                              if (Get.find<AuthController>().isLoggedIn.value ==
                                  true) {
                                if (AuthController().isVerifiedPhotographer) {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.dashbaordScreen}');
                                } else {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.homeScreen}');
                                }
                              } else {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.homeScreen}');
                              }
                            },
                            child: SizedBox(
                              height: 90,
                              width: 120,
                              child: Image.asset(
                                AppIcons.appLogo,
                                fit: BoxFit.contain,
                              ),
                            )),
                        const SizedBox(
                          width: 20,
                        ),
                        if (Get.find<AuthController>().isLoggedIn.value)
                          getButton(context)
                      ],
                    ),
                    actions: Get.find<AuthController>().isLoggedIn.value == true
                        ? [
                            actionButton('Bookings', () {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.photoshootsScreen}');
                            }, 1),
                            actionButton('Notifications', () {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.notificationScreen}');
                            }, 2,
                                anyNew: Get.find<ChatControllerGetx>()
                                                .newNotificationCount >
                                            0 ||
                                        Get.find<ChatControllerGetx>()
                                                .haveNewNotificationsOnOtherSide >
                                            0
                                    ? true
                                    : false),
                            actionButton('Shoot', () {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.addScreenRoute}');
                            }, 3, anyNew: false),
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
                                      if (ProfileController().ableToRequest ==
                                          false)
                                        popupMenuItem(
                                            text: 'Switch Account',
                                            iconPath: AppIcons.switchAccount,
                                            onPressed: () {
                                              settingController.switchProfile(
                                                  context, true);
                                            }),
                                      if (ProfileController().ableToRequest ==
                                              false &&
                                          Get.find<AuthController>()
                                              .isLoggedIn
                                              .value)
                                        const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Profile',
                                          iconPath: AppIcons.profileIconsvg,
                                          onPressed: () {
                                            Get.delete<ProfileController>();

                                            GoRouter.of(context).go(
                                                '/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
                                          }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Account',
                                          iconPath: AppIcons.settingsIcon,
                                          onPressed: () {
                                            Get.delete<AccountController>();
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.accountScreen}');
                                          }),
                                      const PopupMenuDivider(),
                                      AuthController().isVerifiedPhotographer
                                          ? popupMenuItem(
                                              text: 'Packages',
                                              iconPath: AppIcons.packagesIcon,
                                              onPressed: () {
                                                GoRouter.of(context).go(
                                                    '/${AppRoutes.packagesScreen}');
                                              })
                                          : popupMenuItem(
                                              text: "Saved",
                                              icon: Icons
                                                  .favorite_border_outlined,
                                              onPressed: () {
                                                GoRouter.of(context).go(
                                                    '/${AppRoutes.likedPhotos}');
                                              }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Feedback',
                                          iconPath: AppIcons.feedbackIcon,
                                          onPressed: () {
                                            settingController.clearFeilds();
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.feedbackScreen}');
                                          }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Invite Others',
                                          iconPath: AppIcons.inviteIcon,
                                          onPressed: () {
                                            settingController.clearFeilds();
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.sendinviteScreen}');
                                          }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Privacy Policy',
                                          iconPath: AppIcons.privacyPolicyIcon,
                                          onPressed: () {
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.privacyPolicyScreen}');
                                          }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Terms and conditions',
                                          iconPath:
                                              AppIcons.termsandconditionsIcon,
                                          onPressed: () {
                                            GoRouter.of(context).go(
                                                '/${AppRoutes.termsAndConditions}');
                                          }),
                                      const PopupMenuDivider(),
                                      popupMenuItem(
                                          text: 'Logout',
                                          iconPath: AppIcons.logoutIcon,
                                          onPressed: () async {
                                            Get.find<AuthController>()
                                                .isLoggedIn
                                                .value = false;

                                            await AuthController()
                                                .logout(context);
                                          }),
                                    ];
                                  },
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 10),
                                    child: Stack(children: [
                                      Container(
                                        margin: EdgeInsets.only(right: 10),
                                        child: Text("Profile",
                                            style: settingController
                                                        .isSelected.value ==
                                                    4
                                                ? WebStyles.h6Bold(
                                                    color: ColorConsts
                                                        .kHeadingsAndLogosColor)
                                                : WebStyles.h6(
                                                    color: ColorConsts
                                                        .kBodyTextColor)),
                                      ),
                                    ]),
                                  ),
                                ),
                              ),
                            )
                          ]
                        : [
                            actionButton('Bookings', () {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.photoshootsScreen}');
                            }, 1),
                            actionButton(
                              'Notifications',
                              () {
                                GoRouter.of(context)
                                    .go('/${AppRoutes.notificationScreen}');
                              },
                              2,
                            ),
                            actionButton('Shoot', () {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.addScreenRoute}');
                            }, 3, anyNew: false),
                            loginSignup(context)
                          ],
                  ),
                ),
                const Divider(
                  color: ColorConsts.kCardsColor,
                  thickness: 1,
                  height: 0,
                ),
              ],
            ));
  }

  Widget getButton(context) {
    return ProfileController().ableToRequest == false
        ? toggleButton()
        : settingController.isAbleToRequest.value == "approved"
            ? toggleButton()
            : ElevatedButton(
                onPressed: () async {
                  await settingController.isProfileSubmittedForApproval();

                  if (settingController.isAbleToRequest.value ==
                      "not approved") {
                    return showDialog(
                        context: context,
                        builder: (context) {
                          return CustomDialog(
                              width: MediaQuery.of(context).size.width * 0.4,
                              widget: Padding(
                                  padding: const EdgeInsets.only(top: 40.0),
                                  child: MessageBecomePhotographer()
                                      .profileInReview(
                                    context,
                                    true,
                                  )));
                        });
                  } else {
                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.onBoardAsPhotographerScreen}');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 53, 50, 50),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AlignmentConstants
                        .borderRadius), // Adjust the radius value for roundness
                  ),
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
      constraints: const BoxConstraints.expand(width: 190, height: 45),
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
                  !AuthController().isVerifiedPhotographer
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
        width: 190,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AuthController().isVerifiedPhotographer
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

  Widget actionButton(String text, Function onPressed, int? index,
      {bool anyNew = false}) {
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
          if (anyNew) shoeRedDot()
        ],
      ),
    );
  }

  Widget shoeRedDot() {
    return Positioned(
        top: 0,
        right: 0,
        child: Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(6),
          ),
          constraints: const BoxConstraints(
            minWidth: 9,
            minHeight: 9,
          ),
        ));
  }

  Widget loginSignup(context) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () {
        Get.find<SettingController>().isSelected.value = 0;

        GoRouter.of(context).go('/${AppRoutes.loginScreen}');
      },
      child: Text("Login/Signup",
          style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
    );
  }

  Widget switchAccount(context, text) => ElevatedButton(
        onPressed: () {
          GoRouter.of(context).go('/${AppRoutes.onBoardAsPhotographerScreen}');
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

class MyAppBar1 extends StatelessWidget implements PreferredSizeWidget {
  SettingController settingController = Get.find();
  MyAppBar1({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      Get.find<ChatControllerGetx>().getUnreadMessagesCount();
    }
    return Obx(() => Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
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
                          if (Get.find<AuthController>().isLoggedIn.value ==
                              true) {
                            if (AuthController().isVerifiedPhotographer) {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.dashbaordScreen}');
                            } else {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.homeScreen}');
                            }
                          } else {
                            GoRouter.of(context).go('/${AppRoutes.homeScreen}');
                          }
                        },
                        child: Text(AppString.appName,
                            style: WebStyles.h4BoldInter())),
                    const SizedBox(
                      width: 20,
                    ),
                  ],
                ),
                actions: Get.find<AuthController>().isLoggedIn.value == true
                    ? [
                        actionButton('Bookings', () {
                          GoRouter.of(context)
                              .go('/${AppRoutes.photoshootsScreen}');
                        }, 1),
                        actionButton('Notifications', () {
                          GoRouter.of(context)
                              .go('/${AppRoutes.notificationScreen}');
                        }, 2,
                            anyNew: Get.find<ChatControllerGetx>()
                                            .newNotificationCount >
                                        0 ||
                                    Get.find<ChatControllerGetx>()
                                            .haveNewNotificationsOnOtherSide >
                                        0
                                ? true
                                : false),
                        actionButton('Saved', () {
                          GoRouter.of(context).go('/${AppRoutes.likedPhotos}');
                        }, 3, anyNew: false),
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
                                  popupMenuItem(
                                      text: 'Profile',
                                      iconPath: AppIcons.profileIconsvg,
                                      onPressed: () {
                                        Get.delete<ProfileController>();

                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
                                      }),
                                  const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Account',
                                      iconPath: AppIcons.settingsIcon,
                                      onPressed: () {
                                        Get.delete<AccountController>();
                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}');
                                      }),
                                  const PopupMenuDivider(),
                                  if (AuthController().isVerifiedPhotographer)
                                    const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Feedback',
                                      iconPath: AppIcons.feedbackIcon,
                                      onPressed: () {
                                        settingController.clearFeilds();
                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.feedbackScreen}');
                                      }),
                                  const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Invite Others',
                                      iconPath: AppIcons.inviteIcon,
                                      onPressed: () {
                                        settingController.clearFeilds();
                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.sendinviteScreen}');
                                      }),
                                  const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Privacy Policy',
                                      iconPath: AppIcons.privacyPolicyIcon,
                                      onPressed: () {
                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.privacyPolicyScreen}');
                                      }),
                                  const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Terms and conditions',
                                      iconPath: AppIcons.termsandconditionsIcon,
                                      onPressed: () {
                                        GoRouter.of(context).go(
                                            '/${AppRoutes.settinScreen}/${AppRoutes.termsAndConditions}');
                                      }),
                                  const PopupMenuDivider(),
                                  popupMenuItem(
                                      text: 'Logout',
                                      iconPath: AppIcons.logoutIcon,
                                      onPressed: () async {
                                        Get.find<AuthController>()
                                            .isLoggedIn
                                            .value = false;

                                        await AuthController().logout(context);
                                      }),
                                ];
                              },
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 10),
                                child: Stack(children: [
                                  Container(
                                    margin: EdgeInsets.only(right: 10),
                                    child: Text("Profile",
                                        style: settingController
                                                    .isSelected.value ==
                                                4
                                            ? WebStyles.h6Bold(
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor)
                                            : WebStyles.h6(
                                                color: ColorConsts
                                                    .kBodyTextColor)),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        )
                      ]
                    : [
                        actionButton('Bookings', () {
                          GoRouter.of(context)
                              .go('/${AppRoutes.photoshootsScreen}');
                        }, 1),
                        actionButton(
                          'Notifications',
                          () {
                            GoRouter.of(context)
                                .go('/${AppRoutes.notificationScreen}');
                          },
                          2,
                        ),
                        actionButton('Saved', () {
                          GoRouter.of(context).go('/${AppRoutes.inboxScreen}');
                        }, 3, anyNew: false),
                        loginSignup(context)
                      ],
              ),
            ),
            const Divider(
              color: ColorConsts.kCardsColor,
              thickness: 1,
              height: 0,
            ),
          ],
        ));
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

  Widget actionButton(String text, Function onPressed, int? index,
      {bool anyNew = false}) {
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
          if (anyNew) shoeRedDot()
        ],
      ),
    );
  }

  Widget shoeRedDot() {
    return Positioned(
        top: 0,
        right: 0,
        child: Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(6),
          ),
          constraints: const BoxConstraints(
            minWidth: 9,
            minHeight: 9,
          ),
        ));
  }

  Widget loginSignup(context) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 10),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft),
      onPressed: () {
        Get.find<SettingController>().isSelected.value = 0;

        GoRouter.of(context).go('/${AppRoutes.loginScreen}');
      },
      child: Text("Login/Signup",
          style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
    );
  }

  Widget switchAccount(context, text) => ElevatedButton(
        onPressed: () {
          GoRouter.of(context).go('/${AppRoutes.onBoardAsPhotographerScreen}');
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
