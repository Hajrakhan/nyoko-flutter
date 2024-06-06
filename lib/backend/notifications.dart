import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/notification.dart';
import 'package:web_socket_channel/io.dart';

class Notifications {
  Future<IOWebSocketChannel> _channel =
      WebSocketWrapper.connect('/ws/notifications/');
  //get all notifications
  Future<List<NotificationModel>> getNotifications() async {
    try {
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
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final response = await ApiWrapper.post('/notification/mark_all_as_read/',
          isauthenticated: true);
      if (response.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //mark all notifications as read
  Future<bool> markNotificationAsRead(int? id) async {
    try {
      final response = await ApiWrapper.post('/notification/read/${id}/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //delete notifications
  Future<bool> deleteNotifications() async {
    try {
      final response = await ApiWrapper.post(
          '/notification/clear_notification_history/',
          isauthenticated: true);
      debugPrint(response.statusCode.toString());
      if (response.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //get new notifications websocket
  Future<IOWebSocketChannel> getNewNotifications() async {
    try {
      return _channel;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  //disconnect websocket
  Future<void> disconnect() async {
    try {
      await _channel.then((value) => value.sink.close());
    } catch (e, s) {
      throw Exception(e);
    }
  }
}
