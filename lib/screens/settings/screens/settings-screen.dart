import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/not-used-screen/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/screens/notifications/controller/chat_controller.dart';
import 'package:nyoko/screens/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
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
              settingTile(
                title: 'Profile',
                iconPath: AppIcons.profileIconsvg,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.profileScreen}/${encodeBookingId(0.toString())}');
                },
              ),
              divider(),
              settingTile(
                title: 'Saved',
                icon: Icons.favorite_border_outlined,
                onTap: () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.settinScreen}/${AppRoutes.likedPhotos}');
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
