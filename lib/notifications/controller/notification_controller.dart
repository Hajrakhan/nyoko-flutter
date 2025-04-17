import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/Utils/text_consts/notification_types.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/models/announcement.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class NotificationController extends GetxController {
  RxList<NotificationModel> notificationsList = <NotificationModel>[].obs;
  RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  RxBool isLoading = false.obs;
  ChatControllerGetx chatControllerGetx = Get.find();
  RxInt tabNumber = 0.obs;

  fetchAllNotifications() async {
    tabNumber.value = 0;
    getNotifications();
    fetchAnnouncements(offset: 0, limit: 10);
  }

  //NOTIFICATIONS
  Future<void> getNotifications() async {
    isLoading.value = true;
    notificationsList.value = await Notifications().getNotifications();
    notificationsList.refresh();
    isLoading.value = false;
  }

  List<NotificationModel> getNotificationsByRole(String role) {
    isLoading.value = true;
    if (role == "photographer") {
      return notificationsList
          .where((notification) => notification.forRole == 'photographer')
          .toList();
    } else {
      return notificationsList
          .where((notification) => notification.forRole == 'user')
          .toList();
    }
  }

  List<NotificationModel> get notifications {
    if (AuthController().isVerifiedPhotographer) {
      if (tabNumber.value == 0) {
        return notificationsList
            .where((notification) => notification.forRole == 'photographer')
            .toList();
      } else {
        return notificationsList
            .where((notification) => notification.forRole == 'user')
            .toList();
      }
    } else {
      if (tabNumber.value == 0) {
        return notificationsList
            .where((notification) => notification.forRole == 'user')
            .toList();
      } else {
        return notificationsList
            .where((notification) => notification.forRole == 'photographer')
            .toList();
      }
    }
  }

  int get getPhotographerUnreadCount => chatControllerGetx
      .unreadNotifications.value.photographerUnreadNotifications!;

  get getUserUnreadCount =>
      chatControllerGetx.unreadNotifications.value.userUnreadNotifications;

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
    chatControllerGetx.getUnreadMessagesCount();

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

    String url = notification.url!.replaceFirst('https://nyoko.com', "");
    url = url.replaceFirst('https://api.nyoko.com', "");

    if (url.isNotEmpty) {
      final currentPath =
          GoRouter.of(context).routerDelegate.currentConfiguration.fullPath;
      GoRouter.of(context).go(currentPath + url, extra: {"app": true});
    }
  }

  Future<void> fetchAnnouncements(
      {required int offset, required int limit}) async {
    isLoading.value = true;
    announcements.value =
        await AnnouncementsData.getAnnouncements(offset: offset, limit: limit);
    isLoading.value = false;
  }

  notificationRecieved(NotificationModel notification) {
    PhotoshootController photoshootController;
    try {
      photoshootController = Get.find();
    } catch (E) {
      photoshootController = Get.put(PhotoshootController());
    }
    addNotification(notification);
    print(notification.type);

    if (notification.type == 'new_chat') {
      chatControllerGetx.getUnreadMessagesCount();
    } else if (notification.type == 'booking_request_sent' ||
        notification.type == 'photoshoot_completed_user' ||
        notification.type == 'new_booking_request' ||
        notification.type == 'booking_accepted_by_photographer' ||
        notification.type == 'booking_cancelled_by_photographer' ||
        notification.type == 'booking_completed' ||
        notification.type == "photoshoot_completed_user" ||
        notification.type == 'booking_accepted_by_photographer' ||
        notification.type == 'booking_expired') {
      try {
        photoshootController.getBookingsBe();
      } catch (e) {}
    } else if (notification.type == 'approval_request_approved') {
      //refresh users
      LocalStorage storage = LocalStorage('nyoko');
      storage.deleteItem('data_verified');
      storage.setItem('data_verified', true);
    } else if (notification.type == 'approval_request_rejected') {
      getNotifications();
    } else {
      photoshootController.getBookingsBe();
    }
  }
}
