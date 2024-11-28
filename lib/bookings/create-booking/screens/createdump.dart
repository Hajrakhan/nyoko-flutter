import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class CreateBookingScreenDump extends StatelessWidget {
  CreateBookingScreenDump({
    super.key,
    required this.profile,
  });
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();

  @override
  Widget build(BuildContext context) {
    createBookingController.getCurrency();

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(),
        body: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: ListView(
            children: [
              CreateReusedWidget.ratingAndPrice(
                  isWeb: false,
                  price: profile.bookingItems!.last.price!,
                  totalRating: profile.totalRating!,
                  totalReview: profile.totalReviews!),
              CreateReusedWidget.errorSuccess(),
              CreateReusedWidget.dateTimePackageForm(context, profile, false),
              CreateReusedWidget.bookingDescriptionWidget(context),
              CreateReusedWidget.bookingDescriptionWidget(context),
              CreateReusedWidget.bookingDescriptionWidget(context),
              CreateReusedWidget.bookingDescriptionWidget(context),
            ],
          ),
        ),
      ),
    );
  }
}

class CreateBookingScreenDump1 extends StatelessWidget {
  CreateBookingScreenDump1({
    super.key,
    required this.profile,
  });
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();

  @override
  Widget build(BuildContext context) {
    createBookingController.getCurrency();

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(),
        body: GestureDetector(
          onTap: (() => FocusScope.of(context).unfocus()),
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: ListView(
              children: [
                CreateReusedWidget.ratingAndPrice(
                    isWeb: false,
                    price: profile.bookingItems!.last.price!,
                    totalRating: profile.totalRating!,
                    totalReview: profile.totalReviews!),
                CreateReusedWidget.errorSuccess(),
                CreateReusedWidget.dateTimePackageForm(context, profile, false),
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.bookingDescriptionWidget(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
