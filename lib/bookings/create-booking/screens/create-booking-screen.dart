import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/bookings/create-booking/widgets/CreateReusedWidget.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/create-booking/widgets/select-location-screen.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class CreateBookingScreen extends StatelessWidget {
  CreateBookingScreen({
    super.key,
    required this.profile,
  });
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();
  final FocusNode screenFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    createBookingController.getCurrency();
    return KeyboardVisibilityBuilder(builder: (context, isKeyboardVisible) {
      if (!isKeyboardVisible) {
        // When the keyboard closes, request focus back on the screen
        FocusScope.of(context).requestFocus(screenFocusNode);
      }

      return Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: GestureDetector(
            onTap: (() => FocusScope.of(context).unfocus()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CreateReusedWidget.header(
                    isWeb: false,
                    profilePhoto: profile.profilePhoto,
                    name:
                        '${profile.firstName ?? ''} ${profile.lastName ?? ''}'),
                CreateReusedWidget.divider(),
                CreateReusedWidget.ratingAndPrice(
                    isWeb: false,
                    price: profile.bookingItems!.first.price!,
                    totalRating: profile.totalRating!,
                    totalReview: profile.totalReviews!),
                CreateReusedWidget.errorSuccess(),
                CreateReusedWidget.dateTimePackageForm(context, profile, false),
                CreateReusedWidget.locationWidget(
                  context,
                  () => onLocationTap(
                    context,
                  ),
                ),
                CreateReusedWidget.bookingDescriptionWidget(context),
                CreateReusedWidget.paymentMethod(),
                CreateReusedWidget.requestABookingButton(context, false),
                CreateReusedWidget.divider(),
                CreateReusedWidget.PriceWidget(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      );
    });
  }

  onLocationTap(context) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => MapScreen(
                myLocation: createBookingController.myLocation.value,
                isMapDragged:
                    createBookingController.location.value == "" ? true : false,
                location: createBookingController.location.value,
                onLocationSelected: (value, _myLocation) {
                  String lat = _myLocation.latitude.toString();
                  String lng = _myLocation.longitude.toString();
                  createBookingController.location.value = value;
                  createBookingController.myLocation.value = LatLng(
                      double.parse(lat.length > 9 ? lat.substring(0, 9) : lat),
                      double.parse(lng.length > 9 ? lng.substring(0, 9) : lng));
                },
              )));
}
