import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/notifications/controller/chat_controller.dart';
import 'package:nyoko/notifications/controller/notification_controller.dart';

class LifecycleController extends GetxController with WidgetsBindingObserver {
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Add logic to refresh the screen or data when the app resumes
      if (!kIsWeb) refreshControllers();
    }
  }

  void refreshControllers() {
    final notificationController = Get.find<NotificationController>();
    final chatControllerGetx = Get.find<ChatControllerGetx>();

    notificationController.getNotifications();
    chatControllerGetx.getUnreadMessagesCount();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
