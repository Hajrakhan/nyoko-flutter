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
  final BookingModel? bookingModel;

  ViewBookingDetailScreen(
      {super.key, required this.bookingId, this.bookingModel});

  @override
  Widget build(BuildContext context) {
    BookingDetailController bookingDetailController =
        Get.put(BookingDetailController());
    Get.lazyPut(() => PhotoshootController());
    if (bookingModel != null) {
      bookingDetailController.setSelectedBooking(bookingModel!);
    } else {
      bookingDetailController.getBookingByIdBe(bookingId);
    }
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return BookingDetailWeb(
          bookingId: bookingId,
          bookingModel: bookingModel,
        );
      } else {
        return BookingDetailApp(
          bookingId: bookingId,
          bookingModel: bookingModel,
        );
      }
    });
  }
}
