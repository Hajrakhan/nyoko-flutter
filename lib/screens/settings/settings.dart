import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/becomeaph/onboarding.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/bookmarkeduser.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = 'settings';
  bool? isLogedIn;
  bool? isPhotographer;

  bool? isAbleToRequest;
  bool notificationsOnOtherSide = false;
  SettingsScreen(
      {super.key,
      required this.isAbleToRequest,
      required this.isLogedIn,
      required this.isPhotographer});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int currentIndex = 3;
  bool isSwitching = false;
  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(
                      height: 20,
                    ),
                    const Text(
                      'YOUR PROFILE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ColorConsts.kBodyTextColor,
                      ),
                    ),
                    const SizedBox(
                      height: 40,
                    ),

                    Consumer2<ProfileP, NotificationProvider>(builder: (context,
                        ProfileP profileP,
                        NotificationProvider notification,
                        child) {
                      if (profileP.ableToRequest) {
                        return settingTile(
                          title: 'Become a Photographer',
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: ColorConsts.kBodyTextColor,
                          ),
                          onTap: () {
                            var ableToRequest =
                                Provider.of<ProfileP>(context, listen: false)
                                    .ableToRequest;
                            if (ableToRequest) {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const OnboardasPhotographer(),
                                  withNavBar: true);
                            } else {
                              Provider.of<ProfileP>(context, listen: false)
                                  .switchProfile()
                                  .then((value) =>
                                      {GoRouter.of(context).push('/')});
                            }
                          },
                        );
                      } else {
                        return settingTile(
                          title: 'Switch account',
                          haveUpdate: notification.haveNewNotifications(),
                          icon: const Icon(
                            Icons.toggle_on_outlined,
                            color: ColorConsts.kBodyTextColor,
                          ),
                          onTap: () async {
                            EasyLoading.show(status: 'Swtitching account');
                            await Provider.of<ProfileP>(context, listen: false)
                                .switchProfile()
                                .then((value) {
                              EasyLoading.dismiss();
                              GoRouter.of(context).push('/');
                            });
                          },
                        );
                      }
                    }),
                    // widget.isLogedIn!
                    //     ? widget.isAbleToRequest == false
                    //         ? settingTile(
                    //             title: 'Switch account',
                    //             icon: const Icon(
                    //               Icons.toggle_on_outlined,
                    //               color: ColorConsts.kBodyTextColor,
                    //             ),
                    //             onTap: () async {
                    //               // EasyLoading.show(
                    //               //     status: 'Switching account...');
                    //               // Provider.of<ProfileP>(context, listen: false)
                    //               //     .switchProfile();
                    //               // RestartWidget.restartApp(context);
                    //               // EasyLoading.dismiss();
                    //               GoRouter.of(context).push('/');
                    //               await Provider.of<ProfileP>(context,
                    //                       listen: false)
                    //                   .switchProfile()
                    //                   .then((value) => {});
                    //             },
                    //           )
                    //         : const SizedBox()
                    // : const SizedBox(),
                    if (widget.isLogedIn!)
                      const Divider(
                        color: ColorConsts.kCardsColor,
                        thickness: 0.5,
                      ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Profile',
                            icon: const Icon(
                              Icons.person_outline,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: ProfileScreen(),
                                withNavBar: true,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.cupertino,
                              );
                            },
                          )
                        : settingTile(
                            title: 'Login',
                            icon: const Icon(
                              Icons.login_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const LoginScreen(),
                                  withNavBar: true);
                            },
                          ),
                    //divider
                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Account',
                            icon: const Icon(Icons.settings_outlined,
                                color: ColorConsts.kBodyTextColor),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const AccountScreen(),
                                  withNavBar: true);
                            },
                          )
                        : settingTile(
                            title: 'Sign Up',
                            icon: const Icon(
                              Icons.app_registration_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const SignUpScreen(),
                                  withNavBar: true);
                            },
                          ),

                    //divider
                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    widget.isLogedIn! && !widget.isPhotographer!
                        ? settingTile(
                            title: 'Saved Photographers',
                            icon: const Icon(
                              Icons.favorite_border_outlined,
                              color: ColorConsts.kBodyTextColor,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const BookMarkedUserScreen(),
                                  withNavBar: true);
                            },
                          )
                        : const SizedBox(),
                    //is loged in and is photographer show settings tile for Calendar
                    if (widget.isLogedIn! && !widget.isPhotographer!)
                      const Divider(
                        color: ColorConsts.kCardsColor,
                        thickness: 0.5,
                      ),

                    // settingTile(
                    //   title: 'Calender',
                    //   icon: const Icon(Icons.feedback_outlined,
                    //       color: ColorConsts.kBodyTextColor),
                    //   onTap: () {
                    //     PersistentNavBarNavigator.pushNewScreen(context,
                    //         screen: const CalanderScreen(), withNavBar: true);
                    //   },
                    // ),
                    if (widget.isLogedIn! && widget.isPhotographer!)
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
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const PackagesScreen(), withNavBar: true);
                        },
                      ),
                    if (widget.isLogedIn! && widget.isPhotographer!)
                      const Divider(
                        color: ColorConsts.kCardsColor,
                        thickness: 0.5,
                      ),
                    settingTile(
                      title: 'Feedback',
                      icon: const Icon(Icons.feedback_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const FeedBackScreen(), withNavBar: true);
                      },
                    ),
                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    settingTile(
                      title: 'Contact',
                      icon: const Icon(Icons.phone_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: ContactUs(), withNavBar: true);
                      },
                    ),
                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    settingTile(
                      title: 'Invite Others',
                      icon: const Icon(Icons.share_outlined,
                          color: ColorConsts.kBodyTextColor),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const InviteScreen(), withNavBar: true);
                      },
                    ),
                    const Divider(
                      color: ColorConsts.kCardsColor,
                      thickness: 0.5,
                    ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Logout',
                            icon: const Icon(Icons.logout_outlined,
                                color: ColorConsts.kBodyTextColor),
                            onTap: () {
                              Provider.of<Authentication>(context,
                                      listen: false)
                                  .logout()
                                  .then(
                                    (value) => {
                                      RestartWidget.restartApp(context),
                                      GoRouter.of(context).push('/'),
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
