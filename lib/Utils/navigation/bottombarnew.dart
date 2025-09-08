import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/icons.dart';

class BottombarController extends GetxController {
  RxInt selectedIndex = 0.obs;

  onUpdated(int index) {
    selectedIndex.value = index;
  }
}

class LayoutScaffold1 extends StatelessWidget {
  LayoutScaffold1(
      {super.key,
      this.selectedIndex = 0,
      required this.location,
      required this.child});
  String location;
  final Widget child;
  bool? isPhotographer;
  int? selectedIndex;

  BottombarController bottombarController = Get.put(BottombarController());

  Color unselectedColor = ColorConsts.otherGrey;
  Color selectedColor = ColorConsts.kHeadingsAndLogosColor;

  void _goOtherTab(BuildContext context, int index) {
    GoRouter router = GoRouter.of(context);
    String location = getItem(true)[index].initialLocation;

    if (index == bottombarController.selectedIndex.value) {
      router.go('$location?refresh=${DateTime.now().millisecondsSinceEpoch}');
    } else {
      bottombarController.selectedIndex.value = index;
      router.go(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    double size = MediaQuery.of(context).size.width;
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      ChatControllerGetx chatController = Get.find();
      chatController.getUnreadMessagesCount();
    }

    // Use WidgetsBinding to update selectedIndex after build completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AuthController().isVerifiedPhotographer) {
        bottombarController.selectedIndex.value =
            location == '/${AppRoutes.dashbaordScreen}'
                ? 0
                : location == '/photoshoots'
                    ? 1
                    : location == '/${AppRoutes.notificationScreen}'
                        ? 2
                        : location == '/${AppRoutes.settinScreen}'
                            ? 3
                            : bottombarController.selectedIndex.value;
      } else {
        bottombarController.selectedIndex.value =
            location == '/${AppRoutes.homeScreen}' ||
                    location == '/${AppRoutes.dashbaordScreen}'
                ? 0
                : location == '/${AppRoutes.mapScreen}'
                    ? 1
                    : location == '/${AppRoutes.addScreenRoute}'
                        ? 2
                        : location == '/${AppRoutes.photoshootsScreen}'
                            ? 3
                            : location == '/${AppRoutes.userProfileRoute}'
                                ? 4
                                : bottombarController.selectedIndex.value;
      }
    });
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        bottomNavigationBar: !kIsWeb
            ? bodyWidget(isTablet, context)
            : size < 800
                ? bodyWidget(isTablet, context)
                : null,
        body: SafeArea(
            top: false,
            bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? false : true,
            child: child));
  }

  Widget bodyWidget(bool isTablet, context) {
    return Obx(() {
      isPhotographer = AuthController().isVerifiedPhotographer;
      return BottomNavigationBar(
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedLabelStyle: isTablet
              ? labelStyleWeb(selectedColor)
              : labelStyle(
                  selectedColor,
                ),
          unselectedLabelStyle: isTablet
              ? labelStyleWeb(unselectedColor)
              : labelStyle(unselectedColor),
          backgroundColor: ColorConsts.kBackgroundColor,
          currentIndex: bottombarController.selectedIndex.value,
          // currentIndex:
          type: BottomNavigationBarType.fixed,
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          onTap: (int index) {
            _goOtherTab(context, index);
          },
          items: getItem(isTablet));
    });
  }

  TextStyle labelStyle(Color? color) {
    return TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
    );
  }

  TextStyle labelStyleWeb(Color? color) {
    return TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
  }

  MyCustomBottomNavBarItem customNavBarItem(
      String assetName, String title, indexNo,
      {bool anyNew = false, required String initialLocation, bool? isTablet}) {
    return MyCustomBottomNavBarItem(
      initialLocation: initialLocation,
      label: "",
      icon: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: isTablet!
                ? Image.asset(
                    assetName,
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    color: bottombarController.selectedIndex.value == indexNo
                        ? selectedColor
                        : unselectedColor,
                    colorBlendMode: BlendMode.srcATop,
                  )
                : SvgPicture.asset(
                    assetName,
                    fit: BoxFit.contain,
                    color: assetName == AppIcons.plusIconsvg
                        ? null
                        : bottombarController.selectedIndex.value == indexNo
                            ? selectedColor
                            : unselectedColor,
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
    );
  }

  List<MyCustomBottomNavBarItem> getItem(bool isTablet) {
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      ChatControllerGetx chatController = Get.find();
      return !AuthController().isVerifiedPhotographer
          ? getItemForUser(isTablet)
          : [
              customNavBarItem(
                initialLocation: '/${AppRoutes.dashbaordScreen}',
                AppIcons.dashboardIcon,
                "Home",
                0,
                isTablet: isTablet,
              ),
              customNavBarItem(
                initialLocation: '/${AppRoutes.photoshootsScreen}',
                AppIcons.photoshootIcon,
                "Bookings",
                1,
                isTablet: isTablet,
              ),
              customNavBarItem(
                initialLocation: '/${AppRoutes.notificationScreen}',
                AppIcons.notificationsIcon,
                "Notifications",
                2,
                anyNew: chatController.newNotificationCount > 0 ||
                        chatController.haveNewNotificationsOnOtherSide > 0
                    ? true
                    : false,
                isTablet: isTablet,
              ),
              customNavBarItem(
                initialLocation: '/${AppRoutes.settinScreen}',
                AppIcons.profileIconsvg,
                "Profile",
                !AuthController().isVerifiedPhotographer ? 4 : 3,
                anyNew: false,
                isTablet: isTablet,
              ),
            ];
    } else {
      return getItemForUser(isTablet);
    }
  }

  List<MyCustomBottomNavBarItem> getItemForUser(isTablet) {
    return [
      customNavBarItem(
        initialLocation: '/${AppRoutes.homeScreen}',
        AppIcons.homeIcon,
        "q",
        isTablet: isTablet,
        0,
      ),
      customNavBarItem(
          initialLocation: '/${AppRoutes.mapScreen}',
          AppIcons.locationIconsvg,
          "",
          isTablet: isTablet,
          1,
          anyNew: false),
      customNavBarItem(
          initialLocation: '/${AppRoutes.addScreenRoute}',
          AppIcons.plusIconsvg,
          "",
          isTablet: isTablet,
          2,
          anyNew: false),
      customNavBarItem(
        initialLocation: '/${AppRoutes.photoshootsScreen}',
        AppIcons.photoshootIcon,
        "",
        isTablet: isTablet,
        3,
      ),
      customNavBarItem(
          initialLocation: '/${AppRoutes.userProfileRoute}',
          AppIcons.profileIconsvg,
          "",
          4,
          isTablet: isTablet,
          anyNew: false),
    ];
  }
}

class MyCustomBottomNavBarItem extends BottomNavigationBarItem {
  final String initialLocation;

  const MyCustomBottomNavBarItem(
      {required this.initialLocation,
      required Widget icon,
      String? label,
      tooltip,
      Widget? activeIcon})
      : super(
            icon: icon,
            label: label,
            activeIcon: activeIcon ?? icon,
            tooltip: tooltip);
}
