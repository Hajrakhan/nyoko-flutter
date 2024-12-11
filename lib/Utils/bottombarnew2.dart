// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:nyoko/Utils/consts/routes.dart';
// import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
// import 'package:nyoko/splash/auth_controller.dart';
// import 'package:get/get.dart';
// import 'package:nyoko/Utils/consts/color_consts.dart';
// import 'package:nyoko/Utils/consts/icons.dart';
// import 'package:nyoko/dashboard/screens/dashboard/dashboard.dart';

// class LayoutScaffold12 extends StatefulWidget {
//   String location;
//   LayoutScaffold12({super.key, required this.child, required this.location});

//   final Widget child;

//   @override
//   State<LayoutScaffold12> createState() => _LayoutScaffold12State();
// }

// class _LayoutScaffold12State extends State<LayoutScaffold12> {
//   BottombarController bottombarController = Get.find();
//   int _currentIndex = 0;
//   Color unselectedColor = ColorConsts.otherGrey;

//   Color selectedColor = ColorConsts.kHeadingsAndLogosColor;

//   // void _onTabSelected(int index) {
//   void _goOtherTab(BuildContext context, int index) {
//     if (index == _currentIndex) return;
//     GoRouter router = GoRouter.of(context);
//     String location = getTabs()[index].initialLocation;

//     setState(() {
//       _currentIndex = index;
//     });
//     if (index == 3) {
//       context.push('/login');
//     } else {
//       router.go(location);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: ColorConsts.kBackgroundColor,
//       body: SafeArea(child: widget.child),
//       bottomNavigationBar: BottomNavigationBar(
//           selectedLabelStyle: labelStyle(
//             Colors.red,
//           ),
//           unselectedLabelStyle: labelStyle(Colors.red),
//           backgroundColor: ColorConsts.kBackgroundColor,
//           selectedItemColor: selectedColor,
//           unselectedItemColor: unselectedColor,
//           type: BottomNavigationBarType.fixed,
//           onTap: (int index) {
//             _goOtherTab(context, index);
//           },
//           currentIndex: widget.location == '/'
//               ? 0
//               : widget.location == '/${AppRoutes.photoshootsScreen}'
//                   ? 1
//                   : widget.location == '/shop'
//                       ? 2
//                       : 3,
//           items: getTabs()),
//     );

//     //       items: getItem(bottombarController.notificationOnOtherSide)),
//   }

//   TextStyle labelStyle(Color? color) {
//     return TextStyle(
//       color: color!,
//       fontSize: 11.5,
//       fontWeight: FontWeight.w500,
//     );
//   }

//   List<MyCustomBottomNavBarItem> getTabs() {
//     return [
//       MyCustomBottomNavBarItem(
//         icon: Icon(Icons.home),
//         activeIcon: Icon(Icons.home),
//         label: 'HOME',
//         initialLocation: '/${AppRoutes.homeScreen}',
//       ),
//       MyCustomBottomNavBarItem(
//         icon: Icon(Icons.home),
//         activeIcon: Icon(Icons.explore),
//         label: 'DISCOVER',
//         initialLocation: '/${AppRoutes.photoshootsScreen}',
//       ),
//       MyCustomBottomNavBarItem(
//         icon: Icon(Icons.storefront_outlined),
//         activeIcon: Icon(Icons.storefront),
//         label: 'SHOP',
//         initialLocation: '/shop',
//       ),
//       MyCustomBottomNavBarItem(
//         icon: Icon(Icons.account_circle_outlined),
//         activeIcon: Icon(Icons.account_circle),
//         label: 'MY',
//         initialLocation: '/login',
//       ),
//     ];
//   }

//   BottomNavigationBarItem customNavBarItem(
//       String assetName, String title, indexNo,
//       {bool anyNew = false}) {
//     return BottomNavigationBarItem(
//         icon: Stack(
//           children: [
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 5),
//               child: Image.asset(
//                 assetName,
//                 fit: BoxFit.contain,
//                 color:
//                     _currentIndex == indexNo ? selectedColor : unselectedColor,
//                 colorBlendMode: BlendMode.srcATop,
//               ),
//             ),
//             if (anyNew)
//               Positioned(
//                   top: 0,
//                   right: 0,
//                   child: Container(
//                     padding: const EdgeInsets.all(1),
//                     decoration: BoxDecoration(
//                       color: Colors.red,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     constraints: const BoxConstraints(
//                       minWidth: 9,
//                       minHeight: 9,
//                     ),
//                   ))
//           ],
//         ),
//         label: title);
//   }

//   List<BottomNavigationBarItem> getItem(bool notificationOnOtherSide) {
//     if (AuthController().isVerifiedPhotographer) {
//       return [
//         customNavBarItem(
//           AppIcons.dashboardIcon,
//           "Home",
//           0,
//         ),
//         customNavBarItem(
//           AppIcons.photoshootIcon,
//           "Bookings",
//           1,
//         ),
//         customNavBarItem(
//           AppIcons.calenderIconpng,
//           "Calender",
//           2,
//         ),
//         customNavBarItem(AppIcons.chatIcon2, "Inbox", 3,
//             anyNew:
//                 // bottombarController
//                 //                 .notificationController.newNotificationCount >
//                 //             0 ||
//                 //         bottombarController.chatController.newMessagesCount > 0
//                 //     ? true
//                 //     :
//                 false),
//         customNavBarItem(AppIcons.profileIconpng, "Profile", 4,
//             anyNew: notificationOnOtherSide == true ? true : false),
//       ];
//     } else {
//       return [
//         customNavBarItem(
//           AppIcons.homeIcon,
//           "Home",
//           0,
//         ),
//         customNavBarItem(
//           AppIcons.photoshootIcon,
//           "Bookings",
//           1,
//         ),
//         customNavBarItem(AppIcons.chatIcon2, "Inbox", 2,
//             anyNew: bottombarController.chatController.newMessagesCount > 0
//                 ? true
//                 : false),
//         customNavBarItem(AppIcons.notificationsIcon, "Notifications", 3,
//             anyNew: bottombarController
//                         .chatController.haveNewNotificationsOnOtherSide >
//                     0
//                 ? true
//                 : false),
//         customNavBarItem(AppIcons.profileIconpng, "Profile", 4,
//             anyNew: notificationOnOtherSide == true ? true : false),
//       ];
//     }
//   }

//   getIcon({bool? anyNew = false, String? assetName, bool? isSelected}) {
//     return Stack(
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 5),
//           child: Image.asset(
//             assetName!,
//             fit: BoxFit.contain,
//             color: isSelected! ? selectedColor : unselectedColor,
//             colorBlendMode: BlendMode.srcATop,
//           ),
//         ),
//         if (anyNew!)
//           Positioned(
//               top: 0,
//               right: 0,
//               child: Container(
//                 padding: const EdgeInsets.all(1),
//                 decoration: BoxDecoration(
//                   color: Colors.red,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 constraints: const BoxConstraints(
//                   minWidth: 9,
//                   minHeight: 9,
//                 ),
//               ))
//       ],
//     );
//   }
// }

// class MyCustomBottomNavBarItem extends BottomNavigationBarItem {
//   final String initialLocation;

//   const MyCustomBottomNavBarItem(
//       {required this.initialLocation,
//       required Widget icon,
//       String? label,
//       Widget? activeIcon})
//       : super(icon: icon, label: label, activeIcon: activeIcon ?? icon);
// }
