import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/backend/chat.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

class Notifications {
  static late WebSocketChannel channel;

  static Timer? _timer;
  static bool pongReceived = true;

  static Future<WebSocketChannel> getNewNotifications() async {
    try {
      final response = await WebSocketWrapper.connect('/ws/notifications/');
      channel = response;
      print('connected');

      return channel;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String?> checkSockets() async {
    pongReceived = false;

    // await channel.sink.add("ping").then((v) {
    //   return v;
    // });
    return null;
  }

  static Future<void> initiateSocket() async {
    NotificationController notficationController = Get.find();
    channel = await getNewNotifications();

    channel.stream.listen((event) async {
      final data = json.decode(event);
      print("notification recienved");

      if (data["message"] == "pong") {
        pongReceived = true;
      } else if (data['event'] != null) {
        if (data['event']['action'] == "new_message") {
          Get.find<ChatControllerGetx>().getUnreadMessagesCount();
        }
      } else {
        final notification =
            NotificationModel.fromMap(data['new_notifications']);
        notficationController.notificationRecieved(notification);
        Get.find<ChatControllerGetx>().getUnreadMessagesCount();
      }
    });

    // Start the timer to check sockets every 30 seconds
    _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
      await checkSockets();
    });
  }

  static Future<void> disconnect() async {
    try {
      final response = await WebSocketWrapper.close(channel);
      return response;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<void> reconnect() async {
    await disconnect();
    await initiateSocket();
  }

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
    } catch (e) {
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
    } catch (e) {
      throw Exception(e);
    }
  }

  //mark all notifications as read
  Future<bool> markNotificationAsRead(int? id) async {
    try {
      final response = await ApiWrapper.post('/notification/read/$id/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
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
    } catch (e) {
      throw Exception(e);
    }
  }

  //get new notifications websocket
}
