import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/splash/auth_controller.dart';

class PhotographerController extends GetxController {
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  SearchedUserModel? searchedUserModel;
  RxBool loading = false.obs;

  Future<void> getPhotographerProfileById(id, {int? packageDetailId}) async {
    print("2345");

    loading.value = true;
    SearchData().getPhotographerProfileById(id).then((value) => {
          photographerProfile.value = value,
          if (packageDetailId != null)
            {
              print("mnjbhvgcfdxcfgtyhujikoljhgvfctgyhuioklp"),
              Get.find<CreateBookingController>().selectedPkg!.value =
                  photographerProfile.value.bookingItems!
                      .firstWhere((element) => element.id == packageDetailId),
              print("kijuhygtfrdftgyhujiko"),
            },
          loading.value = false,
        });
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
}
