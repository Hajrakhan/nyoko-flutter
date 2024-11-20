import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:badges/badges.dart' as badges;

import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class NotificationTab extends StatelessWidget {
  NotificationTab({super.key});
  final RefreshController notificationRefreshController =
      RefreshController(initialRefresh: false);
  final NotificationController notificationController = Get.find();
  final SettingController settingController = Get.find();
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
          child: Column(
            children: [
              Row(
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
                  //delete all icon same as mark all as read
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Obx(() => notificationController.notifications.isNotEmpty
                  ? Expanded(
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
                              settingController.switchProfile(context);
                            }
                            notificationController.onTapNotification(
                                notificationController.notifications[index],
                                context);
                            notificationController.notifications[index].read =
                                true;
                            notificationController.notificationsList.refresh();
                          });
                        },
                      ),
                    )
                  : nothingFound(
                      'You don\'t have any new notifications yet, but when you do, you\'ll see them here.',
                    )),
            ],
          ),
        ));
  }

  Widget getButton(onTap, String? text, Color color, IconData icon) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(top: 10),
        alignment: Alignment.centerRight,
        //glass effect
        decoration: BoxDecoration(
          color: ColorConsts.kBackgroundColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.2),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 20,
                  // color: const Color.fromARGB(255, 56, 2, 2),
                  color: color),
              const SizedBox(
                width: 5,
              ),
              Text(
                text!,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
  Widget notificationTile(
          NotificationModel notification, context, Function() onTap) =>
      InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: notification.read == true
                ? Colors.black
                : ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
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
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badges.Badge(
                      showBadge: notification.read == false,
                      child: Text(
                        '${notification.title}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification.description ?? '',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          timeAgo(notification.created),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
