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

class CreateBookingScreen extends StatelessWidget {
  CreateBookingScreen({
    super.key,
    required this.profile,
  });
  final PhotographerFullProfile profile;
  PhotoshootController photoshootController = Get.find();
  CreateBookingController createBookingController = Get.find();

  @override
  Widget build(BuildContext context) {
    bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    createBookingController.getCurrency();
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: GestureDetector(
            onTap: (() => FocusScope.of(context).unfocus()),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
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
                          price: profile.bookingItems!.last.price!,
                          totalRating: profile.totalRating!,
                          totalReview: profile.totalReviews!),
                      CreateReusedWidget.errorSuccess(),
                      CreateReusedWidget.dateTimePackageForm(
                          context, profile, false),
                      CreateReusedWidget.locationWidget(
                        context,
                        () => onLocationTapApp(
                          context,
                        ),
                      ),
                      CreateReusedWidget.bookingDescriptionWidget(context),
                      CreateReusedWidget.paymentMethod(),
                      Container(
                          width: MediaQuery.of(context).size.width,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          child: buttonCustom(
                              color: ColorConsts.kHeadingsAndLogosColor,
                              title: 'Request a Booking',
                              onPressed: () {
                                createBookingController.createPhotoshoot(
                                    context, false);
                              },
                              context: context)),
                      CreateReusedWidget.divider(),
                      CreateReusedWidget.PriceWidget(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  onLocationTapApp(context) => Navigator.push(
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
              })));
}
