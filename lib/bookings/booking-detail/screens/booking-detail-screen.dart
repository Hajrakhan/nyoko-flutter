// ignore: must_be_immutable
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-app.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-web.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class ViewBookingDetailScreen extends StatelessWidget {
  final int bookingId;

  ViewBookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context) {
    BookingDetailController bookingDetailController =
        Get.put(BookingDetailController());
    Get.lazyPut(() => PhotoshootController());
    bookingDetailController.getBookingByIdBe(bookingId);
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return BookingDetailWeb(
          bookingId: bookingId,
        );
      } else {
        return BookingDetailApp(
          bookingId: bookingId,
        );
      }
    });
  }
}
