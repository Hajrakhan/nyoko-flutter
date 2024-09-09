import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class PhotographerController extends GetxController {
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  SearchedUserModel? searchedUserModel;
  RxBool loading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getPhotographerProfileById(id) async {
    loading.value = true;
    await SearchData().getPhotographerProfileById(id).then(
        (value) => {photographerProfile.value = value, loading.value = false});
  }

  bool isPhotographer(context) {
    return ProfileController().isVerifiedPhotographer;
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

  String get profilePhoto => photographerProfile.value.profilePhoto!;
  String get fullName =>
      "${photographerProfile.value.firstName} ${photographerProfile.value.lastName}"
          .capitalize!;
  String get coverPhoto => photographerProfile.value.coverPhoto!;
  String get homeLocation => photographerProfile.value.homeLocation!;
  String get about => photographerProfile.value.about!;
  String get getRating => ProfileController().isVerifiedPhotographer
      ? '${photographerProfile.value.totalRatingAsUser} (${photographerProfile.value.totalReviewsAsUser})'
      : '${photographerProfile.value.totalRating} (${photographerProfile.value.totalReviews})';
}
