import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/api.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

class Notifications {
  //get all notifications
  Future<List<NotificationModel>> getNotifications() async {
    final response =
        await ApiWrapper.get('/notification/', isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<NotificationModel> notifications = [];
      for (var i = 0; i < data.length; i++) {
        notifications.add(NotificationModel.fromMap(data[i]));
      }

      return notifications;
    } else {
      return [];
    }
  }

  //mark all notifications as read
  Future<bool> markAllAsRead() async {
    final response = await ApiWrapper.post('/notification/mark_all_as_read/',
        isauthenticated: true);
    if (response.statusCode == 204) {
      return true;
    } else {
      return false;
    }
  }

  //delete notifications
  Future<bool> deleteNotifications() async {
    final response = await ApiWrapper.post(
        '/notification/clear_notification_history/',
        isauthenticated: true);
    debugPrint(response.statusCode.toString());
    if (response.statusCode == 204) {
      return true;
    } else {
      return false;
    }
  }

  //get new notifications websocket
  Future<IOWebSocketChannel> getNewNotifications() async {
    Future<IOWebSocketChannel> channel =
        WebSocketWrapper.connect('/ws/notifications/');
    return channel;
  }
}
