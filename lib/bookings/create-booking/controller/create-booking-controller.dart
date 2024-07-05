import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/reused-widgets/bottombarnew.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/search/photogrpaher_profile.dart/photographer_controller.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class CreateBookingController extends GetxController {
  //create booking
  RxBool isError = false.obs;
  RxString error = "".obs;
  Rx<DateTime> startDateTime = DateTime.now().add(const Duration(hours: 1)).obs;
  Rx<DateTime> endDateTime = DateTime.now().add(const Duration(hours: 2)).obs;
  RxBool isToday = true.obs;
  RxString location = "".obs;
  Rx<LatLng> myLocation = const LatLng(25.270192, 51.528550).obs;
  Rx<BookingItem>? selectedPkg = BookingItem().obs;
  RxDouble price = 0.0.obs;
  RxString currency = "".obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  PhotographerController profileController = Get.put(PhotographerController());
  onRefresh() async {}
  @override
  void onInit() {
    location.value = "";
    super.onInit();
  }

  initialize(BookingModel bookingModel) async {
    isError.value = false;
    error.value = "";
    await profileController
        .getPhotographerProfileById(bookingModel.photographer!.id);
    startDateTime.value = bookingModel.startDate;
    endDateTime.value = bookingModel.endDate;
    if (profileController.loading.value == false) {
      selectedPkg!.value = profileController
          .photographerProfile.value.bookingItems!
          .where((element) => element.id == bookingModel.bookingItemId!.id)
          .first;
    }
    location.value = bookingModel.bookingLocation!;
    descriptionController.value.text = bookingModel.about!;
  }

  onDateChanged(DateTime value) {
    DateTime today = DateTime.now();

    isToday.value = value.year == today.year &&
        value.month == today.month &&
        value.day == today.day;
    if (isToday.value) {
      startDateTime.value = DateTime.now().add(const Duration(hours: 1));
      endDateTime.value = DateTime.now().add(const Duration(hours: 2));
    } else {
      startDateTime.value = value;
      endDateTime.value = value.add(const Duration(hours: 1));
    }
  }

  onDateRangeSelected(start, end) {
    startDateTime.value = DateTime(startDateTime.value.year,
        startDateTime.value.month, startDateTime.value.day, start.hour, 00);
    endDateTime.value = DateTime(startDateTime.value.year,
        startDateTime.value.month, startDateTime.value.day, end.hour, 00);
  }

  //get currency from local storage
  getCurrency() async {
    LocalStorage storage = LocalStorage('nyoko');
    await storage.ready;
    currency.value = storage.getItem('currency') ?? 'USD';
  }

  createPhotoshoot(context) async {
    //check if the package is selected
    if (selectedPkg == null) {
      isError.value = true;
      error.value = 'Please select a package';
      return;
    } else if (location.value == "") {
      isError.value = true;
      error.value = 'Please select a location';
      return;
      // ignore: unnecessary_null_comparison
    } else if (descriptionController.value.text == "") {
      isError.value = true;
      error.value = "Please add a description";
    } else {
      isError.value = false;
      error.value = "";
      //   //make the booking request
      EasyLoading.show(status: 'Please wait...');
      int status = await Bookings().bookPackage(BookingModel(
        startDate: DateTime(startDateTime.value.year, startDateTime.value.month,
            startDateTime.value.day, startDateTime.value.hour),
        endDate: DateTime(endDateTime.value.year, endDateTime.value.month,
            endDateTime.value.day, endDateTime.value.hour),
        bookingLocation: location.value,
        bookingItemId: BookingItemBookingModel(
          id: selectedPkg!.value.id,
        ),
        about: descriptionController.value.text,
        lat: myLocation.value.latitude.toString(),
        lng: myLocation.value.longitude.toString(),
      ));
      EasyLoading.dismiss();

      if (status == 201) {
        FirebaseAnalytics.instance
            .logEvent(name: 'booking_request_sent', parameters: {
          'package_id': selectedPkg!.value.id,
          'location': location.value,
        });
        PersistentNavBarNavigator.pushNewScreen(context,
            screen: SuccessMessageScreen(
                args: ScreenArguments(
                    title: 'Booking Request Sent',
                    message:
                        'Your booking request has been sent successfully. We will notify you once the photgrapher responds to your request.',
                    message2:
                        'Your Request will be automatically rejected if no response from the photographer within 24 hours.',
                    button: 'Go To Photoshoots',
                    onPressed: () {
                      PhotoshootController photoshootController = Get.find();
                      photoshootController.getBookingsBe();
                      BottombarController bottombarController = Get.find();
                      bottombarController.onUpdated(1);
                      PersistentNavBarNavigator.pushNewScreen(context,
                          withNavBar: false, screen: BottomBarNew());
                    })));

        // ignore: use_build_context_synchronously
      } else {
        isError.value = true;
        error.value = "This Slot is not available";
        // EasyLoading.showError('Booking request failed');
      }
    }
  }

  revisePhotoshoot(context, bookingid) async {
    //check if the package is selected
    if (selectedPkg == null) {
      isError.value = true;
      error.value = 'Please select a package';
      return;
    } else if (location.value == "") {
      isError.value = true;
      error.value = 'Please select a location';
      return;
      // ignore: unnecessary_null_comparison
    } else if (descriptionController.value.text == "") {
      isError.value = true;
      error.value = "Please add a description";
    } else {
      isError.value = false;
      error.value = "";
      //   //make the booking request
      EasyLoading.show(status: 'Please wait...');
      int status = await Bookings().revisePackage(
        BookingModel(
            startDate: DateTime(
                startDateTime.value.year,
                startDateTime.value.month,
                startDateTime.value.day,
                startDateTime.value.hour),
            endDate: DateTime(endDateTime.value.year, endDateTime.value.month,
                endDateTime.value.day, endDateTime.value.hour),
            bookingLocation: location.value,
            bookingItemId: BookingItemBookingModel(
              id: selectedPkg!.value.id,
            ),
            about: descriptionController.value.text,
            lat: myLocation.value.latitude.toString(),
            lng: myLocation.value.longitude.toString(),
            booking_id: bookingid),
      );
      EasyLoading.dismiss();

      if (status == 200) {
        FirebaseAnalytics.instance
            .logEvent(name: 'booking_request_sent', parameters: {
          'package_id': selectedPkg!.value.id,
          'location': location.value,
        });
        PersistentNavBarNavigator.pushNewScreen(context,
            screen: SuccessMessageScreen(
                args: ScreenArguments(
                    title: 'Booking Request Revised',
                    message:
                        'Your booking request has been revised successfully. We will notify you once the photgrapher responds to your request.',
                    message2:
                        'Your Request will be automatically rejected if no response from the photographer within 24 hours.',
                    button: 'Go To Photoshoots',
                    onPressed: () {
                      PhotoshootController photoshootController = Get.find();
                      photoshootController.getBookingsBe();
                      BottombarController bottombarController = Get.find();
                      bottombarController.onUpdated(1);
                      PersistentNavBarNavigator.pushNewScreen(context,
                          withNavBar: false, screen: BottomBarNew());
                    })));

        // ignore: use_build_context_synchronously
      } else {
        isError.value = true;
        error.value = "This Slot is not available";
        // EasyLoading.showError('Booking request failed');
      }
    }
  }
}
