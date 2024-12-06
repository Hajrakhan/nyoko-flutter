import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/dashboard/screens/dashboard/dashboard.dart';

class LayoutScaffold1 extends StatelessWidget {
  LayoutScaffold1({super.key, this.selectedIndex = 0});
  int? selectedIndex;
  BottombarController bottombarController = Get.find();

  Color unselectedColor = ColorConsts.otherGrey;
  Color selectedColor = ColorConsts.kHeadingsAndLogosColor;
  Map<int, GlobalKey<NavigatorState>> navigatorKeys = {
    0: GlobalKey<NavigatorState>(),
    1: GlobalKey<NavigatorState>(),
    2: GlobalKey<NavigatorState>(),
  };

  void _onTabSelected(int index) {
    bottombarController.selectedIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: ColorConsts.kBackgroundColor,
          bottomNavigationBar: SafeArea(
            child: BottomNavigationBar(
                selectedLabelStyle: labelStyle(
                  selectedColor,
                ),
                unselectedLabelStyle: labelStyle(unselectedColor),
                backgroundColor: ColorConsts.kBackgroundColor,
                currentIndex: bottombarController.selectedIndex.value,
                type: BottomNavigationBarType.fixed, // Fixed
                selectedItemColor: selectedColor,
                unselectedItemColor: unselectedColor,
                onTap: _onTabSelected,
                items: getItem(bottombarController.notificationOnOtherSide)),
          ),
          body: buildNavigator(),
        ));
  }

  buildNavigator() {
    return Navigator(
      key: navigatorKeys[bottombarController.selectedIndex.value],
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == '/${AppRoutes.photographerProfileScreen}') {
          // Handle your outside screen route here
          return MaterialPageRoute(
            builder: (_) =>
                DashboardScreen(), // Replace with your actual outside screen widget
          );
        }
        return MaterialPageRoute(
            builder: (_) => bottombarController.pages
                .elementAt(bottombarController.selectedIndex.value));
      },
    );
  }

  TextStyle labelStyle(Color? color) {
    return TextStyle(
      color: color!,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
    );
  }

  BottomNavigationBarItem customNavBarItem(
      String assetName, String title, indexNo,
      {bool anyNew = false}) {
    return BottomNavigationBarItem(
        icon: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Image.asset(
                assetName,
                fit: BoxFit.contain,
                color: bottombarController.selectedIndex.value == indexNo
                    ? selectedColor
                    : unselectedColor,
                colorBlendMode: BlendMode.srcATop,
              ),
            ),
            if (anyNew)
              Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 9,
                      minHeight: 9,
                    ),
                  ))
          ],
        ),
        label: title);
  }

  List<BottomNavigationBarItem> getItem(bool notificationOnOtherSide) {
    if (AuthController().isVerifiedPhotographer) {
      return [
        customNavBarItem(
          AppIcons.dashboardIcon,
          "Home",
          0,
        ),
        customNavBarItem(
          AppIcons.photoshootIcon,
          "Bookings",
          1,
        ),
        customNavBarItem(
          AppIcons.calenderIconpng,
          "Calender",
          2,
        ),
        customNavBarItem(AppIcons.chatIcon2, "Inbox", 3,
            anyNew: bottombarController
                            .notificationController.newNotificationCount >
                        0 ||
                    bottombarController.chatController.newMessagesCount > 0
                ? true
                : false),
        customNavBarItem(AppIcons.profileIconpng, "Profile", 4,
            anyNew: notificationOnOtherSide == true ? true : false),
      ];
    } else {
      return [
        customNavBarItem(
          AppIcons.homeIcon,
          "Home",
          0,
        ),
        customNavBarItem(
          AppIcons.photoshootIcon,
          "Bookings",
          1,
        ),
        customNavBarItem(AppIcons.chatIcon2, "Inbox", 2,
            anyNew: bottombarController.chatController.newMessagesCount > 0
                ? true
                : false),
        customNavBarItem(AppIcons.notificationsIcon, "Notifications", 3,
            anyNew: bottombarController
                        .notificationController.newNotificationCount >
                    0
                ? true
                : false),
        customNavBarItem(AppIcons.profileIconpng, "Profile", 4,
            anyNew: notificationOnOtherSide == true ? true : false),
      ];
    }
  }
}
