import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:nyoko/notifications/widgets/annoumcement_card.dart';
import 'package:nyoko/notifications/widgets/nothing-found.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AnnouncementsTab extends StatelessWidget {
  NotificationController notificationController = Get.find();
  final RefreshController announcementRefreshController = RefreshController();

  AnnouncementsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return announcementWidget(context, true);
      } else {
        return announcementWidget(context, false);
      }
    });
  }

  Widget announcementWidget(context, isWeb) {
    if (notificationController.announcements.isEmpty) {
      return nothingFound(
          'You don\'t have any new announcements yet, but when you do, you\'ll see them here',
          false,
          context);
    }
    // return Container();
    if (notificationController.announcementsLoading.value == true) {
      return Container(
          alignment: Alignment.topCenter,
          child: const Center(
              child: SpinKitCircle(
            color: ColorConsts.kHeadingsAndLogosColor,
          )));
    } else {
      return Container(
          alignment: Alignment.topCenter,
          child: SmartRefresher(
            controller: announcementRefreshController,
            onRefresh: () async {
              await notificationController.fetchAnnouncements(
                  limit: 10, offset: 0);

              announcementRefreshController.refreshCompleted();
            },
            child: Expanded(
              child: GridView.builder(
                itemCount: notificationController.announcements.length,
                padding: isWeb == true
                    ? EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal:
                            notificationController.announcements.length == 1
                                ? MediaQuery.of(context).size.width * 0.19
                                : 0)
                    : EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      !isWeb || notificationController.announcements.length == 1
                          ? 1
                          : 3,
                  crossAxisSpacing: isWeb ? 40 : 10.0,
                  mainAxisSpacing: isWeb ? 20 : 10.0,
                  childAspectRatio: isWeb
                      ? notificationController.announcements.length == 1
                          ? 1.5
                          : 0.87
                      : 1.05,
                ),
                itemBuilder: (context, index) {
                  return announcementCard(
                      time: timeAgo(
                          notificationController.announcements[index].created),
                      date:
                          '${notificationController.announcements[index].created!.day}/${notificationController.announcements[index].created!.month}/${notificationController.announcements[index].created!.year}',
                      title:
                          '${notificationController.announcements[index].title}',
                      description:
                          '${notificationController.announcements[index].description}',
                      id: '${notificationController.announcements[index].id}',
                      image:
                          '${notificationController.announcements[index].featuredImage}',
                      url: notificationController.announcements[index].url,
                      location: 'Doha, Qatar',
                      category: 'Announcement',
                      context: context);
                },
              ),
            ),
          ));
    }
  }
}
