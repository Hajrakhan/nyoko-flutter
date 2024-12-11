import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/becomeaph/widgets/message.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.find();
    NotificationController notificationController = Get.find();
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
              Container(
                margin: const EdgeInsets.symmetric(
                  vertical: AlignmentConstants.spaceBetweenCards,
                ),
                child: const Text("Profile",
                    style: TextStyle(
                      fontFamily: kFontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: ColorConsts.kHeadingsAndLogosColor,
                    )),
              ),
              ProfileController().ableToRequest == true
                  ? settingTile(
                      title: 'Become a Photographer',
                      icon: Icons.camera_alt_outlined,
                      onTap: () async {
                        await settingController.isProfileSubmittedForApproval();
                        if (settingController.isAbleToRequest.value ==
                            "not approved") {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  const ProfileInReviewApp()));
                        } else {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  const OnboardasPhotographer()));
                        }
                      },
                    )
                  : settingTile(
                      title: 'Switch Account',
                      haveUpdate: notificationController.chatControllerGetx
                                  .haveNewNotificationsOnOtherSide ==
                              0
                          ? false
                          : true,
                      iconPath: AppIcons.switchAccount,
                      onTap: () =>
                          settingController.switchProfile(context, false)),
              if (settingController.isLogedIn) divider(),
              settingTile(
                title: 'Profile',
                iconPath: AppIcons.profileIconsvg,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Account',
                iconPath: AppIcons.settingsIcon,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}');
                },
              ),
              divider(),
              settingController.isLogedIn &&
                      !AuthController().isVerifiedPhotographer
                  ? settingTile(
                      title: 'Saved Photographers',
                      icon: Icons.favorite_border_outlined,
                      onTap: () {
                        GoRouter.of(context).go(
                            '/${AppRoutes.settinScreen}/${AppRoutes.bookmarkedUserScreen}');
                      },
                    )
                  : const SizedBox(),
              if (settingController.isLogedIn &&
                  AuthController().isVerifiedPhotographer)
                settingTile(
                  title: 'Packages',
                  iconPath: AppIcons.packagesIcon,
                  onTap: () {
                    GoRouter.of(context).go(
                        '/${AppRoutes.settinScreen}/${AppRoutes.packagesScreen}');
                  },
                ),
              const Divider(
                color: ColorConsts.kCardsColor,
                thickness: 0.5,
              ),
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
                      onTap: () {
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
                                GoRouter.of(context)
                                    .go('/${AppRoutes.loginScreen}?logout')
                              },
                            );
                      },
                    )
                  : const SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}
