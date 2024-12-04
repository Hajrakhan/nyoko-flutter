import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/text_consts/notification_types.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-web.dart';
import 'package:nyoko/bookings/booking-detail/widgets/booking-detail-widgets.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/models/announcement.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/packages/notifications/controller/chat_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class NotificationController extends GetxController {
  PhotoshootController photoshootController = Get.find();
  RxList<NotificationModel> notificationsList = <NotificationModel>[].obs;
  RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  RxBool announcementsLoading = false.obs;
  ChatControllerGetx chatControllerGetx = Get.find();
  oninit() {}
  @override
  void onInit() {
    fetchAllNotifications();

    super.onInit();
  }

  fetchAllNotifications() async {
    getNotifications();
    fetchAnnouncements(offset: 0, limit: 10);
  }

  //NOTIFICATIONS
  Future<void> getNotifications() async {
    notificationsList.value = await Notifications().getNotifications();
    notificationsList.refresh();
  }

  List<NotificationModel> get notifications {
    if (AuthController().isVerifiedPhotographer) {
      return notificationsList
          .where((notification) => notification.forRole == 'photographer')
          .toList();
    } else {
      return notificationsList
          .where((notification) => notification.forRole == 'user')
          .toList();
    }
  }

  List<NotificationModel> get todayNotifications {
    final now = DateTime.now();
    return notifications
        .where((n) =>
            n.created != null &&
            n.created!.year == now.year &&
            n.created!.month == now.month &&
            n.created!.day == now.day)
        .toList();
  }

  List<NotificationModel> get oldNotifications {
    final now = DateTime.now();
    return notifications
        .where((n) => n.created != null && n.created!.day != now.day)
        .toList();
  }

  List<NotificationModel> get thisWeekNotifications {
    final now = DateTime.now();
    final startOfWeek = now.subtract(
        Duration(days: now.weekday - 1)); // Start of the week (Monday)
    return notifications
        .where((n) =>
            n.created != null &&
            n.created!.isAfter(startOfWeek) &&
            n.created!.isBefore(now) &&
            !todayNotifications.contains(n))
        .toList();
  }

  List<NotificationModel> get thisMonthNotifications {
    final now = DateTime.now();
    return notifications
        .where((n) =>
            n.created != null &&
            n.created!.year == now.year &&
            n.created!.month == now.month &&
            !thisWeekNotifications.contains(n) &&
            !todayNotifications.contains(n))
        .toList();
  }

  List<NotificationModel> get thisYearNotifications {
    final now = DateTime.now();
    return notifications
        .where((n) =>
            n.created != null &&
            n.created!.year == now.year &&
            !thisMonthNotifications.contains(n) &&
            !thisWeekNotifications.contains(n) &&
            !todayNotifications.contains(n))
        .toList();
  }

  List<NotificationModel> get previousYearsNotifications {
    final now = DateTime.now();
    return notifications
        .where((n) => n.created != null && n.created!.year < now.year)
        .toList();
  }

  void addNotification(NotificationModel notification) {
    if (!notificationsList
        .contains((element) => element.id != notification.id)) {
      notificationsList.insert(0, notification);
    }
  }

  void sendPushNotification(NotificationModel notification) async {
    final notificationPush = FlutterLocalNotificationsPlugin();
    notificationPush.show(
        notification.id,
        notification.title,
        notification.description,
        const NotificationDetails(
          android: AndroidNotificationDetails('channel id', 'channel name',
              largeIcon: DrawableResourceAndroidBitmap('app_icon'),
              importance: Importance.max,
              priority: Priority.high,
              ongoing: false,
              autoCancel: false,
              playSound: true,
              enableVibration: true,
              icon: 'app_icon',
              styleInformation: BigTextStyleInformation(''),
              actions: []),
        ),
        payload: notification.url);
  }

  readAllNotifications() async {
    if (notificationsList.isEmpty) return;
    if (notificationsList.every((element) => element.read == true)) return;
    for (var i = 0; i < notificationsList.length; i++) {
      notificationsList[i].read = true;
    }
    notificationsList.refresh();

    await Notifications().markAllAsRead();
  }

  Future<void> deleteNotifications() async {
    notificationsList.value = [];
    await Notifications().deleteNotifications();
  }

  onTapNotification(NotificationModel notification, context) async {
    if (notification.read == false) {
      notifications
          .where((element) => element.id == notification.id)
          .first
          .read = true;
      Notifications().markNotificationAsRead(notification.id);
    }

    if (notification.type == NotificationTypes.approvalRequestApproved ||
        notification.type == NotificationTypes.completeYourProfile) {
      //refresh users
      LocalStorage storage = LocalStorage('nyoko');
      storage.deleteItem('data_verified');
      storage.setItem('data_verified', true);
    }
    print(notification.url);

    String url = notification.url!.replaceFirst('https://api.nyoko.com', "");

    if (url.isNotEmpty) {
      RegExp regex = RegExp(r'^\/photoshoot-details\/\d+$');
      double screenWidth = MediaQuery.of(context).size.width;

      if (regex.hasMatch(url) && screenWidth > 600) {
        final bookingId = url.split('/').last;
        Get.delete<BookingDetailController>();
        BookingDetailController photoshootController =
            Get.put(BookingDetailController());
        photoshootController.selectedBooking == null;
        await photoshootController.getBookingByIdBe(bookingId);
        if (photoshootController.selectedBooking == null) {
          showSnackBar("Booking not found", false, context);
        } else {
          BookingDetailWeb.show(context: context);
        }
      } else {
        GoRouter.of(context).push(url, extra: {"app": true});
        await getNotifications();
      }
    }
  }

  Future<void> fetchAnnouncements(
      {required int offset, required int limit}) async {
    announcementsLoading.value = true;
    announcements.value =
        await AnnouncementsData.getAnnouncements(offset: offset, limit: limit);
    announcementsLoading.value = false;
  }

  NotificationModel? get haveNewNotificationsOnOtherSide {
    if (AuthController().isVerifiedPhotographer) {
      return notificationsList.firstWhereOrNull((notification) =>
          notification.forRole == 'user' && notification.read == false);
    } else {
      return notificationsList.firstWhereOrNull((notification) =>
          notification.forRole == 'photographer' && notification.read == false);
    }
  }

  int get newNotificationCount {
    int notificationcount =
        notifications.where((element) => element.read == false).toList().length;
    return notificationcount;
  }

  notificationRecieved(NotificationModel notification) {
    addNotification(notification);
    if ((notification.forRole == "photographer" &&
            AuthController().isVerifiedPhotographer) ||
        (notification.forRole == "user" &&
            !AuthController().isVerifiedPhotographer)) {
      //check for notification type and refresh data
      if (notification.type == 'new_chat') {
        chatControllerGetx.getChats();
      } else if (notification.type == 'booking_request_sent') {
        photoshootController.getBookingsBe();
      } else if (notification.type == 'new_booking_request') {
        photoshootController.getBookingsBe();
      } else if (notification.type == 'booking_accepted_by_photographer') {
        photoshootController.getBookingsBe();
      } else if (notification.type == 'booking_cancelled_by_photographer') {
        //refresh offers
        photoshootController.getBookingsBe();
      } else if (notification.type == 'booking_completed') {
        //refresh products
        photoshootController.getBookingsBe();
      } else if (notification.type == 'booking_expired') {
        //refresh services
        photoshootController.getBookingsBe();
      } else if (notification.type == 'approval_request_approved') {
        //refresh users
        LocalStorage storage = LocalStorage('nyoko');
        storage.deleteItem('data_verified');
        storage.setItem('data_verified', true);
      } else if (notification.type == 'approval_request_rejected') {
        //refresh notifications
        getNotifications();
      }
    }
  }
}
