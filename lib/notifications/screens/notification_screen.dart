import 'package:badges/badges.dart' as badges;
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';
import 'package:shimmer/shimmer.dart';

class NotificationsScreenUser extends StatelessWidget {
  NotificationController notificationController = Get.find();

  NotificationsScreenUser({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return web(context, width);
      } else {
        return app(context, width);
      }
    });
  }

  Widget web(context, width) {
    return Scaffold(
        appBar: MyAppBar(),
        body: Padding(
            padding: EdgeInsets.only(
                left: AlignmentConstants.getHorizontalPaddingWeb(context),
                right: AlignmentConstants.getHorizontalPaddingWeb(context),
                top: 60),
            child: containedTabBarWidget(width, true)));
  }

  Widget app(context, width) {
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
            Expanded(flex: 9, child: containedTabBarWidget(width, false)),
          ],
        ),
      ),
    );
  }

  containedTabBarWidget(width, isWeb) => ContainedTabBarView(
        tabBarViewProperties: isWeb == true
            ? const TabBarViewProperties(
                physics: NeverScrollableScrollPhysics())
            : const TabBarViewProperties(),
        tabs: [
          getNotificationTab(isWeb ? width * 0.42 : width * 0.37),
          SizedBox(
            width: isWeb ? width * 0.42 : width * 0.5,
            child: const Tab(text: "Announcements"),
          ),
        ],
        tabBarProperties: TabBarPropertiesGet.app,
        views: [
          NotificationTab(
            isWeb: isWeb,
          ),
          AnnouncementsTab(),
        ],
      );

  getNotificationTab(tabWidth) => Obx(() => SizedBox(
        width: tabWidth,
        child: getTab(
          AppString.notificationTab2,
          notificationController.notifications.isNotEmpty
              ? notificationController.notifications
                      .map((e) => e.read == false ? 1 : 0)
                      .reduce((value, element) => value + element) >
                  0
              : false,
          '${notificationController.notifications.isNotEmpty ? notificationController.notifications.map((e) => e.read == false ? 1 : 0).reduce((value, element) => value + element) : 0}',
        ),
      ));

  Widget getTab(title, bool showBadge, String text) => Tab(
        child: badges.Badge(
          position: badges.BadgePosition.topEnd(
              top: text.length > 1 ? -11 : -13,
              end: text.length > 1 ? -22 : -16),
          showBadge: showBadge,
          badgeContent: Text(
            text,
            style: TextStyle(
                color: ColorConsts.kCancelButtonColor,
                fontWeight: FontWeight.w500,
                fontSize: (text.length > 1) ? 10 : 12),
          ),
          badgeStyle: badges.BadgeStyle(
            padding: EdgeInsets.all(text.length > 1 ? 4 : 5),
            badgeColor: ColorConsts.kCancelButtonColor
                .withOpacity(0.2), // Adjust the opacity as needed
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(
                color: ColorConsts.kCancelButtonColor, width: 1),
          ),
          child: Text(title),
        ),
      );

  Widget getTabLoading() => Tab(
        child: Shimmer.fromColors(
          baseColor: ColorConsts.kCardsColor, // Light grey
          highlightColor: ColorConsts.kBodyTextColor,
          child: badges.Badge(
            badgeContent: const Text("text",
                style: TextStyle(
                  color: ColorConsts.kCancelButtonColor,
                  fontWeight: FontWeight.w500,
                )),
            badgeStyle: badges.BadgeStyle(
              badgeColor: ColorConsts.kCancelButtonColor
                  .withOpacity(0.2), // Adjust the opacity as needed
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(
                  color: ColorConsts.kCancelButtonColor, width: 1),
            ),
            child: const Text('title'),
          ),
        ),
      );
}
