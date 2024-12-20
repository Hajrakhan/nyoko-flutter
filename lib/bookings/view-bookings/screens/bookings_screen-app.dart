import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen.dart';

class PhotoshootScreen extends StatefulWidget {
  const PhotoshootScreen({super.key});

  @override
  State<PhotoshootScreen> createState() => _PhotoshootScreenState();
}

class _PhotoshootScreenState extends State<PhotoshootScreen> {
  PhotoshootController photoshootController = Get.put(PhotoshootController());

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        photoshootController.getBookingsBe();
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotoshootScreenWeb();
      } else {
        return PhotoshootScreenApp();
      }
    });
  }
}
