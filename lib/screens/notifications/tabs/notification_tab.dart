import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:badges/badges.dart' as badges;
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';

import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/screens/notifications/controller/notification_controller.dart';
import 'package:nyoko/screens/notifications/widgets/nothing-found.dart';
import 'package:nyoko/screens/notifications/widgets/notification_loading.dart';
import 'package:nyoko/screens/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NotificationTab extends StatelessWidget {
  NotificationTab({super.key, this.isWeb});
  bool? isWeb;
  final RefreshController notificationRefreshController =
      RefreshController(initialRefresh: false);
  final SettingController settingController = Get.find();
  final yourScrollController = ScrollController();
  NotificationController notificationController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.topCenter,
        child: SmartRefresher(
            controller: notificationRefreshController,
            onRefresh: () {
              notificationController.getNotifications();
              notificationController.notificationsList.refresh();
              notificationRefreshController.refreshCompleted();
            },
            child: isWeb == true ? web(context) : app(context)));
  }

  Widget web(context) {
    return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WebReusedWidgets.headingWidget("Notifications"),
          Obx(() => notificationController.notifications.isNotEmpty
              ? Expanded(
                  child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          left: MediaQuery.of(context).size.width * 0.08,
                          right: 0,
                          bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          getButton(
                              notificationController.readAllNotifications,
                              'Read all',
                              ColorConsts.kAcceptButtonColor,
                              Icons.check_circle),
                          getButton(
                              notificationController.deleteNotifications,
                              'Delete all',
                              ColorConsts.kCancelButtonColor,
                              Icons.delete),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: RawScrollbar(
                        thumbColor: ColorConsts.kCardsColor,
                        radius: Radius.circular(20),
                        thumbVisibility: true,
                        controller: yourScrollController,
                        thickness: 10,
                        trackVisibility: true,
                        child: ListView(
                          controller: yourScrollController,
                          padding: EdgeInsets.zero,
                          children: [
                            if (notificationController
                                .todayNotifications.isNotEmpty)
                              _buildSection(
                                  'Today',
                                  notificationController.todayNotifications,
                                  context),

                            if (notificationController
                                .oldNotifications.isNotEmpty)
                              _buildSection(
                                  'Old Notifications',
                                  notificationController.oldNotifications,
                                  context),

                            // if (notificationController
                            //     .thisWeekNotifications.isNotEmpty)
                            //   _buildSection(
                            //       'This Week',
                            //       notificationController.thisWeekNotifications,
                            //       context),
                            // if (notificationController
                            //     .thisMonthNotifications.isNotEmpty)
                            //   _buildSection(
                            //       'This Month',
                            //       notificationController.thisMonthNotifications,
                            //       context),

                            // if (notificationController
                            //     .thisYearNotifications.isNotEmpty)
                            //   _buildSection(
                            //       'This Year',
                            //       notificationController.thisYearNotifications,
                            //       context),
                            // if (notificationController
                            //     .previousYearsNotifications.isNotEmpty)
                            //   _buildSection(
                            // 'Earlier',
                            // notificationController.previousYearsNotifications,
                            // context),
                          ],
                        ),
                      ),
                    ),
                  ],
                ))
              : nothingFound(
                  'You don\'t have any new notifications yet, but when you do, you\'ll see them here.',
                  true,
                  context))
        ]);
  }

  Widget _buildSection(
      String title, List<NotificationModel> notifications, context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.08,
          child: Text(title,
              style: WebStyles.h6(color: ColorConsts.kBodyTextColor)),
        ),
        Expanded(
          child: Column(
            children: notifications.map((notification) {
              return notificationTile(notification, context, () {
                if (notification.type == 'approval_request_approved') {
                  Notifications().markNotificationAsRead(notification.id);

                  if (AuthController().isVerifiedPhotographer) {
                    GoRouter.of(context)
                        .replace('/${AppRoutes.dashbaordScreen}');
                  } else {
                    AuthController().setDataVerified();
                    settingController.switchProfile(context, true);
                  }
                } else {
                  notificationController.onTapNotification(
                      notification, context);
                  notification.read = true;
                  notificationController.notificationsList.refresh();
                }
              }, true);
            }).toList(),
          ),
        )
      ],
    );
  }

  Widget app(context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            getButton(notificationController.readAllNotifications, 'Read all',
                ColorConsts.kAcceptButtonColor, Icons.check_circle),
            getButton(notificationController.deleteNotifications, 'Delete all',
                ColorConsts.kCancelButtonColor, Icons.delete),
          ],
        ),
        const SizedBox(
          height: 10,
        ),
        Obx(() => notificationController.isLoading.value == true
            ? Expanded(child: lazyLoading(false))
            // : Text(notificationController.isLoading.value.toString()),
            : notificationController.notifications.isEmpty
                ? nothingFound(
                    'You don\'t have any new notifications yet, but when you do, you\'ll see them here.',
                    false,
                    context)
                : Expanded(
                    flex: 1,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: notificationController.notifications.length,
                      itemBuilder: (context, index) {
                        return notificationTile(
                            notificationController.notifications[index],
                            context, () {
                          if (notificationController
                                  .notifications[index].type ==
                              'approval_request_approved') {
                            Notifications().markNotificationAsRead(
                                notificationController.notifications[index].id);
                            if (AuthController().isVerifiedPhotographer) {
                              GoRouter.of(context)
                                  .go('/${AppRoutes.dashbaordScreen}');
                            } else {
                              AuthController().setDataVerified();
                              settingController.switchProfile(context, true);
                            }
                          } else {
                            notificationController.onTapNotification(
                                notificationController.notifications[index],
                                context);
                            notificationController.notifications[index].read =
                                true;
                            notificationController.notificationsList.refresh();
                          }
                        }, false);
                      },
                    ),
                  )),
      ],
    );
  }

  Widget lazyLoading(isWeb) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: 6,
        itemBuilder: (context, index) {
          return ShimmerNotification();
        });
  }

  Widget getButton(onTap, String? text, Color color, IconData icon) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(top: 10),
        alignment: Alignment.centerRight,
        child: GestureDetector(
          onTap: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(
                width: 5,
              ),
              Text(text!, style: AppStyles.smallBodySemiBold(color)),
            ],
          ),
        ),
      );
  Widget notificationTile(
          NotificationModel notification, context, Function() onTap, isWeb) =>
      InkWell(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(right: isWeb! ? 20 : 0, top: 5, bottom: 5),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            border: Border.all(
                color: isWeb == true
                    ? ColorConsts.kCardsColor
                    : ColorConsts.kBackgroundColor,
                width: 2,
                style: BorderStyle.solid),
            color: notification.read == true
                ? Colors.black
                : ColorConsts.kCardsColor,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              notificationIcon(notification),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badges.Badge(
                      showBadge: notification.read == false,
                      child: Text('${notification.title}',
                          style: AppStyles.bodyBold()),
                    ),
                    const SizedBox(height: 5),
                    Text(notification.description ?? '',
                        maxLines: 10,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.smallBody(
                            ColorConsts.kHeadingsAndLogosColor)),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(timeAgo(notification.created),
                            style: AppStyles.h10()),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  notificationIcon(notification) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: notification.read == true ? Colors.white : Colors.red,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: notification.read == false
              ? const Icon(
                  Icons.notifications,
                  size: 15,
                  color: Colors.white,
                )
              : const Icon(
                  Icons.notifications,
                  size: 15,
                  color: Colors.black,
                ),
        ),
      );
}
