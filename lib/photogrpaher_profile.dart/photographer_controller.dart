import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/photogrpaher_profile.dart/photographer.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/search_screen/models/searchedUser.dart';
import 'package:provider/provider.dart';

class ProfileController extends GetxController {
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
    return Provider.of<ProfileP>(context).isVerifiedPhotographer();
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
}
