import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/models/notification.dart';
import 'package:nyoko/notifications/notification_controller.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'dart:async';
import 'dart:convert';

class Notifications {
  static var channel;
  static var sub;
  static Timer? _timer;
  static bool pongReceived = true;

  static Future<IOWebSocketChannel> getNewNotifications() async {
    try {
      channel = WebSocketWrapper.connect('/ws/notifications/');
      return channel;
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<String?>? checkSockets() async {
    pongReceived = false;
    channel.sink.add("ping");
    // Wait for pong
    // await Future.delayed(Duration(seconds: 30));
    // if (!pongReceived) {
    //   print("Pong not received, reconnecting...");
    //   await reconnect();
    // }
  }

  static Future<void> initiateSocket() async {
    if (channel != null && sub != null) {
      print("Socket is already connected");
      return;
    }
    NotificationController notficationController = Get.find();
    channel = await getNewNotifications();

    sub = channel.stream.listen((event) {
      print("event is : : $event");
      final data = json.decode(event);
      print(data);
      if (data["message"] == "pong") {
        pongReceived = true;
      } else {
        final notification =
            NotificationModel.fromMap(data['new_notifications']);
        notficationController.notificationRecieved(notification);
      }
    });

    // Start the timer to check sockets every 30 seconds
    _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
      await checkSockets();
    });
  }

  static Future<void> disconnect() async {
    try {
      if (_timer != null) {
        _timer!.cancel();
        _timer = null;
      }
      if (sub != null) {
        await sub!.cancel();
        sub = null;
      }
      if (channel != null) {
        await channel!.sink.close(status.goingAway);
        channel = null;
      }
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
    } catch (e) {
      throw Exception(e);
    }
  }

  //get new notifications websocket
}
