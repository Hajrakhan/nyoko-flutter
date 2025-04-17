import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/reuse-widgets.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';
import 'package:nyoko/splash/auth_controller.dart';

class NotificationTabs extends StatelessWidget {
  final bool isWeb;
  final NotificationController notificationController;

  const NotificationTabs({
    Key? key,
    required this.isWeb,
    required this.notificationController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ContainedTabBarView(
      onChange: (v) {
        notificationController.tabNumber.value = v;
      },
      tabs: _buildTabs(context),
      tabBarProperties: TabBarPropertiesGet.app(isScrollable: false),
      views: _buildViews(),
    );
  }

  List<Widget> _buildTabs(context) {
    double width = MediaQuery.of(context).size.width;
    double tabWidth = width * 0.25;
    double tabWidth2 = width * 0.32;

    final authController = Get.find<AuthController>();
    final isVerified = authController.isVerifiedPhotographer;
    final isDataVerified = authController.isDataVerified;

    return [
      if (isVerified) ...[
        Container(
            padding: EdgeInsets.symmetric(horizontal: 18),
            width: tabWidth2,
            child: NotificationResuedWidgets().getTab(
              "Photographer",
              notificationController.getPhotographerUnreadCount > 0
                  ? true
                  : false,
              notificationController.getPhotographerUnreadCount.toString(),
            )),
        Container(
            padding: EdgeInsets.symmetric(horizontal: 18),
            width: tabWidth,
            child: NotificationResuedWidgets().getTab(
              "Client",
              notificationController.getUserUnreadCount > 0 ? true : false,
              notificationController.getUserUnreadCount.toString(),
            )),
      ] else ...[
        Container(
            padding: EdgeInsets.symmetric(horizontal: 18),
            width: isDataVerified ? tabWidth : width * 0.42,
            child: NotificationResuedWidgets().getTab(
              isDataVerified ? "Client" : "Notifications",
              notificationController.getUserUnreadCount > 0 ? true : false,
              notificationController.getUserUnreadCount.toString(),
            )),
        if (isDataVerified)
          Container(
              padding: EdgeInsets.symmetric(horizontal: 18),
              width: tabWidth2,
              child: NotificationResuedWidgets().getTab(
                "Photographer",
                notificationController.getPhotographerUnreadCount > 0
                    ? true
                    : false,
                notificationController.getPhotographerUnreadCount.toString(),
              )),
      ],
      SizedBox(
        width: tabWidth2,
        child: Tab(text: "Announcements"),
      )
    ];
  }

  List<Widget> _buildViews() {
    final authController = Get.find<AuthController>();
    final isDataVerified = authController.isDataVerified;

    return [
      NotificationTab(isWeb: isWeb),
      if (isDataVerified) NotificationTab(isWeb: isWeb),
      AnnouncementsTab(),
    ];
  }
}
