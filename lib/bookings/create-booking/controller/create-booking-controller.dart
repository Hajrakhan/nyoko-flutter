import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/navigation/bottombarnew.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/notifications/screens/messages/messaging-controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/controller/photographer_controller.dart';
import 'package:nyoko/settings/setting-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class CreateBookingController extends GetxController {
  //create booking
  RxBool isError = false.obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;

  RxString error = "".obs;

  Rx<DateTime> startDateTime = DateTime.now().add(const Duration(hours: 1)).obs;
  Rx<DateTime> endDateTime = DateTime.now().add(const Duration(hours: 2)).obs;
  RxBool isToday = true.obs;
  RxString location = "".obs;
  Rx<LatLng> myLocation = const LatLng(25.271252, 51.527233).obs;
  Rx<BookingItem>? selectedPkg = BookingItem().obs;
  RxDouble price = 0.0.obs;
  RxString currency = "".obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  PhotographerController profileController = Get.put(PhotographerController());
  TextEditingController searchController = TextEditingController();
  GoogleMapController? mapController;

  onRefresh() async {}
  @override
  void onInit() {
    location.value = "";
    super.onInit();
  }

  initialize(BookingModel bookingModel) async {
    isError.value = false;
    error.value = "";
    startDateTime.value = bookingModel.startDate!;
    endDateTime.value = bookingModel.endDate!;

    location.value = bookingModel.bookingLocation!;
    descriptionController.value.text = bookingModel.about!;
    await profileController.getPhotographerProfileById(
        bookingModel.photographer!.id,
        packageDetailId: bookingModel.bookingItemId!.id);

    if (profileController.loading.value == false) {
      selectedPkg!.value = profileController
          .photographerProfile.value.bookingItems!
          .where((element) => element.id == bookingModel.bookingItemId!.id)
          .first;
    }
    DateTime today = DateTime.now();

    startDateTime.value = bookingModel.startDate!;
    isToday.value = startDateTime.value.year == today.year &&
        startDateTime.value.month == today.month &&
        startDateTime.value.day == today.day;
    endDateTime.value = bookingModel.endDate!;
    myLocation.value = LatLng(
        double.parse(bookingModel.lat!), double.parse(bookingModel.lng!));

    location.value = bookingModel.bookingLocation!;
    descriptionController.value.text = bookingModel.about!;
  }

  reset() {
    isError.value = false;
    error.value = "";
    selectedPkg!.value = BookingItem();
    startDateTime = DateTime.now().add(const Duration(hours: 1)).obs;
    endDateTime = DateTime.now().add(const Duration(hours: 2)).obs;
    location.value = "";
    descriptionController.value.text = "";
    searchController.text = "";
    emailController.value.text = "";
    myLocation.value = const LatLng(25.271252, 51.527233);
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

  createPhotoshoot(context, isWeb) async {
    //check if the package is selected

    try {
      if (selectedPkg!.value.id == null) {
        throw Exception(ValidationErrors.emptyPackage);
      } else if (location.value.trim().isEmpty) {
        throw Exception(ValidationErrors.emptyLocation);
      } else if (descriptionController.value.text.trim().isEmpty) {
        throw Exception(ValidationErrors.emptyDescription);
      } else {
        isError.value = false;
        error.value = "";
        EasyLoading.show(status: 'Please wait...');
        String status = await Bookings().bookPackage(BookingModel(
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
          lat: myLocation.value.latitude.toStringAsFixed(6),
          lng: myLocation.value.longitude.toStringAsFixed(6),
        ));

        if (status == "success") {
          ScreenArguments args = ScreenArguments(
              onBack: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              title: MessageText.requestSent,
              message: MessageText.requestSentMessage1,
              message2: MessageText.requestSentMessage2,
              button: 'Go to Photoshoots');
          if (isWeb) {
            args.onPressed = () {
              Get.find<SettingController>().isSelected.value = 1;
              GoRouter.of(context).go('/${AppRoutes.photoshootsScreen}');
            };
            WebReusedWidgets().successMessageBox(context, args);
          } else {
            args.onPressed = () {
              Get.find<BottombarController>().selectedIndex.value = 1;
              GoRouter.of(context).go('/${AppRoutes.photoshootsScreen}');
            };

            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => SuccessMessageScreen(args: args)));
          }
          // ignore: use_build_context_synchronously
        } else {
          isError.value = true;
          error.value = status;
          // EasyLoading.showError('Booking request failed');
        }
      }
    } catch (e) {
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
      debugPrint("Error in createPackage: $errorMessage");
    } finally {
      EasyLoading.dismiss();
    }
  }

  createProposal(context) async {
    //check if the package is selected

    try {
      if (emailController.value.text.trim().isEmpty) {
        throw Exception(ValidationErrors.emptyEmailField);
      } else if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
          .hasMatch(emailController.value.text)) {
        throw Exception(ValidationErrors.invalidEmail);
      } else if (selectedPkg!.value.id == null) {
        throw Exception(ValidationErrors.emptyPackage);
      } else if (location.value.trim().isEmpty) {
        throw Exception(ValidationErrors.emptyLocation);
      } else if (descriptionController.value.text.trim().isEmpty) {
        throw Exception(ValidationErrors.emptyDescription);
      } else {
        isError.value = false;
        error.value = "";
        EasyLoading.show(status: 'Please wait...');
        String status = await Bookings().sendProposal({
          "booking_item_id": selectedPkg!.value.id,
          "start_date": startDateTime.value.toIso8601String(),
          "end_date": endDateTime.value.toIso8601String(),
          "location": location.value,
          "customer_email": emailController.value.text,
          "lat": myLocation.value.latitude.toStringAsFixed(6),
          "lng": myLocation.value.longitude.toStringAsFixed(6),
          "about": descriptionController.value.text,
        });

        if (status == "success") {
          ScreenArguments args = ScreenArguments(
              onBack: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              title: MessageText.proposalSent,
              message: MessageText.proposalSentMessage1,
              message2: MessageText.proposalSentMessage2,
              button: 'Go to Photoshoots');
          args.onPressed = () {
            Get.find<BottombarController>().selectedIndex.value = 1;
            GoRouter.of(context).go('/${AppRoutes.photoshootsScreen}');
          };

          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => SuccessMessageScreen(args: args)));
          // ignore: use_build_context_synchronously
        } else {
          isError.value = true;
          error.value = status;
          // EasyLoading.showError('Booking request failed');
        }
      }
    } catch (e) {
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
      debugPrint("Error in createPackage: $errorMessage");
    } finally {
      EasyLoading.dismiss();
    }
  }

  cancelARevision(messageId, context, index) async {
    MessagingController chatController = Get.find();
    try {
      int status = await Bookings().updateRevisionStatus(messageId, "rejected");
      if (status == 200) {
        chatController.messagesPagingController.value.itemList![index].type =
            "revision_rejected";
        chatController.messagesPagingController.refresh();

        showSnackBar(SuccessMessage.revisionReuqestCancelled, true, context);
      }
    } catch (e) {
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      showSnackBar(errorMessage, false, context);
    } finally {
      EasyLoading.dismiss();
    }
  }

  acceptARevison(messageId, model, context, index) async {
    try {
      MessagingController chatController = Get.find();
      chatController.messagesPagingController.value.itemList![index].type =
          "revision_accepted";
      chatController.messagesPagingController.refresh();

      int status = await Bookings().revisePackage(model.toMap());
      EasyLoading.dismiss();

      if (status == 200) {
        int status =
            await Bookings().updateRevisionStatus(messageId, "accepted");

        showSnackBar(SuccessMessage.revisionReuqestAccepted, true, context);
      }
    } catch (e) {
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      showSnackBar(errorMessage, false, context);
    } finally {
      EasyLoading.dismiss();
    }
  }

  requestARevision(context, BookingModel model, int chatId) async {
    Map map = {
      "chat_id": chatId,
      "type": "revision_request",
      "related_data": model.toMap(),
      "message": model.booking_id
    };
    int status = await Bookings().requestARevision(map);

    EasyLoading.dismiss();
    if (status == 201) {
      Navigator.of(context).pop();

      FirebaseAnalytics.instance
          .logEvent(name: 'booking_request_sent', parameters: {
        'package_id': selectedPkg!.value.id ?? 0,
        'location': location.value,
      });
      showSnackBar(SuccessMessage.revisionRequestSent, true, context);
    } else {
      isError.value = true;
      error.value = SystemErrorMessages.slotNotAvailable;
    }
  }

  revise(context, int? chatId, bool isWeb, BookingModel bookingModel) async {
    //check if the package is selected
    try {
      if (selectedPkg == null) {
        isError.value = true;
        error.value = ValidationErrors.emptyPackage;
        return;
      } else if (location.value.trim() == "") {
        isError.value = true;
        error.value = ValidationErrors.emptyLocation;
        return;
        // ignore: unnecessary_null_comparison
      } else if (descriptionController.value.text.trim() == "") {
        isError.value = true;
        error.value = ValidationErrors.emptyDescription;
      } else {
        isError.value = false;
        error.value = "";
        //   //make the booking request
        EasyLoading.show(status: 'Please wait...');
        BookingModel model = BookingModel(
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
            priceindigit:
                '${currency.value} ${(startDateTime.value.difference(endDateTime.value).inHours * double.parse(selectedPkg!.value.priceindigits ?? '0.0')).abs().round()}',
            price:
                '${(startDateTime.value.difference(endDateTime.value).inHours * double.parse(selectedPkg!.value.priceindigits ?? '0.0')).abs().round()}',
            lat: myLocation.value.latitude.toString(),
            lng: myLocation.value.longitude.toString(),
            booking_id: bookingModel.id);
        if (!(bookingModel.photographer!.id == AuthController().getMyId())) {
          int status = await Bookings().revisePackage(model.toMap());

          EasyLoading.dismiss();

          if (status == 200) {
            FirebaseAnalytics.instance
                .logEvent(name: 'booking_request_sent', parameters: {
              'package_id': selectedPkg!.value.id ?? 0,
              'location': location.value,
            });
            ScreenArguments args = ScreenArguments(
                title: MessageText.requestRevised,
                message: MessageText.requestRevisedMessage1,
                message2: MessageText.requestSentMessage2,
                button: 'Go to Photoshoots',
                onPressed: () {
                  BottombarController bottombarController = Get.find();
                  Navigator.pop(context);
                  Navigator.pop(context);

                  Navigator.pop(context);

                  bottombarController.onUpdated(1);
                });
            PhotoshootController photoshootController = Get.find();

            if (isWeb) {
              photoshootController.getBookingsBe();
              args.onPressed = () {
                SettingController settingController = Get.find();
                settingController.isSelected.value = 1;
                photoshootController.selectedIndex.value = 0;
                GoRouter.of(context).pop();
                GoRouter.of(context).pop();
                GoRouter.of(context).pop();
              };
              WebReusedWidgets().successMessageBox(context, args);
            } else {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => SuccessMessageScreen(args: args)));
            }
          } else {
            isError.value = true;
            error.value = SystemErrorMessages.slotNotAvailable;
          }
        } else {
          await requestARevision(
            context,
            model,
            chatId!,
          );
        }
      }
    } catch (e) {
      EasyLoading.dismiss();
    }
  }

  Future<Map<String, int>> getTotalPrice() async {
    return await Bookings().getTotalPrice(
        startDate: startDateTime.value.toString(),
        endDate: endDateTime.value.toString(),
        packageId: selectedPkg!.value.id ?? 0);
  }
}
