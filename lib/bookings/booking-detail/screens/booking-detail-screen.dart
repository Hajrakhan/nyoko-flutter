// ignore: must_be_immutable
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-app.dart';
import 'package:nyoko/bookings/booking-detail/screens/booking-detail-web.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';

class ViewBookingDetailScreen extends StatefulWidget {
  final int bookingId;

  ViewBookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  State<ViewBookingDetailScreen> createState() =>
      _ViewBookingDetailScreenState();
}

class _ViewBookingDetailScreenState extends State<ViewBookingDetailScreen> {
  BookingDetailController bookingDetailController =
      Get.put(BookingDetailController());
  PhotovaultController photovaultController = Get.put(PhotovaultController());
  @override
  void initState() {
    // TODO: implement initState

    Get.lazyPut(() => PhotoshootController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        bookingDetailController.getBookingByIdBe(widget.bookingId);
      }
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    BookingDetailController bookingDetailController =
        Get.put(BookingDetailController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        bookingDetailController.getBookingByIdBe(widget.bookingId);
      }
    });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return BookingDetailWeb(
          bookingId: widget.bookingId,
        );
      } else {
        return BookingDetailApp(
          bookingId: widget.bookingId,
        );
      }
    });
  }
}
