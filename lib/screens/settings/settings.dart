import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/auth/signup.dart';
import 'package:nyoko/screens/becomePhotographer.dart';
import 'package:nyoko/screens/calander/calander.dart';
import 'package:nyoko/screens/common/contact_us.dart';
import 'package:nyoko/screens/common/feedback.dart';
import 'package:nyoko/screens/common/invite.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/profile/profile.dart';
import 'package:nyoko/screens/settings/account.dart';
import 'package:nyoko/screens/settings/bookmarkeduser.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = 'settings';
  bool? isLogedIn;
  bool? isPhotographer;

  bool? isAbleToRequest;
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
            appBar: AppBar(
              backgroundColor: ColorConsts.kBackgroundColor,
              elevation: 0,
              title: TopBar(
                title: 'NYOKO',
                logedIn: false,
              ),
            ),
            body: Container(
              color: ColorConsts.kBackgroundColor,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    widget.isLogedIn! && widget.isAbleToRequest!
                        ? settingTile(
                            title: 'Become a Photographer',
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                            ),
                            onTap: () {
                              var ableToRequest =
                                  Provider.of<ProfileP>(context, listen: false)
                                      .ableToRequest;
                              if (ableToRequest) {
                                PersistentNavBarNavigator.pushNewScreen(context,
                                    screen: const BecomePhotographerScreen(),
                                    withNavBar: true);
                              } else {
                                Provider.of<ProfileP>(context, listen: false)
                                    .switchProfile()
                                    .then((value) => {
                                          RestartWidget.restartApp(context),
                                        });
                              }
                            },
                          )
                        : const SizedBox(),
                    widget.isLogedIn!
                        ? widget.isAbleToRequest == false
                            ? settingTile(
                                title: 'Switch Account',
                                icon: const Icon(
                                  Icons.group_outlined,
                                  color: Colors.white,
                                ),
                                onTap: () {
                                  setState(() {
                                    isSwitching = true;
                                  });
                                  Provider.of<ProfileP>(context, listen: false)
                                      .switchProfile()
                                      .then((value) => {
                                            RestartWidget.restartApp(context),
                                          });
                                },
                              )
                            : const SizedBox()
                        : const SizedBox(),
                    if (widget.isLogedIn!)
                      const Divider(
                        color: Colors.white,
                        thickness: 1,
                      ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Profile',
                            icon: const Icon(
                              Icons.person_outline,
                              color: Colors.white,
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
                              color: Colors.white,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const LoginScreen(),
                                  withNavBar: true);
                            },
                          ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Account',
                            icon:
                                const Icon(Icons.settings, color: Colors.white),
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
                              color: Colors.white,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const SignUpScreen(),
                                  withNavBar: true);
                            },
                          ),
                    widget.isLogedIn! && !widget.isPhotographer!
                        ? settingTile(
                            title: 'Saved Photographers',
                            icon: const Icon(
                              Icons.bookmark_added_outlined,
                              color: Colors.white,
                            ),
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const BookMarkedUserScreen(),
                                  withNavBar: true);
                            },
                          )
                        : const SizedBox(),
                    //is loged in and is photographer show settings tile for Calendar

                    const Divider(
                      color: Colors.white,
                      thickness: 1,
                    ),
                    settingTile(
                      title: 'Feedback',
                      icon: const Icon(Icons.feedback_outlined,
                          color: Colors.white),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const FeedBackScreen(), withNavBar: true);
                      },
                    ),
                    settingTile(
                      title: 'Contact',
                      icon:
                          const Icon(Icons.phone_outlined, color: Colors.white),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const ContactUs(), withNavBar: true);
                      },
                    ),
                    settingTile(
                      title: 'Invite Others',
                      icon:
                          const Icon(Icons.share_outlined, color: Colors.white),
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(context,
                            screen: const InviteScreen(), withNavBar: true);
                      },
                    ),
                    const Divider(
                      color: Colors.white,
                      thickness: 1,
                    ),
                    widget.isLogedIn!
                        ? settingTile(
                            title: 'Logout',
                            icon: const Icon(Icons.logout_outlined,
                                color: Colors.white),
                            onTap: () {
                              Provider.of<Authentication>(context,
                                      listen: false)
                                  .logout()
                                  .then((value) => {
                                        RestartWidget.restartApp(context),
                                      });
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
