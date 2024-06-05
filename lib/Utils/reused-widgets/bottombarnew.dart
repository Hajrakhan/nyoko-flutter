import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/dashboard/dashboard.dart';
import 'package:nyoko/search/screens/home_screen.dart';
import 'package:nyoko/search/screens/explore_screen.dart';
import 'package:nyoko/notifications/notification_screen.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class BottombarController extends GetxController {
  RxInt selectedIndex = 0.obs;
  PersistentTabController controller = PersistentTabController(initialIndex: 0);
  DashboardController dashboardController = Get.put(DashboardController());
  PhotoshootController photoshootController = Get.put(PhotoshootController());
  NotificationController notificationController =
      Get.put(NotificationController());
  @override
  void onInit() {
    notificationController.getChats();
    // notificationController.getNewNotifications();
    if (ProfileController().isVerifiedPhotographer == true) {
      dashboardController.getDashboardData();
      photoshootController.getBookingsBe();
    }
  }

  onUpdated(int index) {
    if (ProfileController().isVerifiedPhotographer && index == 0) {
      photoshootController.getBookingsBe();
      dashboardController.getDashboardData();
    } else if (index == 1 ||
        (ProfileController().isVerifiedPhotographer && index == 2)) {
      photoshootController.getBookingsBe();
    } else if (index == 3) {
      // notificationController.pagingController.value.itemList = [];
      print('hey');
      // notificationController.pagingController.value.refresh();

      // notificationController.pagingController.value.refresh();
    }

    controller.index = index;
    selectedIndex.value = index;
  }

  onreset() {
    controller.index = 0;
    selectedIndex.value = 0;
  }
}

class BottomBarNew extends StatelessWidget {
  int? selectedIndex;
  BottomBarNew({super.key, this.selectedIndex});
  BottombarController bottombarController = Get.put(BottombarController());
  List<Widget> _buildScreens() {
    return [
      HomeScreen(),
      PhotoshootScreen(),
      ExploreScreen(),
      NotificationsScreen(),
      SettingScreen(),
    ];
  }

  List<Widget> _buildScreensPhotographer() {
    return [
      DashboardScreen(),
      PhotoshootScreen(),
      const CalenderScreen(),
      NotificationsScreen(),
      SettingScreen(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(bool notificationOnOtherSide) {
    return [
      customNavBarItem('assets/icons/home.svg', "Home", 0, false),
      customNavBarItem('assets/icons/photoshoot.svg', "Bookings", 1, false),
      customNavBarItem('assets/icons/explore.svg', "Explore", 2, false),
      customNavBarInbox(),
      customNavBarItem('assets/icons/profile.svg', "Profile", 4,
          notificationOnOtherSide == true ? true : false),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItemsPhotographer(
    bool notificationOnOtherSide,
  ) {
    return [
      customNavBarItem('assets/icons/dashboard.svg', "Home", 0, false),
      customNavBarItem('assets/icons/photoshoot.svg', "Bookings", 1, false),
      customNavBarItem('assets/icons/calender.svg', "Calender", 2, false),
      customNavBarInbox(),
      customNavBarItem('assets/icons/profile.svg', "Profile", 4,
          notificationOnOtherSide == true ? true : false),
    ];
  }

  // @override
  // void initState() {
  //   // Provider.of<ChatProvider>(context, listen: false).getPaginatedChats();

  //   // _controller =;
  //   super.initState();
  //   AuthController().verifyToken().then((value) => {
  //         if (value != 200)
  //           {
  //             AuthController().refreshToken().then((value) => {
  //                   if (value != 200)
  //                     {
  //                       AuthController().logout().then((value) => {
  //                             Navigator.of(context)
  //                                 .pushReplacementNamed(AppRoutes.loginScreen)
  //                           })
  //                     }
  //                 })
  //           }
  //       });
  // }

  @override
  Widget build(BuildContext context) {
    // if (selectedIndex != null) {
    //   bottombarController.onUpdated(selectedIndex!);
    // }
    bool isPhotographer = ProfileController().isVerifiedPhotographer;
    bool isloggedIn = AuthController().isAuth;
    bool notificationOnOtherSide =
        NotificationController().haveNewNotifications();

    return Scaffold(
        restorationId: 'bottombarnew',
        body: Obx(() => PersistentTabView(
              context,
              controller: bottombarController.controller,
              padding: const NavBarPadding.all(0),
              margin: const EdgeInsets.all(0),
              bottomScreenMargin: 70,
              onItemSelected: (index) => bottombarController.onUpdated(index),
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
            )));
  }

  PersistentBottomNavBarItem customNavBarItem(
          String assetName, String title, indexNo, bool markRed) =>
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  assetName,
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      bottombarController.selectedIndex == indexNo
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  title,
                  style: TextStyle(
                    color: bottombarController.selectedIndex == indexNo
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
              child: markRed
                  ? Container(
                      padding: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 9,
                        minHeight: 9,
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
      );

  PersistentBottomNavBarItem customNavBarInbox() => PersistentBottomNavBarItem(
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
                      bottombarController.selectedIndex.value == 3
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
                    color: bottombarController.selectedIndex.value == 3
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Obx(() => Positioned(
                top: 0,
                right: 0,
                child: bottombarController
                                .notificationController.newNotificationCount >
                            0 ||
                        bottombarController.notificationController
                                .hasUnseenMessages.value ==
                            true
                    ? Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 9,
                          minHeight: 9,
                        ),
                      )
                    : const SizedBox()))
          ],
        ),
        activeColorPrimary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorPrimary: ColorConsts.otherGrey,
        activeColorSecondary: ColorConsts.kHeadingsAndLogosColor,
        inactiveColorSecondary: ColorConsts.otherGrey,
      );
}
