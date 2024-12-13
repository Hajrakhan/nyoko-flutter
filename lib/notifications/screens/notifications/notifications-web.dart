import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/reuse-widgets.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';

class NotificationsScreenWeb extends StatelessWidget {
  NotificationsScreenWeb({super.key});
  NotificationController notificationController =
      Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    notificationController.fetchAllNotifications();

    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
            padding: EdgeInsets.only(
                left: AlignmentConstants.getHorizontalPaddingWeb(context),
                right: AlignmentConstants.getHorizontalPaddingWeb(context),
                top: 60),
            child: ContainedTabBarView(
              tabBarViewProperties: const TabBarViewProperties(
                  physics: NeverScrollableScrollPhysics()),
              tabs: [
                NotificationResuedWidgets().getNotificationTab(width * 0.42),
                SizedBox(
                  width: width * 0.42,
                  child: const Tab(text: "Announcements"),
                ),
              ],
              tabBarProperties: TabBarPropertiesGet.app,
              views: [
                NotificationTab(
                  isWeb: true,
                ),
                AnnouncementsTab(),
              ],
            )));
  }
}
