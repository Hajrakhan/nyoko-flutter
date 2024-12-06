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
import 'package:nyoko/settings/profile/screens/profile-screen.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/settings/profile/screens/profile-screen-app.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/screens/account/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/splash_screen.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key, required this.isPhotographer});
  bool isPhotographer;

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
                      haveUpdate: notificationController
                                  .haveNewNotificationsOnOtherSide ==
                              null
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
                  Get.delete<ProfileController>();
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => ProfileScreen()));
                },
              ),
              divider(),
              settingTile(
                title: 'Account',
                iconPath: AppIcons.settingsIcon,
                onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => AccountScreen()));
                },
              ),
              divider(),
              settingController.isLogedIn &&
                      !AuthController().isVerifiedPhotographer
                  ? settingTile(
                      title: 'Saved Photographers',
                      icon: Icons.favorite_border_outlined,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => BookMarkedUserScreen()));
                      },
                    )
                  : const SizedBox(),
              if (settingController.isLogedIn && isPhotographer)
                settingTile(
                  title: 'Packages',
                  iconPath: AppIcons.packagesIcon,
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => PackagesScreen()));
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

                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => FeedBackScreen()));
                },
              ),
              divider(),
              settingTile(
                title: 'Invite Others',
                iconPath: AppIcons.inviteIcon,
                onTap: () {
                  settingController.clearFeilds();

                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => InviteScreen()));
                },
              ),
              divider(),
              settingTile(
                title: 'Privacy Policy',
                iconPath: AppIcons.privacyPolicyIcon,
                onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => PrivacyPolicy()));
                },
              ),
              divider(),
              settingTile(
                title: 'Terms and Conditions',
                iconPath: AppIcons.termsandconditionsIcon,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => TermsAndConditions()));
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
                                    .go('${AppRoutes.initialRoute}?logout')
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
