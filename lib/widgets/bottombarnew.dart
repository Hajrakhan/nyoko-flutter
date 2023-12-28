import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/login.dart';
import 'package:nyoko/screens/calander/calander.dart';
import 'package:nyoko/screens/chat/chats.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/screens/explore.dart';
import 'package:nyoko/screens/homescreen.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/screens/settings/settings.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

class BottomBarNew extends StatefulWidget {
  static const routeName = 'bottombarnew';
  int? selectedIndex;
  BottomBarNew({super.key, this.selectedIndex});

  @override
  // ignore: library_private_types_in_public_api
  _BottomBarNewState createState() => _BottomBarNewState();
}

class _BottomBarNewState extends State<BottomBarNew> {
  late PersistentTabController _controller;

  List<Widget> _buildScreens() {
    return [
      const HomeScreen(),
      const PhotoshootScreen(),
      const ExploreScreen(),
      const NotificationsScreen(),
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
      const PhotoshootScreen(),
      const CalanderScreen(),
      const NotificationsScreen(),
      SettingsScreen(
          isPhotographer:
              Provider.of<ProfileP>(context).isVerifiedPhotographer(),
          isAbleToRequest: Provider.of<ProfileP>(context).ableToRequest,
          isLogedIn: Provider.of<Authentication>(context).isAuth),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(bool notificationOnOtherSide) {
    return [
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              child: SvgPicture.asset(
                'assets/icons/home.svg',
                height: 26,
                fit: BoxFit.fitWidth,
                allowDrawingOutsideViewBox: true,
                colorFilter: ColorFilter.mode(
                    widget.selectedIndex == 0
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    BlendMode.srcATop),
              ),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Home",
              style: TextStyle(
                color: widget.selectedIndex == 0
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kBodyTextColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kBodyTextColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/photoshoot.svg',
              height: 26,
              fit: BoxFit.fitWidth,
              allowDrawingOutsideViewBox: true,
              colorFilter: ColorFilter.mode(
                  widget.selectedIndex == 1
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.otherGrey,
                  BlendMode.srcATop),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Bookings",
              style: TextStyle(
                color: widget.selectedIndex == 1
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/explore.svg',
              height: 26,
              fit: BoxFit.fitWidth,
              allowDrawingOutsideViewBox: true,
              colorFilter: ColorFilter.mode(
                  widget.selectedIndex == 2
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.otherGrey,
                  BlendMode.srcATop),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Explore",
              style: TextStyle(
                color: widget.selectedIndex == 2
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/inbox.svg',
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      widget.selectedIndex == 3
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Inbox",
                  style: TextStyle(
                    color: widget.selectedIndex == 3
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Consumer<NotificationProvider>(
                builder: (context, NotificationProvider notif, child) {
              return Positioned(
                top: 0,
                right: 0,
                child: notif.newNotificationCount > 0
                    ? Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          '${notif.newNotificationCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const SizedBox(),
              );
            })
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/profile.svg',
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      widget.selectedIndex == 4
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Profile",
                  style: TextStyle(
                    color: widget.selectedIndex == 4
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: notificationOnOtherSide
                  ? Container(
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                    )
                  : const SizedBox(),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItemsPhotographer(
    bool notificationOnOtherSide,
  ) {
    print(widget.selectedIndex);
    return [
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/dashboard.svg',
              height: 26,
              fit: BoxFit.fitWidth,
              allowDrawingOutsideViewBox: true,
              colorFilter: ColorFilter.mode(
                  widget.selectedIndex == 0
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.otherGrey,
                  BlendMode.srcATop),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Home",
              style: TextStyle(
                color: widget.selectedIndex == 0
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kBodyTextColor,
        inactiveColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        activeColorSecondary: ColorConsts.kBodyTextColor,
        inactiveColorSecondary: ColorConsts.kHeadingsAndLogosColor,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/photoshoot.svg',
              height: 26,
              fit: BoxFit.fitWidth,
              allowDrawingOutsideViewBox: true,
              colorFilter: ColorFilter.mode(
                  widget.selectedIndex == 1
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.otherGrey,
                  BlendMode.srcATop),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Bookings",
              style: TextStyle(
                color: widget.selectedIndex == 1
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/calender.svg',
              height: 26,
              fit: BoxFit.fitWidth,
              allowDrawingOutsideViewBox: true,
              colorFilter: ColorFilter.mode(
                  widget.selectedIndex == 2
                      ? ColorConsts.kHeadingsAndLogosColor
                      : ColorConsts.otherGrey,
                  BlendMode.srcATop),
            ),
            const SizedBox(
              height: 5,
            ),
            Text(
              "Calender",
              style: TextStyle(
                color: widget.selectedIndex == 2
                    ? ColorConsts.kHeadingsAndLogosColor
                    : ColorConsts.otherGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/inbox.svg',
                      height: 26,
                      fit: BoxFit.fitWidth,
                      allowDrawingOutsideViewBox: true,
                      colorFilter: ColorFilter.mode(
                          widget.selectedIndex == 3
                              ? ColorConsts.kHeadingsAndLogosColor
                              : ColorConsts.otherGrey,
                          BlendMode.srcATop),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Inbox",
                  style: TextStyle(
                    color: widget.selectedIndex == 3
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Consumer<NotificationProvider>(
                builder: (context, NotificationProvider notif, child) {
              return Positioned(
                top: 0,
                right: 0,
                child: notif.newNotificationCount > 0
                    ? Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          '${notif.newNotificationCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const SizedBox(),
              );
            })
          ],
        ),
        activeColorPrimary: ColorConsts.kBodyTextColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kBodyTextColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/profile.svg',
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      widget.selectedIndex == 4
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Profile",
                  style: TextStyle(
                    color: widget.selectedIndex == 4
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: notificationOnOtherSide
                  ? Container(
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                    )
                  : const SizedBox(),
            )
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      ),
    ];
  }

  @override
  void initState() {
    _controller = PersistentTabController(initialIndex: widget.selectedIndex!);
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

    bool notificationOnOtherSide =
        Provider.of<NotificationProvider>(context).haveNewNotifications();
    return Scaffold(
      restorationId: 'bottombarnew',
      body: PersistentTabView(
        context,
        controller: _controller,
        padding: const NavBarPadding.all(0),
        margin: const EdgeInsets.all(0),
        bottomScreenMargin: 70,
        onItemSelected: (index) {
          setState(() {
            _controller.index = index;
            widget.selectedIndex = index;
          });
        },
        screens: isPhotographer
            ? _buildScreensPhotographer()
            : isloggedIn
                ? _buildScreens()
                : _buildScreens(),
        items: isPhotographer
            ? _navBarsItemsPhotographer(notificationOnOtherSide)
            : isloggedIn
                ? _navBarsItems(notificationOnOtherSide)
                : _navBarsItems(notificationOnOtherSide),
        confineInSafeArea: true,
        backgroundColor: ColorConsts.kBackgroundColor.withOpacity(0.7),
        handleAndroidBackButtonPress: true,
        resizeToAvoidBottomInset: false,
        stateManagement: false,

        hideNavigationBar: //hide if keyboard is open
            MediaQuery.of(context).viewInsets.bottom > 0 ? true : false,
        hideNavigationBarWhenKeyboardShows: true,
        decoration: const NavBarDecoration(
          colorBehindNavBar: ColorConsts.kBackgroundColor,
          border: Border(
            top: BorderSide(
              color: ColorConsts.kCardsColor,
              width: 0.8,
            ),
          ),
        ), //if keyboard is open if open set margin to 0 else set margin to 50

        popAllScreensOnTapOfSelectedTab: true,
        popActionScreens: PopActionScreensType.all,
        itemAnimationProperties: const ItemAnimationProperties(
          duration: Duration(milliseconds: 200),
          curve: Curves.ease,
        ),
        navBarHeight: 70,

        screenTransitionAnimation: const ScreenTransitionAnimation(
          animateTabTransition: true,
          curve: Curves.ease,
          duration: Duration(milliseconds: 200),
        ),

        navBarStyle: NavBarStyle.style3,
      ),
    );
  }
}
