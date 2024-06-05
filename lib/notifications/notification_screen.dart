import 'package:badges/badges.dart' as badges;
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/functions/tab_bar_properties.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/notifications/tabs/annoucements_tab.dart';
import 'package:nyoko/notifications/tabs/notification_tab.dart';
import 'package:nyoko/notifications/tabs/chat_tab.dart';
import 'package:shimmer/shimmer.dart';

class NotificationsScreen extends StatelessWidget {
  NotificationController notificationController = Get.find();

  @override
  Widget build(BuildContext context) {
    final tabWidth = [
      MediaQuery.of(context).size.width * 0.28,
      MediaQuery.of(context).size.width * 0.39,
      MediaQuery.of(context).size.width * 0.21,
    ];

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
            ReusedWidgets.topBar(title: AppString.inbox),
            Expanded(
              flex: 9,
              child: ContainedTabBarView(
                tabs: [
                  SizedBox(
                    width: tabWidth[0],
                    child: getTab(
                      AppString.notificationTab1,
                      notificationController.chats.isNotEmpty
                          ? notificationController.getUnreadMessages(context) >
                              0
                          : false,
                      '${notificationController.getUnreadMessages(context)}',
                    ),
                  ),
                  Obx(() => SizedBox(
                        width: tabWidth[1],
                        child: getTab(
                          AppString.notificationTab2,
                          notificationController.notifications.isNotEmpty
                              ? notificationController.notifications
                                      .map((e) => e.read == false ? 1 : 0)
                                      .reduce(
                                          (value, element) => value + element) >
                                  0
                              : false,
                          '${notificationController.notifications.isNotEmpty ? notificationController.notifications.map((e) => e.read == false ? 1 : 0).reduce((value, element) => value + element) : 0}',
                        ),
                      )),
                  SizedBox(
                    width: tabWidth[2],
                    child: Tab(text: AppString.notificationTab3),
                  ),
                ],
                onChange: (index) {
                  notificationController.pagingController.value.itemList = [];

                  if (index == 0) {
                    notificationController.pagingController.value.refresh();
                  }
                },
                tabBarProperties: tabBarProperties,
                views: [ChatTab(), NotificationTab(), AnnouncementsTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
            child: Text('title'),
          ),
        ),
      );
}
