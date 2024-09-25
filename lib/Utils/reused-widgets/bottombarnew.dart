import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/dashboard/screens/dashboard.dart';
import 'package:nyoko/notifications/screens/chats_screen.dart';
import 'package:nyoko/notifications/screens/notification_screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/screens/home_screen.dart';
import 'package:nyoko/notifications/screens/notification_screen_photographer.dart';
import 'package:nyoko/bookings/calender/calander.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings_screen.dart';
import 'package:nyoko/settings/screens/settings-screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class BottombarController extends GetxController {
  RxInt selectedIndex = 0.obs;
  PersistentTabController controller = PersistentTabController(initialIndex: 0);
  DashboardController dashboardController = Get.find();
  FirebaseAnalytics instance = FirebaseAnalytics.instance;
  PhotoshootController photoshootController = Get.find();
  NotificationController notificationController = Get.find();
  ChatControllerGetx chatController = Get.find();
  HomeController homeController = Get.find();

  oninit() {}
  @override
  void onInit() {
    super.onInit();
  }

  get notificationOnOtherSide =>
      notificationController.haveNewNotificationsOnOtherSide == null
          ? false
          : true;

  onUpdated(int index) {
    if (ProfileController().isVerifiedPhotographer) {
      if (index == 0) {
        photoshootController.getBookingsBe();
        dashboardController.getDashboardData();
      } else if (index == 1 || index == 2) {
        photoshootController.getBookingsBe();
      } else if (index == 3) {
        chatController.pagingController.value.refresh();
        notificationController.getNotifications();
        notificationController.notificationsList.refresh();
      }
    } else {
      if (index == 0) {
        homeController.pagingController1.value.refresh();
      } else if (index == 1) {
        photoshootController.getBookingsBe();
      } else if (index == 2) {
        chatController.pagingController.value.refresh();
      } else if (index == 3) {
        notificationController.getNotifications();
        notificationController.notificationsList.refresh();
      }
    }

    controller.index = index;
    selectedIndex.value = index;
  }

  _screenName(int index) {
    if (ProfileController().isVerifiedPhotographer) {
      switch (index) {
        case 0:
          return 'Dashboard';
        case 1:
          return 'Bookings';
        case 2:
          return 'Calender';
        case 3:
          return 'Notifications';
        case 4:
          return 'Profile';
        default:
          return 'Dashboard';
      }
    } else {
      switch (index) {
        case 0:
          return 'Home';
        case 1:
          return 'Bookings';
        case 2:
          return 'Inbox';
        case 3:
          return 'Notifications';
        case 4:
          return 'Profile';
        default:
          return 'Home';
      }
    }
  }

  onreset() {
    controller.index = 0;
    selectedIndex.value = 0;
  }
}

class BottomBarNew extends StatelessWidget {
  int? selectedIndex;
  BottomBarNew({super.key, this.selectedIndex});
  BottombarController bottombarController = Get.find();

  List<Widget> _buildScreens() {
    return [
      HomeScreenApp(),
      PhotoshootScreen(),
      ChatsScreen(),
      NotificationsScreenUser(),
      SettingScreen(),
    ];
  }

