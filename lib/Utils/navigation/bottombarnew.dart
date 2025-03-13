import 'package:flutter/material.dart';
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
    String location = getItem()[index].initialLocation;

    if (index == bottombarController.selectedIndex.value) {
      router.go('$location?refresh=${DateTime.now().millisecondsSinceEpoch}');
    } else {
      bottombarController.selectedIndex.value = index;
      router.go(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width;
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      ChatControllerGetx chatController = Get.find();
      chatController.getUnreadMessagesCount();
    }

    bottombarController.selectedIndex.value =
        location == '/${AppRoutes.homeScreen}' ||
                location == '/${AppRoutes.dashbaordScreen}'
            ? 0
            : location == '/photoshoots'
                ? 1
                : location == '/${AppRoutes.calenderScreen}' ||
                        location == '/${AppRoutes.inboxScreen}'
                    ? 2
                    : location == '/${AppRoutes.inboxPhotographerApp}' ||
                            location == '/${AppRoutes.notificationScreen}'
                        ? 3
                        : location == '/${AppRoutes.settinScreen}'
                            ? 4
                            : bottombarController.selectedIndex.value;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        bottomNavigationBar: size < 600
            ? Obx(() {
                isPhotographer = AuthController().isVerifiedPhotographer;
                return BottomNavigationBar(
                    selectedLabelStyle: labelStyle(
                      selectedColor,
                    ),
                    unselectedLabelStyle: labelStyle(unselectedColor),
                    backgroundColor: ColorConsts.kBackgroundColor,
                    currentIndex: bottombarController.selectedIndex.value,
                    // currentIndex:
                    type: BottomNavigationBarType.fixed,
                    selectedItemColor: selectedColor,
                    unselectedItemColor: unselectedColor,
                    onTap: (int index) {
                      _goOtherTab(context, index);
                    },
                    items: getItem());
              })
            : null,
        body: SafeArea(
            top: false,
            bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? false : true,
            child: child));
    // resizeToAvoidBottomInset: false,
    // extendBodyBehindAppBar: true,
    // extendBody: true,
    // backgroundColor: ColorConsts.kBackgroundColor,
    // bottomNavigationBar: size < 600
    //     ? Obx(() {
    //         isPhotographer = AuthController().isVerifiedPhotographer;
    //         return BottomNavigationBar(
    //             selectedLabelStyle: labelStyle(
    //               selectedColor,
    //             ),
    //             unselectedLabelStyle: labelStyle(unselectedColor),
    //             backgroundColor: ColorConsts.kBackgroundColor,
    //             currentIndex: bottombarController.selectedIndex.value,
    //             type: BottomNavigationBarType.fixed,
    //             selectedItemColor: selectedColor,
    //             unselectedItemColor: unselectedColor,
    //             onTap: (int index) {
    //               _goOtherTab(context, index);
    //             },
    //             items: getItem());
    //       })
    //     : null,
    // body: child,
    // );
  }

  TextStyle labelStyle(Color? color) {
    return TextStyle(
      color: color!,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
    );
  }

  MyCustomBottomNavBarItem customNavBarItem(
      String assetName, String title, indexNo,
      {bool anyNew = false, required String initialLocation}) {
    return MyCustomBottomNavBarItem(
        initialLocation: initialLocation,
        icon: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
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

  List<MyCustomBottomNavBarItem> getItem() {
    if (Get.find<AuthController>().isLoggedIn.value == true) {
      ChatControllerGetx chatController = Get.find();

      return [
        isPhotographer == true
            ? customNavBarItem(
                initialLocation: '/${AppRoutes.dashbaordScreen}',
                AppIcons.dashboardIcon,
                "Home",
                0,
              )
            : customNavBarItem(
                initialLocation: '/${AppRoutes.homeScreen}',
                AppIcons.homeIcon,
                "Home",
                0,
              ),
        customNavBarItem(
          initialLocation: '/${AppRoutes.photoshootsScreen}',
          AppIcons.photoshootIcon,
          "Bookings",
          1,
        ),
        isPhotographer == true
            ? customNavBarItem(
                initialLocation: '/${AppRoutes.calenderScreen}',
                AppIcons.calenderIconpng,
                "Calender",
                2,
              )
            : customNavBarItem(
                initialLocation: '/${AppRoutes.inboxScreen}',
                AppIcons.chatIcon2,
                "Inbox",
                2,
                anyNew: chatController.newMessagesCount > 0 ? true : false),
        isPhotographer == true
            ? customNavBarItem(
                initialLocation: '/${AppRoutes.inboxPhotographerApp}',
                AppIcons.chatIcon2,
                "Inbox",
                3,
                anyNew: chatController.newNotificationCount > 0 ||
                        chatController.newMessagesCount > 0
                    ? true
                    : false)
            : customNavBarItem(
                initialLocation: '/${AppRoutes.notificationScreen}',
                AppIcons.notificationsIcon,
                "Notifications",
                3,
                anyNew: chatController.newNotificationCount > 0 ? true : false),
        customNavBarItem(
            initialLocation: '/${AppRoutes.settinScreen}',
            AppIcons.profileIconpng,
            "Profile",
            4,
            anyNew: chatController.haveNewNotificationsOnOtherSide > 0),
      ];
    } else {
      return [
        customNavBarItem(
          initialLocation: '/${AppRoutes.homeScreen}',
          AppIcons.homeIcon,
          "Home",
          0,
        ),
        customNavBarItem(
          initialLocation: '/${AppRoutes.photoshootsScreen}',
          AppIcons.photoshootIcon,
          "Bookings",
          1,
        ),
        customNavBarItem(
            initialLocation: '/${AppRoutes.inboxScreen}',
            AppIcons.chatIcon2,
            "Inbox",
            2,
            anyNew: false),
        customNavBarItem(
            initialLocation: '/${AppRoutes.notificationScreen}',
            AppIcons.notificationsIcon,
            "Notifications",
            3,
            anyNew: false),
        customNavBarItem(
            initialLocation: '/${AppRoutes.settinScreen}',
            AppIcons.profileIconpng,
            "Profile",
            4,
            anyNew: false),
      ];
    }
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
