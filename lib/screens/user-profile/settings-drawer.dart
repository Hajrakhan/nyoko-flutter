import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/Utils/consts/routes.dart';
import 'package:qap/Utils/functions/encryption.dart';
import 'package:qap/Utils/reused-widgets/backbutton_icon.dart';
import 'package:qap/backend/analytics.dart';
import 'package:qap/not-used-screen/becomeaph/widgets/message.dart';
import 'package:qap/not-used-screen/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:qap/screens/notifications/controller/chat_controller.dart';
import 'package:qap/screens/settings/profile/controller/profile-controller.dart';
import 'package:qap/screens/settings/setting-controller.dart';
import 'package:qap/splash/auth_controller.dart';

import '../../Utils/consts/icons.dart';

Widget buildDrawer(BuildContext context) {
  final settingController = Get.find<SettingController>();
  final chatController = Get.find<ChatControllerGetx>();
  // ignore: non_constant_identifier_names
  ProfileController profileController = Get.put(ProfileController());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      profileController.getProfile();
    }
  });
  Analytics.trackPageView('/settings-drawer', 'Settings Drawer');

  return Drawer(
    width: MediaQuery.of(context).size.width,
    backgroundColor: ColorConsts.kBackgroundColor,
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1), // subtle background
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),

          // ===== PROFILE HEADER =====
          Obx(() {
            final loading = profileController.isProfileLoadin.value;
            final profile = profileController.profile.value;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: loading
                  ? Row(
                      children: [
                        CircleAvatar(
                            radius: 28, backgroundColor: Colors.grey[700]),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            height: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundImage: profile.profileImage != null &&
                                  profile.profileImage!.isNotEmpty
                              ? NetworkImage(profile.profileImage!)
                              : null,
                          backgroundColor: Colors.grey,

                          child: (profile.profileImage == null ||
                                  profile.profileImage!.isEmpty)
                              ? const Icon(Icons.person, color: Colors.white)
                              : null, // optional for placeholder background
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${profile.firstName ?? ""} ${profile.lastName ?? ""}"
                                    .capitalize!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                      color: ColorConsts.kBodyTextColor
                                          .withOpacity(0.6),
                                      width: 1),
                                ),
                                child: GestureDetector(
                                  onTap: () async {
                                    GoRouter.of(context).go(
                                        '/${AppRoutes.userProfileRoute}/${AppRoutes.profileScreen}/${encodeBookingId(1.toString())}');
                                  },
                                  child: Text(
                                    "Edit Profile",
                                    style: TextStyle(
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                      fontSize: 12,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
            );
          }),
          const SizedBox(height: 8),

          // ===== MENU ITEMS =====
          Expanded(
            child: ListView(
              children: [
                // Obx(() {
                //   final profile = profileController.profile.value;
                //   return _drawerTile(
                //       context,
                //       profile.dataVerified == true
                //           ? 'Switch Account'
                //           : 'Become a Photographer',
                //       AppIcons.profileIconsvg, () async {
                //     if (profile.dataVerified == true) {
                //       settingController.switchProfile(context, false);
                //     } else {
                //       await settingController.isProfileSubmittedForApproval();
                //       if (settingController.isAbleToRequest.value ==
                //           "not approved") {
                //         Navigator.of(context).push(MaterialPageRoute(
                //             builder: (context) => const ProfileInReviewApp()));
                //       } else if (settingController.isAbleToRequest.value ==
                //           'approved') {
                //         print(ProfileController().ableToRequest);
                //       } else {
                //         GoRouter.of(context).go(
                //             '/${AppRoutes.userProfileRoute}/${AppRoutes.onBoardAsPhotographerScreen}');
                //       }
                //     }
                //   });
                // }),

                // _drawerTile(
                //   context,
                //   'Saved',
                //   Icons.favorite_border_outlined,
                //   () {
                //     GoRouter.of(context).go(
                //         "/${AppRoutes.userProfileRoute}/${AppRoutes.likedPhotos}");
                //   },
                // ),
                _drawerTile(context, 'Account', AppIcons.settingsIcon, () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.accountScreen}');
                }),
                _drawerTile(
                    context, 'Get in Touch', Icons.business_center_outlined,
                    () {
                  settingController.clearFeilds();
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.getInTouchScreen}');
                }),
                _drawerTile(context, 'Feedback', AppIcons.feedbackIcon, () {
                  settingController.clearFeilds();
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.feedbackScreen}');
                }),
                _drawerTile(context, 'Invite Others', AppIcons.inviteIcon, () {
                  settingController.clearFeilds();
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.sendinviteScreen}');
                }),
                _drawerTile(
                    context, 'Privacy Policy', AppIcons.privacyPolicyIcon, () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.privacyPolicyScreen}');
                }),
                _drawerTile(context, 'Terms and Conditions',
                    AppIcons.termsandconditionsIcon, () {
                  GoRouter.of(context).go(
                      '/${AppRoutes.userProfileRoute}/${AppRoutes.termsAndConditions}');
                }),
                if (settingController.isLogedIn)
                  _drawerTile(context, 'Logout', AppIcons.logoutIcon, () async {
                    Get.find<AuthController>().isLoggedIn.value = false;
                    await AuthController().logout(context);
                  }, isLogout: true),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _drawerTile(
    BuildContext context, String title, dynamic icon, VoidCallback onTap,
    {bool isLogout = false}) {
  return ListTile(
    leading: icon is String
        ? SvgPicture.asset(icon,
            height: 24, width: 24, color: isLogout ? Colors.red : Colors.white)
        : Icon(icon, color: isLogout ? Colors.red : Colors.white),
    title: Text(
      title,
      style: TextStyle(
        color: isLogout ? Colors.red : Colors.white,
        fontWeight: FontWeight.w500,
      ),
    ),
    onTap: onTap,
  );
}
