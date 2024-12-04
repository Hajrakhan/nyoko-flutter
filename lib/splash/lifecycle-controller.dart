import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/packages/notifications/controller/chat_controller.dart';
import 'package:nyoko/packages/notifications/controller/notification_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';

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
    // Reinitialize or refresh your controllers here
    final notificationController = Get.find<NotificationController>();
    final photoshootController = Get.find<PhotoshootController>();
    final chatControllerGetx = Get.find<ChatControllerGetx>();
    final dashboardController = Get.find<DashboardController>();
    final homeController = Get.find<HomeController>();

    photoshootController.getBookingsBe();
    notificationController.getNotifications();
    chatControllerGetx.pagingController.value.refresh();
    homeController.pagingController1.value.refresh();
    dashboardController.getDashboardData();

    // Add other refresh logic as needed
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
