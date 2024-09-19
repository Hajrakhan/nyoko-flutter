import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/auth/controller/login_controller.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/becomeaph/onboarding.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/messages/messaging-controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/screens/terms-and-conditions-screen.dart';
import 'package:nyoko/settings/screens/feedback.dart';
import 'package:nyoko/settings/screens/invite.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:nyoko/packages/screens/packages-screen.dart';
import 'package:nyoko/settings/profile/profile-screen.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/settings/screens/account-screen.dart';
import 'package:nyoko/settings/screens/bookmarkeduser-screen.dart';
import 'package:nyoko/settings/widgets/settingTile.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/splash/splash_screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import 'package:provider/provider.dart';

class SettingScreen extends StatelessWidget {
  SettingScreen({super.key});
  final bool isSwitching = false;

  @override
  Widget build(BuildContext context) {
    SettingController settingController = Get.put(SettingController());
    NotificationController notificationController = Get.find();
    return isSwitching
        ? const Scaffold(
            body: Center(
              child: SpinKitFadingCircle(
                color: ColorConsts.kCardsColor,
                size: 50.0,
              ),
            ),
          )
        : Scaffold(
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

                    // Padding(
                    //   padding: const EdgeInsets.only(top: 20, bottom: 40),
                    //   child:
                    //       Text('', style: AppStyles.captionBold()),
                    // ),
                    settingController.isAbleToRequest(context) == true
                        ? settingTile(
                            title: 'Become a Photographer',
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              var ableToRequest =
                                  ProfileController().ableToRequest;
                              if (ableToRequest) {
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    screen: OnboardasPhotographer());
                              } else {
                                settingController.switchProfile(context);
                              }
                            },
                          )
                        : settingTile(
                            title: 'Switch account',
                            haveUpdate: notificationController
                                        .haveNewNotificationsOnOtherSide ==
                                    null
                                ? false
                                : true,
                            icon: const Icon(
                              Icons.toggle_on_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () =>
                                settingController.switchProfile(context)),
                    if (settingController.isLogedIn) divider(),
                    settingTile(
                      title: 'Profile',
                      icon: const Icon(
                        Icons.person_outline,
                        color: ColorConsts.kBodyTextColor,
                      ),
                      onTap: () {
                        Get.delete<ProfileController>();
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: ProfileScreen());
                      },
                    ),
                    //divider
                    divider(),
                    settingTile(
                      title: 'Account',
                      icon: const Icon(Icons.settings_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const AccountScreen());
                      },
                    ),

                    //divider
                    divider(),
                    settingController.isLogedIn &&
                            !settingController.isPhotographer
                        ? settingTile(
                            title: 'Saved Photographers',
                            icon: const Icon(
                              Icons.favorite_border_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: BookMarkedUserScreen());
                            },
                          )
                        : const SizedBox(),

                    if (settingController.isLogedIn &&
                        settingController.isPhotographer)
                      settingTile(
                        title: 'Packages',
                        icon: SvgPicture.asset(
                          'assets/icons/packages.svg',
                          color: ColorConsts.kBodyTextColor,
                          theme: const SvgTheme(
                            currentColor: ColorConsts.kBodyTextColor,
                          ),
                        ),
                        onTap: () {
                          PackagesController packagesController =
                              Get.put(PackagesController());
                          packagesController.getPackages();
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: PackagesScreen());
                        },
                      ),

                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    settingTile(
                      title: 'Feedback',
                      icon: const Icon(Icons.feedback_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        settingController.clearFeilds();

                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: FeedBackScreen());
                      },
                    ),
                    divider(),
                    // settingTile(
                    //   title: 'Contact',
                    //   icon: const Icon(Icons.phone_outlined,
                    //       color: ColorConsts.kBodyTextColor),
                    //   onTap: () {
                    //     settingController.clearFeilds();

                    //     PersistentNavBarNavigator.pushNewScreen(context,
                    //         screen: ContactUs());
                    //   },
                    // ),
                    // divider(),
                    settingTile(
                      title: 'Invite Others',
                      icon: const Icon(Icons.share_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        settingController.clearFeilds();

                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: InviteScreen());
                      },
                    ),
                    divider(),
                    settingTile(
                      title: 'Privacy Policy',
                      icon: const Icon(Icons.feedback_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: PrivacyPolicy());
                      },
                    ),

                    divider(),
                    settingTile(
                      title: 'Terms and conditions',
                      icon: const Icon(Icons.feedback_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: TermsAndConditions());
                      },
                    ),
                    divider(),
                    settingController.isLogedIn!
                        ? settingTile(
                            title: 'Logout',
                            icon: const Icon(Icons.logout_outlined,
                                color: ColorConsts.kBodyTextColor),
                            onTap: () {
                              print("signing out");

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
                                      PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        withNavBar: false,
                                        screen: SplashScreen(),
                                      )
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
