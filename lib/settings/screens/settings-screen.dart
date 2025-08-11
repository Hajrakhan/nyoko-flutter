import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:shimmer/shimmer.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find();
    ChatControllerGetx chatControllerGetx = Get.find();
    PhotographerController photographerController =
        Get.put(PhotographerController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photographerController
            .getPhotographerProfileById(AuthController().getMyId());
      }
    });

    return Scaffold(
      body: Container(
        color: ColorConsts.kBackgroundColor,
        padding: const EdgeInsets.only(
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding,
            top: AlignmentConstants.topPadding),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReusedWidgets.topBar(title: "Profile"),
              if (settingController.isLogedIn) divider(),
              Obx(
                () => photographerController.loading.value == true
                    ? Shimmer.fromColors(
                        baseColor: ColorConsts.kCardsColor,
                        highlightColor:
                            ColorConsts.kBodyTextColor.withOpacity(0.3),
                        direction: ShimmerDirection.ltr,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor:
                                  ColorConsts.kCardsColor.withOpacity(0.5),
                            ),
                            const SizedBox(
                              width: 30,
                            ),
                            Container(
                              height: 40,
                              width: 120,
                              margin: const EdgeInsets.only(bottom: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius),
                                color: ColorConsts.kCardsColor.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ))
                    : photographerController
                                .photographerProfile.value.dataVerified ==
                            true
                        ? settingTile(
                            title: 'Switch Account',
                            haveUpdate: chatControllerGetx
                                        .haveNewNotificationsOnOtherSide ==
                                    0
                                ? false
                                : true,
                            iconPath: AppIcons.switchAccount,
                            onTap: () =>
                                settingController.switchProfile(context, false))
                        : settingTile(
                            title: 'Become a Photographer',
                            icon: Icons.camera_alt_outlined,
                            onTap: () async {
                              await settingController
                                  .isProfileSubmittedForApproval();
                              if (settingController.isAbleToRequest.value ==
                                  "not approved") {
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (context) =>
                                        const ProfileInReviewApp()));
                              } else if (settingController
                                      .isAbleToRequest.value ==
                                  'approved') {
                                print(ProfileController().ableToRequest);
                              } else {
                                GoRouter.of(context).go(
                                    '/${AppRoutes.settinScreen}/${AppRoutes.onBoardAsPhotographerScreen}');
                              }
                            },
                          ),
              ),
              divider(),
              settingTile(
                title: 'Profile',
                iconPath: AppIcons.profileIconsvg,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
                },
              ),
              divider(),
              AuthController().isVerifiedPhotographer
                  ? settingTile(
                      title: 'Packages',
                      iconPath: AppIcons.calenderIcon,
                      onTap: () {
                        GoRouter.of(context).go(
                            '/${AppRoutes.settinScreen}/${AppRoutes.packagesScreen}');
                      },
                    )
                  : settingTile(
                      title: 'Saved',
                      icon: Icons.favorite_border_outlined,
                      onTap: () {
                        GoRouter.of(context).go(
                            '/${AppRoutes.settinScreen}/${AppRoutes.likedPhotos}');
                      },
                    ),
              divider(),
              if (!AuthController().isVerifiedPhotographer)
                settingTile(
                  title: 'Shoots',
                  iconPath: AppIcons.myShootsIcon,
                  onTap: () {
                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.shootsScreen}');
                  },
                ),
              if (!AuthController().isVerifiedPhotographer) divider(),
              settingTile(
                title: 'Account',
                iconPath: AppIcons.settingsIcon,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Feedback',
                iconPath: AppIcons.feedbackIcon,
                onTap: () {
                  settingController.clearFeilds();

                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.feedbackScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Invite Others',
                iconPath: AppIcons.inviteIcon,
                onTap: () {
                  settingController.clearFeilds();

                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.sendinviteScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Privacy Policy',
                iconPath: AppIcons.privacyPolicyIcon,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.privacyPolicyScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Terms and Conditions',
                iconPath: AppIcons.termsandconditionsIcon,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.termsAndConditions}');
                },
              ),
              divider(),
              settingController.isLogedIn
                  ? settingTile(
                      title: 'Logout',
                      iconPath: AppIcons.logoutIcon,
                      onTap: () async {
                        Get.find<AuthController>().isLoggedIn.value = false;

                        await AuthController().logout(context);
                      },
                    )
                  : const SizedBox(),
              AlignmentConstants().bottomPaddingConst(context)
            ],
          ),
        ),
      ),
    );
  }
}
