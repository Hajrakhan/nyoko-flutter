import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/reuse-widgets.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/chat-widget.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';
import 'package:nyoko/splash/auth_controller.dart';

class InboxTab extends StatelessWidget {
  final bool isWeb;
  ChatControllerGetx controllerGetx = Get.find();

  InboxTab({
    Key? key,
    required this.isWeb,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ContainedTabBarView(
      onChange: (v) {
        controllerGetx.tabNumber.value = v;
      },
      tabs: _buildTabs(context),
      tabBarProperties: TabBarPropertiesGet.app(isScrollable: false),
      views: _buildViews(),
    );
  }

  List<Widget> _buildTabs(context) {
    final authController = Get.find<AuthController>();
    final isVerified = authController.isVerifiedPhotographer;
    final isDataVerified = authController.isDataVerified;

    return [
      if (isVerified) ...[
        NotificationResuedWidgets().getTab(
          "Photographer",
          controllerGetx.unreadNotifications.value.photographerUnreadChats! > 0
              ? true
              : false,
          controllerGetx.unreadNotifications.value.photographerUnreadChats
              .toString(),
        ),
        NotificationResuedWidgets().getTab(
          "Client",
          controllerGetx.unreadNotifications.value.userUnreadChats! > 0
              ? true
              : false,
          controllerGetx.unreadNotifications.value.userUnreadChats.toString(),
        ),
      ] else ...[
        NotificationResuedWidgets().getTab(
          isDataVerified ? "Client" : "Notifications",
          controllerGetx.unreadNotifications.value.userUnreadChats! > 0
              ? true
              : false,
          controllerGetx.unreadNotifications.value.userUnreadChats.toString(),
        ),
        if (isDataVerified)
          NotificationResuedWidgets().getTab(
            "Photographer",
            controllerGetx.unreadNotifications.value.photographerUnreadChats! >
                    0
                ? true
                : false,
            controllerGetx.unreadNotifications.value.photographerUnreadChats
                .toString(),
          ),
      ],
    ];
  }

  List<Widget> _buildViews() {
    final authController = Get.find<AuthController>();
    final isDataVerified = authController.isDataVerified;

    return [
      ChatAppWidget(),
      if (isDataVerified) ChatAppWidget(),
    ];
  }
}
