import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/screens/notifications/reuse-widgets.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';

class NotificationAppScreen extends StatelessWidget {
  NotificationAppScreen({super.key});
  NotificationController notificationController =
      Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    notificationController.fetchAllNotifications();
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusedWidgets.topBar(title: "Notifications"),
            Expanded(
                flex: 9,
                child: ContainedTabBarView(
                  tabBarViewProperties: const TabBarViewProperties(
                      physics: NeverScrollableScrollPhysics()),
                  tabs: [
                    NotificationResuedWidgets()
                        .getNotificationTab(width * 0.37),
                    SizedBox(
                      width: width * 0.5,
                      child: const Tab(text: "Announcements"),
                    ),
                  ],
                  tabBarProperties: TabBarPropertiesGet.app,
                  views: [
                    NotificationTab(
                      isWeb: false,
                    ),
                    AnnouncementsTab(),
                  ],
                )),
            AlignmentConstants().bottomPaddingConst(context)
          ],
        ),
      ),
    );
  }
}
