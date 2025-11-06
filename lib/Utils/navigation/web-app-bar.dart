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
import 'package:nyoko/screens/notifications/controller/chat_controller.dart';
import 'package:nyoko/screens/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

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
                      right:
                          AlignmentConstants.getHorizontalPaddingWeb(context),
                    ),
                    child: AppBar(
                      automaticallyImplyLeading: false,
                      titleSpacing: 0.0,
                      backgroundColor: Colors.black,
                      title: Row(
                        children: [
                          // Left: Logo
                          InkWell(
                            onTap: () {
                              settingController.isSelected.value = 0;
                              GoRouter.of(context)
                                  .go('/${AppRoutes.homeScreen}');
                            },
                            child: SizedBox(
                              height: 90,
                              width: 120,
                              child: SvgPicture.asset(
                                AppIcons.appLogo,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),

                          // Center: Navigation (expanded so it stays in middle)
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                actionButton('Feed', () {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.feedScreen}');
                                }, 1, iconPath: AppIcons.mapUploadsIcon),
                                actionButton('Itineraries', () {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.myItinerariesScreen}');
                                }, 2, iconPath: AppIcons.starIconsvg),
                                actionButton('Saved', () {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.bookScreenRoute}');
                                }, 3, iconPath: AppIcons.savedPhotosIcon),
                                actionButton('Photograph', () {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.addPhotoScreen}');
                                }, 4, iconPath: AppIcons.plusIconsvg),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Right: Notification + Profile
                      actions: [
                        actionButton(
                          null,
                          () {
                            GoRouter.of(context)
                                .go('/${AppRoutes.notificationScreen}');
                          },
                          2,
                          anyNew: false,
                          iconPath: AppIcons.notificationsIcon,
                          iconSize: 30,
                        ),
                        !Get.find<AuthController>().isLoggedIn.value
                            ? InkWell(
                                onTap: () => {
                                  GoRouter.of(context)
                                      .go('/${AppRoutes.loginScreen}'),
                                },
                                child: SvgPicture.asset(
                                  AppIcons.profileIconsvg,
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.contain,
                                  color: ColorConsts.kBodyTextColor,
                                ),
                              )
                            : profileButton(
                                context,
                                SvgPicture.asset(
                                  AppIcons.profileIconsvg,
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.contain,
                                  color: ColorConsts.kBodyTextColor,
                                ),
                              ),
                      ],
                    )),
                const Divider(
                  color: ColorConsts.kCardsColor,
                  thickness: 1,
                  height: 0,
                ),
              ],
            ));
  }

  Widget profileButton(context, Widget w) {
    return Theme(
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
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
          ),
          itemBuilder: (BuildContext context) {
            return [
              popupMenuItem(
                  text: 'Profile',
                  iconPath: AppIcons.profileIconsvg,
                  onPressed: () {
                    Get.delete<AccountController>();
                    GoRouter.of(context).go('/${AppRoutes.userProfileRoute}');
                  }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Account',
                  iconPath: AppIcons.settingsIcon,
                  onPressed: () {
                    Get.delete<AccountController>();
                    GoRouter.of(context).go('/${AppRoutes.accountScreen}');
                  }),
              // const PopupMenuDivider(),
              // popupMenuItem(
              //     text: "Saved",
              //     icon: Icons.favorite_border_outlined,
              //     onPressed: () {
              //       GoRouter.of(context).go('/${AppRoutes.likedPhotos}');
              //     }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Feedback',
                  iconPath: AppIcons.feedbackIcon,
                  onPressed: () {
                    settingController.clearFeilds();
                    GoRouter.of(context).go('/${AppRoutes.feedbackScreen}');
                  }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Invite Others',
                  iconPath: AppIcons.inviteIcon,
                  onPressed: () {
                    settingController.clearFeilds();
                    GoRouter.of(context).go('/${AppRoutes.sendinviteScreen}');
                  }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Privacy Policy',
                  iconPath: AppIcons.privacyPolicyIcon,
                  onPressed: () {
                    GoRouter.of(context)
                        .go('/${AppRoutes.privacyPolicyScreen}');
                  }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Terms and conditions',
                  iconPath: AppIcons.termsandconditionsIcon,
                  onPressed: () {
                    GoRouter.of(context).go('/${AppRoutes.termsAndConditions}');
                  }),
              const PopupMenuDivider(),
              popupMenuItem(
                  text: 'Logout',
                  iconPath: AppIcons.logoutIcon,
                  onPressed: () async {
                    Get.find<AuthController>().isLoggedIn.value = false;

                    await AuthController().logout(context);
                  }),
            ];
          },
          child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: w),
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

  Widget actionButton(String? text, Function onPressed, int? index,
      {bool anyNew = false, String? iconPath, double iconSize = 18}) {
    return TextButton(
      style: TextButton.styleFrom(
          padding: EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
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
          Row(children: [
            if (iconPath != null)
              InkWell(
                  onTap: () {
                    onPressed();
                  },
                  child: SvgPicture.asset(
                    iconPath!,
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.cover,
                  )),
            if (iconPath != null && text != null)
              SizedBox(
                width: 10,
              ),
            if (text != null)
              Container(
                margin: EdgeInsets.only(right: 10),
                child: Text(text!,
                    style: settingController.isSelected.value == index
                        ? WebStyles.h6Bold(
                            color: ColorConsts.kHeadingsAndLogosColor)
                        : WebStyles.h6(color: ColorConsts.kBodyTextColor)),
              ),
          ]),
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

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10);
}
