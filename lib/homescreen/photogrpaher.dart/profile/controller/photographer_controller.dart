import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/web-functions.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/random.dart' as js;

class PhotographerController extends GetxController {
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  SearchedUserModel? searchedUserModel;
  RxBool loading = false.obs;

  Future<void> getPhotographerProfileById(id, {int? packageDetailId}) async {
    loading.value = true;
    SearchData().getPhotographerProfileById(id).then((value) => {
          photographerProfile.value = value,
          if (kIsWeb) updateTags(),
          if (packageDetailId != null)
            {
              Get.find<CreateBookingController>().selectedPkg!.value =
                  photographerProfile.value.bookingItems!
                      .firstWhere((element) => element.id == packageDetailId),
            },
          loading.value = false,
        });
  }

  updateTags() {
    if (kIsWeb) {
      js.WebFunctions().updateMetaTags(
          '${photographerProfile.value.firstName}+${photographerProfile.value.lastName}',
          photographerProfile.value.about!,
          photographerProfile.value.profilePhoto!);
    }
  }

  bool isPhotographer(context) {
    return AuthController().isVerifiedPhotographer;
  }

  bool isMe(int? id, {String? username}) {
    LocalStorage storage = LocalStorage('nyoko');
    if (id != null) {
      if (storage.getItem('id') == id) {
        return true;
      }
    }
    if (username != null) {
      if (storage.getItem('username') == username) {
        return true;
      }
    }
    return false;
  }

  String? get profilePhoto => photographerProfile.value.profilePhoto ?? null;
  String get fullName =>
      "${photographerProfile.value.firstName} ${photographerProfile.value.lastName}"
          .capitalize!;
  String? get coverPhoto => photographerProfile.value.coverPhoto ?? null;
  String? get homeLocation => photographerProfile.value.homeLocation ?? null;
  String? get about => photographerProfile.value.about ?? null;
  String get getRating => AuthController().isVerifiedPhotographer
      ? '${photographerProfile.value.totalRatingAsUser!.toStringAsFixed(1)} (${photographerProfile.value.totalReviewsAsUser})'
      : '${photographerProfile.value.totalRating!.toStringAsFixed(1)} (${photographerProfile.value.totalReviews})';
  List<PortfolioImage> get getAllImages {
    PortfolioImage portfolioImage = PortfolioImage(
        id: null, user: null, file: photographerProfile.value.coverPhoto!);
    return [portfolioImage, ...photographerProfile.value.portfolioImages!];
  }
}
