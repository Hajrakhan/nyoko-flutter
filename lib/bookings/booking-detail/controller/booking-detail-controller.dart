import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/raiting.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/models/dropboxFile.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/upload.dart';
import 'package:nyoko/settings/profile/profile-controller.dart';
import 'package:provider/provider.dart';

class BookingDetailController extends GetxController {
  //Rating
  RxInt ratingSelected = 0.obs;
  final TextEditingController reviewController = TextEditingController();
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  RxString error = "".obs;
  PhotoshootController photoshootController = Get.find();
  List<DeliverableModel> deliverables = [];
  List<String> files = [];
  List<DropboxFileModel> dropboxFile = [];
  DeliverableModel? folderName;

  reset() {
    isError = false.obs;
    error = "".obs;
  }

  isVerifiedPhotographer(context) => ProfileController().isVerifiedPhotographer;

  Future getDeliverables(bookingId) async {
    isLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    deliverables = await photovaultBackend.getFolders();
    folderName =
        deliverables.where((element) => element.booking.id == bookingId).first;
    await getFiles(bookingId);
    isLoading.value = false;
  }

  Future<void> getFiles(int bookingId) async {
    isLoading.value = true;
    PhotovaultBackend photovaultBackend = PhotovaultBackend();
    dropboxFile = await photovaultBackend.getPictures(bookingId);
    FileUploadProvider fileUploadProvider = FileUploadProvider();
    if (fileUploadProvider.jobs.isNotEmpty) {
      Iterable<Job> job = fileUploadProvider.jobs.where(
        (element) => element.bookingId == bookingId,
      );
      if (job.isNotEmpty) {
        job.first.uploadedFiles = [];
      }
    }

    files = dropboxFile.map((e) => e.file ?? '').toList();

    isLoading.value = false;
  }

  onRatingUpdate(rating) {
    ratingSelected.value = int.parse(rating.toString().split('.').first);
  }

  onRatingSubmit() {
    if (ratingSelected.value == 0) {
      photoshootController.error.value = "Please select a rating";
      photoshootController.isError.value = true;
    } else {
      CreateReview review = CreateReview(
        bookingId: photoshootController.selectedBooking!.value.id ?? 0,
        userId: 0,
        photographerId:
            photoshootController.selectedBooking!.value.photographer!.id ?? 0,
        rating: ratingSelected.value,
        review: reviewController.text,
      );
      BookingReviwsData.postReview(review).then((value) => {
            if (value == 201)
              {
                updateBookingStatus(status: 'Completed'),
                EasyLoading.dismiss(),
                reviewController.clear()
              }
            else
              {
                //show a snackbar
              }
          });
    }
  }

  updateBookingStatus({required String status}) async {
    photoshootController.selectedBooking!.value.bookingStatus!.name = status;
    photoshootController.selectedBooking!.refresh();

    var response = await Bookings()
        .updateStatus(photoshootController.selectedBooking!.value!.id!, status);

    if (response == 200) {
      photoshootController.bookings
          .firstWhere((element) =>
              element.id == photoshootController.selectedBooking!.value!.id!)
          .bookingStatus!
          .name = status;

      photoshootController.getPendingBookingsAndSet();
      return response;
    }
  }
}