  List<Widget> _buildScreensPhotographer() {
    return [
      DashboardScreen(),
      PhotoshootScreen(),
      const CalenderScreen(),
      NotificationsScreenPhotographer(),
      SettingScreen(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(bool notificationOnOtherSide) {
    return [
      customNavBarItem(AppIcons.homeIcon, "Home", 0, false),
      customNavBarItem(AppIcons.photoshootIcon, "Bookings", 1, false),
      customNavBarInbox(2),
      customNavBarNotification(3),
      customNavBarItem(AppIcons.profileIcon, "Profile", 4,
          notificationOnOtherSide == true ? true : false),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItemsPhotographer(
    bool notificationOnOtherSide,
  ) {
    return [
      customNavBarItem(AppIcons.dashboardIcon, "Home", 0, false),
      customNavBarItem(AppIcons.photoshootIcon, "Bookings", 1, false),
      customNavBarItem(AppIcons.calenderIcon, "Calender", 2, false),
      customNavBarInboxPhotographer(3),
      customNavBarItem(AppIcons.profileIcon, "Profile", 4,
          notificationOnOtherSide == true ? true : false),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        restorationId: 'bottombarnew',
        body: Obx(() => PersistentTabView(
              context,

              controller: bottombarController.controller,
              padding: EdgeInsets.zero,

              margin: const EdgeInsets.all(0),
              bottomScreenMargin: 70,
              onItemSelected: (index) => bottombarController.onUpdated(index),

              screens: ProfileController().isVerifiedPhotographer
                  ? _buildScreensPhotographer()
                  : _buildScreens(),
              items: ProfileController().isVerifiedPhotographer
                  ? _navBarsItemsPhotographer(
                      bottombarController.notificationOnOtherSide)
                  : _navBarsItems(bottombarController.notificationOnOtherSide),
              confineToSafeArea: true,
              backgroundColor: ColorConsts.kBackgroundColor.withOpacity(0.7),
              handleAndroidBackButtonPress: true,
              resizeToAvoidBottomInset: false,
              hideNavigationBarWhenKeyboardAppears: true,
              stateManagement: true,
              // popAllScreensOnTapAnyTabs: true,
              popBehaviorOnSelectedNavBarItemPress: PopBehavior.all,

              // hideNavigationBar: //hide if keyboard is open
              // MediaQuery.of(context).viewInsets.bottom > 0 ? true : false,

              decoration: const NavBarDecoration(
                colorBehindNavBar: ColorConsts.kBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: ColorConsts.kCardsColor,
                    width: 0.8,
                  ),
                ),
              ), //if keyboard is open if open set margin to 0 else set margin to 50

              // popAllScreensOnTapOfSelectedTab: true,
              // popActionScreens: PopActionScreensType.all,

              animationSettings: const NavBarAnimationSettings(
                navBarItemAnimation: ItemAnimationSettings(
                  // Navigation Bar's items animation properties.
                  duration: Duration(milliseconds: 200),
                  curve: Curves.ease,
                ),
                screenTransitionAnimation: ScreenTransitionAnimationSettings(
                  // Screen transition animation on change of selected tab.
                  animateTabTransition: true,
                  duration: Duration(milliseconds: 200),
                  screenTransitionAnimationType:
                      ScreenTransitionAnimationType.fadeIn,
                ),
              ),
              navBarHeight: 70,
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
                    fontSize: indexNo == 3 ? 11 : 12,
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

  PersistentBottomNavBarItem customNavBarInbox(int index) =>
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppIcons.chatIcon,
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      // bottombarController.selectedIndex == index
                      //     ? ColorConsts.kHeadingsAndLogosColor
                      //     :
                      ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                // SvgPicture.asset(
                //   'assets/icons/inbox.svg',
                //   height: 26,
                //   fit: BoxFit.fitWidth,
                //   allowDrawingOutsideViewBox: true,
                //   colorFilter: ColorFilter.mode(
                //       bottombarController.selectedIndex.value == index
                //           ? ColorConsts.kHeadingsAndLogosColor
                //           : ColorConsts.otherGrey,
                //       BlendMode.srcATop),
                // ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Inbox",
                  style: TextStyle(
                    color: bottombarController.selectedIndex.value == index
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
                child: bottombarController.chatController.newMessagesCount > 0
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

  PersistentBottomNavBarItem customNavBarNotification(int index) =>
      PersistentBottomNavBarItem(
        contentPadding: 0,
        icon: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppIcons.notificationsIcon,
                  height: 26,
                  fit: BoxFit.fitWidth,
                  allowDrawingOutsideViewBox: true,
                  colorFilter: ColorFilter.mode(
                      bottombarController.selectedIndex.value == index
                          ? ColorConsts.kHeadingsAndLogosColor
                          : ColorConsts.otherGrey,
                      BlendMode.srcATop),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  "Notifications",
                  style: TextStyle(
                    color: bottombarController.selectedIndex.value == index
                        ? ColorConsts.kHeadingsAndLogosColor
                        : ColorConsts.otherGrey,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                )
              ],
            ),
            Obx(() => Positioned(
                top: 5,
                right: 10,
                child: bottombarController
                            .notificationController.newNotificationCount >
                        0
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

  PersistentBottomNavBarItem customNavBarInboxPhotographer(int index) =>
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
                  // color: bottombarController.selectedIndex.value == index
                  //     ? ColorConsts.kHeadingsAndLogosColor
                  //     : ColorConsts.otherGrey,

                  colorFilter: ColorFilter.mode(
                      bottombarController.selectedIndex.value == index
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
                    color: bottombarController.selectedIndex.value == index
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
                        bottombarController.chatController.newMessagesCount > 0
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
