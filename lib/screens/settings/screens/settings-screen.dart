import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/alignment_consts.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/icons.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/auth/widgets/reused_widgets.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:qap/screens/notifications/controller/chat_controller.dart';
import 'package:qap/screens/settings/profile/controller/profile-controller.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/screens/settings/setting-controller.dart';
import 'package:qap/screens/settings/widgets/settingTile.dart';
import 'package:qap/splash/auth_controller.dart';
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
        Analytics.trackPageView('/settings', 'Settings');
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
              settingTile(
                title: 'Profile',
                iconPath: AppIcons.profileIconsvg,
                onTap: () {
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'profile',
                  });
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
                },
              ),
              divider(),
              settingTile(
                title: 'Saved',
                icon: Icons.favorite_border_outlined,
                onTap: () {
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'saved',
                  });
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.likedPhotos}');
                },
              ),
              divider(),
              settingTile(
                title: 'Account',
                iconPath: AppIcons.settingsIcon,
                onTap: () {
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'account',
                  });
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.accountScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Feedback',
                iconPath: AppIcons.feedbackIcon,
                onTap: () {
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'feedback',
                  });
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
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'invite',
                  });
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
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'privacy_policy',
                  });
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.privacyPolicyScreen}');
                },
              ),
              divider(),
              settingTile(
                title: 'Terms and Conditions',
                iconPath: AppIcons.termsandconditionsIcon,
                onTap: () {
                  Analytics.trackCustomEvent('settings_navigation', 'navigation', metadata: {
                    'destination': 'terms_and_conditions',
                  });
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
                        Analytics.trackCustomEvent('settings_logout_click', 'authentication', metadata: {
                          'source': 'settings_screen',
                        });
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
