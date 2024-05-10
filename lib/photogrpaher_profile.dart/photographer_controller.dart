import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/search_screen/models/searchedUser.dart';

class ProfileController extends GetxController {
  ProfileController(
      {required this.selectedPhotographer, this.searchedUserModel});
  SearchedUserModel? searchedUserModel;
  int selectedPhotographer;
  Rx<PhotographerFullProfile>? photographerFullProfile;
  RxBool loading = false.obs;
  getPhotographerProfile(int id) async {
    loading.value = true;
    SearchData().getPhotographerProfileById(id).then((value) {
      photographerFullProfile!.value = value;
      loading.value = false;
    });
  }

  @override
  void onInit() {
    getPhotographerProfile(selectedPhotographer);
    super.onInit();
  }

  bool isMe(int? id, {String? username}) {
    LocalStorage storage = LocalStorage('nyoko');
    print(id);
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

  String get profilePicture => searchedUserModel != null
      ? searchedUserModel!.photographer!.profilePhoto!
      : photographerFullProfile!.value.profilePhoto!;
}
