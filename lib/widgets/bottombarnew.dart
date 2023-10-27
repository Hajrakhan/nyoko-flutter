import 'package:badges/badges.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/explore.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class BottomBarNew extends StatefulWidget {
  static const routeName = 'bottombarnew';
  const BottomBarNew({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BottomBarNewState createState() => _BottomBarNewState();
}

class _BottomBarNewState extends State<BottomBarNew> {
  final PersistentTabController _controller =
      PersistentTabController(initialIndex: 0);
  List<Widget> _buildScreens() {
    return [
      HomeScreen(),
      const PhotoshootScreen(),
      const ExploreScreen(),
      NotificationsScreen(),
      SettingsScreen(
          isPhotographer:
              Provider.of<ProfileP>(context).isVerifiedPhotographer(),
          isAbleToRequest: Provider.of<ProfileP>(context).ableToRequest,
          isLogedIn: Provider.of<Authentication>(context).isAuth),
    ];
  }

  List<Widget> _buildScreensPhotographer() {
    return [
      const DashboardScreen(),
      const PackagesScreen(),
      const PhotoshootScreen(),
      NotificationsScreen(),
      SettingsScreen(
          isPhotographer:
              Provider.of<ProfileP>(context).isVerifiedPhotographer(),
          isAbleToRequest: Provider.of<ProfileP>(context).ableToRequest,
          isLogedIn: Provider.of<Authentication>(context).isAuth),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(int notificationcount) {
    return [
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.home),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Home"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.camera),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Bookings"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.search),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Explore"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Badge(
            showBadge: notificationcount > 0,
            badgeContent: Text(
              notificationcount.toString(),
            ),
            child: const Icon(CupertinoIcons.chat_bubble)),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Chat"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.settings),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Settings"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItemsPhotographer(
      int notificationcount) {
    return [
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.chart_bar_square),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Dashboard"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.square_stack_3d_up_fill),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Packages"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.camera),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Bookings"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Badge(
            showBadge: notificationcount > 0,
            badgeContent: Text(
              notificationcount.toString(),
            ),
            child: const Icon(CupertinoIcons.chat_bubble)),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Chat"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: const Icon(CupertinoIcons.settings),
        activeColorPrimary: ColorConsts.kHighlightColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        title: ("Settings"),
        activeColorSecondary: ColorConsts.kHighlightColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    Provider.of<Authentication>(context, listen: false)
        .verifyToken()
        .then((value) => {
              if (value != 200)
                {
                  Provider.of<Authentication>(context, listen: false)
                      .refreshToken()
                      .then((value) => {
                            if (value != 200)
                              {
                                Provider.of<Authentication>(context,
                                        listen: false)
                                    .logout()
                                    .then((value) => {
                                          Navigator.of(context)
                                              .pushReplacementNamed(
                                                  LoginScreen.routeName)
                                        })
                              }
                          })
                }
            });
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isloggedIn = Provider.of<Authentication>(context).isAuth;
    int notificationcount = Provider.of<NotificationProvider>(context)
        .notifications
        .where((element) => element.read == false)
        .toList()
        .length;
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: PersistentTabView(
          context,
          controller: _controller,
          screens: isPhotographer
              ? _buildScreensPhotographer()
              : isloggedIn
                  ? _buildScreens()
                  : _buildScreens(),
          items: isPhotographer
              ? _navBarsItemsPhotographer(notificationcount)
              : isloggedIn
                  ? _navBarsItems(notificationcount)
                  : _navBarsItems(notificationcount),
          confineInSafeArea: true,
          backgroundColor: ColorConsts.kCardsColor,
          handleAndroidBackButtonPress: true,
          resizeToAvoidBottomInset: false,
          stateManagement: true,
          hideNavigationBarWhenKeyboardShows: true,
          decoration: const NavBarDecoration(
            colorBehindNavBar: ColorConsts.kCardsColor,
          ), //if keyboard is open if open set margin to 0 else set margin to 50
          bottomScreenMargin:
              MediaQuery.of(context).viewInsets.bottom > 0 ? 5.0 : 50.0,
          popAllScreensOnTapOfSelectedTab: true,
          popActionScreens: PopActionScreensType.all,
          itemAnimationProperties: const ItemAnimationProperties(
            duration: Duration(milliseconds: 200),
            curve: Curves.ease,
          ),
          screenTransitionAnimation: const ScreenTransitionAnimation(
            animateTabTransition: true,
            curve: Curves.ease,
            duration: Duration(milliseconds: 200),
          ),
          navBarStyle: NavBarStyle.style3,
        ));
  }
}
