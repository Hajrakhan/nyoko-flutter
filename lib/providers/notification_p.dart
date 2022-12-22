import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/backend/notifications.dart';
import 'package:web_socket_channel/io.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;
  //add notification
  void addNotification(NotificationModel notification) {
    _notifications.add(notification);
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
  }

  Future<void> getNewNotifications() async {
    final channel = await Notifications().getNewNotifications();
    //listen to new notifications event

    channel.stream.listen((event) {
      final data = json.decode(event);
      final notification = NotificationModel.fromMap(data['new_notifications']);
      addNotification(notification);
      sendPushNotification(notification);
      //show notification
    });
  }
}
