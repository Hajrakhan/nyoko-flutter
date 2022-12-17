import 'package:flutter/material.dart';
import 'package:nyoko/Common/restart.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/settings/widgets/settingTile.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int currentIndex = 3;
  @override
  Widget build(BuildContext context) {
    bool isLogedIn = Provider.of<Authentication>(context).isAuth;
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: Container(
          color: kBackgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (isLogedIn)
                  settingTile(
                    title: 'Switch Account',
                    icon: const Icon(
                      Icons.group_outlined,
                      color: Colors.white,
                    ),
                    onTap: () {
                      Provider.of<ProfileP>(context, listen: false)
                          .switchProfile()
                          .then((value) => {
                                RestartWidget.restartApp(context),
                              });
                    },
                  ),
                if (isLogedIn)
                  const Divider(
                    color: Colors.white,
                    thickness: 1,
                  ),
                isLogedIn
                    ? settingTile(
                        title: 'Profile',
                        icon: const Icon(
                          Icons.person_outline,
                          color: Colors.white,
                        ),
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                      )
                    : settingTile(
                        title: 'Login',
                        icon: const Icon(
                          Icons.login_outlined,
                          color: Colors.white,
                        ),
                        onTap: () {
                          Navigator.pushNamed(context, '/login');
                        },
                      ),
                isLogedIn
                    ? settingTile(
                        title: 'Account',
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onTap: () {
                          Navigator.pushNamed(context, '/account');
                        },
                      )
                    : settingTile(
                        title: 'Sign Up',
                        icon: const Icon(
                          Icons.app_registration_outlined,
                          color: Colors.white,
                        ),
                        onTap: () {
                          Navigator.pushNamed(context, '/signup');
                        },
                      ),
                const Divider(
                  color: Colors.white,
                  thickness: 1,
                ),
                settingTile(
                  title: 'Feedback',
                  icon:
                      const Icon(Icons.feedback_outlined, color: Colors.white),
                  onTap: () {
                    Navigator.pushNamed(context, '/feedback');
                  },
                ),
                settingTile(
                  title: 'Contact',
                  icon: const Icon(Icons.phone_outlined, color: Colors.white),
                  onTap: () {
                    Navigator.pushNamed(context, '/contactUs');
                  },
                ),
                settingTile(
                  title: 'Invite Others',
                  icon: const Icon(Icons.share_outlined, color: Colors.white),
                  onTap: () {
                    Navigator.pushNamed(context, '/invite');
                  },
                ),
                const Divider(
                  color: Colors.white,
                  thickness: 1,
                ),
                settingTile(
                  title: 'About',
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                  onTap: () {
                    Navigator.pushNamed(context, '/about');
                  },
                ),
                //logout tile
                isLogedIn
                    ? settingTile(
                        title: 'Logout',
                        icon: const Icon(Icons.logout_outlined,
                            color: Colors.white),
                        onTap: () {
                          Provider.of<Authentication>(context, listen: false)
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
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: currentIndex)
            : BottomBar(
                currentIndex: currentIndex,
              ));
  }
}
