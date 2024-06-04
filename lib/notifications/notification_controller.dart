import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/text_consts/notification_types.dart';
import 'package:nyoko/backend/announcements.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/models/announcement.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/models/chat_model.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class NotificationController extends GetxController {
  PhotoshootController photoshootController = Get.put(PhotoshootController());
  //Chat variables
  ChatController chatController = ChatController();
  List<ChatModel> chats = [];
  Rx<PagingController<int, ChatModel>> pagingController =
      Rx(PagingController(firstPageKey: 0));
  static const _pageSize = 5;

  //Notification variables
  RxList<NotificationModel> notificationsList = <NotificationModel>[].obs;

  //Announcements controller
  RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  RxBool announcementsLoading = false.obs;

  @override
  void onInit() {
    pagingController.value.itemList = [];

    pagingController.value.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
    super.onInit();
  }

  fetchAllNotifications() async {
    getChats();
    getNotifications();
    getNewNotifications();
    fetchAnnouncements(offset: 0, limit: 10);
  }

  Future<void> _fetchPage(int pageKey) async {
    try {
      List<ChatModel> newItems =
          await ChatController.getChats(pageKey, _pageSize);

      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        pagingController.value.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        pagingController.value.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      pagingController.value.error = error;
    }
  }

  bool isPhotographer(context) => ProfileController().isVerifiedPhotographer;

  Future<void> getChats() async {
    try {
      await ChatController.getChats(null, null).then((value) => {
            if (chats != value) chats = value,
          });
    } catch (e) {
      rethrow;
    }
  }

  int getUnreadMessages(context) {
    int unreadMessages = 0;
    if (chats.isNotEmpty) {
      if (isPhotographer(context)) {
        unreadMessages = chats
            .map((e) => e.message?.seen == false &&
                    e.message?.userId!.id != e.chat?.photographerId!.id
                ? 1
                : 0)
            .reduce((value, element) => value + element);
      } else {
        unreadMessages = chats
            .map((e) => e.message?.seen == false &&
                    e.message?.userId!.id != e.chat?.userId!.id
                ? 1
                : 0)
            .reduce((value, element) => value + element);
      }
    }
    return unreadMessages;
  }

  //NOTIFICATIONS
  Future<void> getNotifications() async {
    notificationsList.value = await Notifications().getNotifications();
  }

  List<NotificationModel> get notifications {
    if (ProfileController().isVerifiedPhotographer) {
      return notificationsList
          .where((notification) => notification.forRole == 'photographer')
          .toList();
    } else {
      return notificationsList
          .where((notification) => notification.forRole == 'user')
          .toList();
    }
  }

  Future<void> getNewNotifications() async {
    final channel = await Notifications().getNewNotifications();
    //listen to new notifications event

    channel.stream.listen((event) {
      final data = json.decode(event);
      final notification = NotificationModel.fromMap(data['new_notifications']);

      addNotification(notification);
      sendPushNotification(notification);
      //check for notification type and refresh data
      if (notification.type == 'new_chat') {
        //refresh chats

        getChats();
      } else if (notification.type == 'booking_request_sent') {
        //refresh bookings
        photoshootController.getBookingsBe();
      } else if (notification.type == 'new_booking_request') {
        //refresh bookings
        photoshootController.getBookingsBe();
      } else if (notification.type == 'booking_accepted_by_photographer') {
        //refresh bookings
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
      //show notification
    });
  }

  void addNotification(NotificationModel notification) {
    print(
        notificationsList.contains((element) => element.id != notification.id));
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
      await Notifications().markNotificationAsRead(notification.id);
    }

    if (notification.type == NotificationTypes.approvalRequestApproved ||
        notification.type == NotificationTypes.completeYourProfile) {
      //refresh users
      LocalStorage storage = LocalStorage('nyoko');
      storage.deleteItem('data_verified');
      storage.setItem('data_verified', true);
    }
    String url = notification.url!.replaceFirst('https://api.nyoko.com', "");
    if (url.isNotEmpty) {
      RegExp regex = RegExp(r'^\/photoshoot-details\/\d+$');
      if (regex.hasMatch(url)) {
        PhotoshootController photoshootController = Get.find();
        photoshootController.selectedBooking = null;
      }
      GoRouter.of(context).push(url, extra: {"app": true});
      // await Navigator.pushNamed(context, url);
      await getNotifications();
    }
  }

  Future<void> fetchAnnouncements(
      {required int offset, required int limit}) async {
    announcementsLoading.value = true;
    announcements.value =
        await AnnouncementsData.getAnnouncements(offset: offset, limit: limit);
    announcementsLoading.value = false;
  }

  bool haveNewNotifications() {
    if (ProfileController().isVerifiedPhotographer) {
      return notifications
          .any((element) => element.forRole == 'user' && element.read == false);
    } else {
      return notifications.any((element) =>
          element.forRole == 'photographer' && element.read == false);
    }
  }

  int get newNotificationCount {
    int notificationcount =
        notifications.where((element) => element.read == false).toList().length;
    return notificationcount;
  }

  bool unseenMessage() {
    bool hasUnseenMessage;
    if (ProfileController().isVerifiedPhotographer) {
      hasUnseenMessage = chats.any((e) => e.message != null
          ? e.message!.seen == false &&
              e.message?.userId!.id != e.chat?.photographerId!.id
          : false);
    } else {
      hasUnseenMessage = chats.any((e) => e.message != null
          ? e.message!.seen == false &&
              e.message?.userId!.id != e.chat?.userId!.id
          : false);
    }
    return hasUnseenMessage;
  }
}
