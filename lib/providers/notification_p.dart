import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool? isLoading;
  List<NotificationModel> get notifications {
    if (ProfileP().isPhotographer()) {
      return _notifications
          .where((notification) => notification.forRole == 'photographer')
          .toList();
    } else {
      return _notifications
          .where((notification) => notification.forRole == 'user')
          .toList();
    }
  }

  int get newNotificationCount {
    int notificationcount =
        notifications.where((element) => element.read == false).toList().length;
    return notificationcount;
  }

  emptyNotifications() {
    _notifications = [];
    notifyListeners();
  }

  //add notification
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  //set notification
  void setNotification(List<NotificationModel> notifications) {
    _notifications = notifications;
    notifyListeners();
  }

  Future<void> getNotifications() async {
    final notifications = await Notifications().getNotifications();
    setNotification(notifications);
    notifyListeners();
  }

  //mark all notifications as read
  Future<void> markAllAsRead() async {
    //if there are no notifications or no unread notifications pass it
    if (_notifications.isEmpty) return;
    if (_notifications.every((element) => element.read == true)) return;
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i].read = true;

      notifyListeners();
    }

    await Notifications().markAllAsRead();
  }

  Future<void> markNotificationAsRead(int? id) async {
    //if there are no notifications or no unread notifications pass it
    if (_notifications.isEmpty) return;
    notifications.where((element) => element.id == id).first.read = true;
    notifyListeners();
    await Notifications().markNotificationAsRead(id);
  }

  //delete notifications
  Future<void> deleteNotifications() async {
    if (_notifications.isEmpty) return;
    _notifications = [];
    await Notifications().deleteNotifications();

    notifyListeners();
  }

  NotificationProvider() {
    getNewNotifications();

    getNotifications();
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
        ChatProvider().getChats();
      } else if (notification.type == 'booking_request_sent') {
        //refresh bookings
        BookingP().getBookingsBe();
      } else if (notification.type == 'new_booking_request') {
        //refresh bookings
        BookingP().getBookingsBe();
      } else if (notification.type == 'booking_accepted_by_photographer') {
        //refresh bookings
        BookingP().getBookingsBe();
      } else if (notification.type == 'booking_cancelled_by_photographer') {
        //refresh offers
        BookingP().getBookingsBe();
      } else if (notification.type == 'booking_completed') {
        //refresh products
        BookingP().getBookingsBe();
      } else if (notification.type == 'booking_expired') {
        //refresh services
        BookingP().getBookingsBe();
      } else if (notification.type == 'approval_request_approved') {
        //refresh users
        LocalStorage storage = LocalStorage('nyoko');
        storage.deleteItem('data_verified');
        storage.setItem('data_verified', true);
      } else if (notification.type == 'approval_request_rejected') {
        //refresh notifications
        getNotifications();
      }
      notifyListeners();
      //show notification
    });
  }

  //function to check if other side of account have new notifications
  // if i am user check if photographer have new notifications
  // if i am photographer check if user have new notifications
  bool haveNewNotifications() {
    if (ProfileP().isPhotographer()) {
      return _notifications
          .any((element) => element.forRole == 'user' && element.read == false);
    } else {
      print(_notifications.any((element) =>
          element.forRole == 'photographer' && element.read == false));
      return _notifications.any((element) =>
          element.forRole == 'photographer' && element.read == false);
    }
  }
}
