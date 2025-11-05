import 'package:get/get.dart';
import 'package:nyoko/backend/profile.dart';

import 'package:nyoko/models/my-shoots.dart';
import 'package:nyoko/models/my-submissions.dart';

class UserProfileController extends GetxController {
  Rx<MySubmissionsModel> mapUploads = MySubmissionsModel().obs;
  Rx<MyShootsModel> myShoots = MyShootsModel().obs;
  Rx<MyShootsModel> sharedWithMe = MyShootsModel().obs;

  RxBool isLoading = false.obs;
  RxString error = "".obs;

  RxBool isError = false.obs;
  getMapUploads() async {
    isLoading.value = true;
    mapUploads.value = await Profile.getMapUploads();
    mapUploads.refresh();
    isLoading.value = false;
  }

  getMyShoots() async {
    isLoading.value = true;
    myShoots.value = await Profile.getMyShoots();
    myShoots.refresh();
    isLoading.value = false;
  }

  getSharedWithMe() async {
    isLoading.value = true;
    sharedWithMe.value = await Profile.getSharedWithMe();
    sharedWithMe.refresh();
    isLoading.value = false;
  }

  reset() {}
}
