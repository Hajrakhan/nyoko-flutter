import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/functions/common_functions.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/Utils/eliminated-functionality/photovault-controller.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/deliverable.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/splash/auth_controller.dart';

class BookingDetailController extends GetxController {
  //Rating
  RxInt ratingSelected = 0.obs;
  final TextEditingController reviewController = TextEditingController();
  RxBool isError = false.obs;
  ScrollController yourScrollController = ScrollController();

  RxString error = "".obs;
  Rx<BookingModel>? selectedBooking;
  Rx<bool> isLoading = false.obs;

  final userActionStatuses = ['Pending', 'Delivered', 'Completed'];
  final photographerActionStatuses = [
    'Pending',
    'Confirmed',
    'Delivered',
  ];

  RxBool isLinkLoading = false.obs;
  DeliverableModel? folderName;
  Rx<TextEditingController> linkController = TextEditingController().obs;
  final formKey = GlobalKey<FormState>();

  isPhotographer() {
    return AuthController().getMyId() ==
        selectedBooking!.value.photographer!.id;
  }

  reset() {
    folderName = null;
    linkController.value.text = "";
    reviewController.text = "";
    isError.value = false;
    error.value = "";
    ratingSelected.value = 0;
  }

  setSelectedBooking(BookingModel booking) {
    reset();
    selectedBooking = booking.obs;
    List statuses = ['Delivered', 'Completed', 'Confirmed'];
    if (statuses.contains(bookingStatus)) {
      getDeliverables(booking.id);
    }
  }

  getDeliverables(id) async {
    isLinkLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    folderName = await photovaultBackend.getFolder(bookingId);
    if (folderName!.externalLink != null) {
      linkController.value.text = folderName!.externalLink!;
    }
    isLinkLoading.value = false;
  }

  String get bookingStatus => selectedBooking!.value.bookingStatus!.name;

  @override
  void onInit() {
    reset();
    super.onInit();
  }

  isVerifiedPhotographer(context) => AuthController().isVerifiedPhotographer;

  onRatingUpdate(rating) {
    ratingSelected.value = int.parse(rating.toString().split('.').first);
  }

  onRatingReply(reviewId) {
    if (ratingSelected.value == 0) {
      yourScrollController.animateTo(
        0.0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
      error.value = ValidationErrors.emptyRating;
      isError.value = true;
    } else {
      BookingReviwsData.replyToReview(
        reviewId: reviewId,
        reply: reviewController.text,
        photographerRating: ratingSelected.value,
      ).then((value) {
        if (value == 201) {
          //show a snackbar
          selectedBooking!.refresh();

          error.value = SuccessMessage.reviewAdded;
          isError.value = false;
          reviewController.clear();
        } else {
          yourScrollController.animateTo(
            0.0,
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
          );
          //show a snackbar
          error.value = SystemErrorMessages.reviewFailed;

          isError.value = true;
        }
      });
    }
  }

  onRatingSubmit() {
    if (ratingSelected.value == 0) {
      yourScrollController.animateTo(
        0.0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
      error.value = ValidationErrors.emptyRating;
      isError.value = true;
    } else {
      CreateReview review = CreateReview(
        bookingId: selectedBooking!.value.id ?? 0,
        userId: 0,
        photographerId: selectedBooking!.value.photographer!.id ?? 0,
        rating: ratingSelected.value,
        review: reviewController.text,
      );
      BookingReviwsData.postReview(review).then((value) => {
            if (value == 201)
              {
                selectedBooking!.refresh(),
                EasyLoading.dismiss(),
                reviewController.clear()
              }
            else
              {}
          });
    }
  }

  Future<void> getBookingByIdBe(id) async {
    selectedBooking = null;
    isLoading.value = true;
    EasyLoading.show(status: LoadingMessage.loading);
    BookingModel? bookingModel = await Bookings().getBookingById(id);
    if (bookingModel != null) {
      setSelectedBooking(bookingModel);
      selectedBooking!.refresh();
      EasyLoading.dismiss();
    } else {
      selectedBooking = null;
      EasyLoading.dismiss();
    }
    isLoading.value = false;
  }

  updateBookingStatus({required String status, required context}) async {
    try {
      print('1212');
      if (linkController.value.text == "" && status == AppString.delivered) {
        isError.value = true;
        error.value = 'Please attach a link before delivering the booking';
        print("returning 4030");
        return 400;
      } else {
        EasyLoading.show(status: LoadingMessage.updating);
        isError.value = false;
        error.value = "";
        int response =
            await Bookings().updateStatus(selectedBooking!.value.id!, status);

        if (response == 200) {
          selectedBooking!.value.bookingStatus!.name = status;
          selectedBooking!.refresh();
          try {
            Get.find<PhotoshootController>().getBookingsBe();
            Get.find<BookingDetailController>()
                .getBookingByIdBe(selectedBooking!.value.id);
          } catch (e) {}
        }
        return response;
      }
    } catch (e) {
      yourScrollController.animateTo(
        0.0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
      String errorMessage = parseError(e);

      isError.value = true;
      error.value = errorMessage;
    } finally {
      EasyLoading.dismiss();
    }
  }

  String? get profilePicture {
    if (AuthController().getMyId() == selectedBooking!.value.photographer!.id) {
      return selectedBooking!.value.user?.profilePhoto;
    } else {
      return selectedBooking!.value.photographer!.profilePhoto!;
    }
  }

  int? get userId =>
      AuthController().getMyId() == selectedBooking!.value.photographer!.id
          ? selectedBooking!.value.user?.id!
          : selectedBooking!.value.photographer?.id;

  String? get pacakgeName => selectedBooking!.value.bookingItemId?.name;
  int? get bookingId => selectedBooking!.value.id!;

  String? get name => AuthController().getMyId() ==
          selectedBooking!.value.photographer!.id
      ? "${selectedBooking!.value.user!.firstName!} ${selectedBooking!.value.user!.lastName!}"
      : '${selectedBooking!.value.photographer!.firstName!} ${selectedBooking!.value.photographer!.lastName!}';

  String get duration => selectedBooking == null
      ? ""
      : '${(selectedBooking!.value!.startDate!.difference(selectedBooking!.value!.endDate!).inHours * -1)} ${selectedBooking!.value!.startDate!.difference(selectedBooking!.value!.endDate!).inHours * -1 == 1 ? 'hour' : 'hours'}';

  String get time => selectedBooking == null
      ? ""
      : '${monthNameShort(selectedBooking!.value.startDate!.month)} ${selectedBooking!.value.startDate!.day}';

  String get date => CommonFunctions.formatTime(
      selectedBooking!.value.startDate!.hour,
      selectedBooking!.value.startDate!.minute);

  String get location =>
      selectedBooking!.value.bookingLocation ??
      'No location provided by the client';

  bool get dispute => selectedBooking!.value.dispute!;
}
