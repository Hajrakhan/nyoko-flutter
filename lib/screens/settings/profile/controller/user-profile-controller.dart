import 'package:get/get.dart';
import 'package:qpc/backend/profile.dart';

import 'package:qpc/models/my-shoots.dart';
import 'package:qpc/models/my-submissions.dart';

class UserProfileController extends GetxController {
  Rx<MySubmissionsModel> myUploads = MySubmissionsModel().obs;
  Rx<SubmissionsModel> otherUserUploads = SubmissionsModel().obs;

  Rx<MyShootsModel> myShoots = MyShootsModel().obs;
  Rx<MyShootsModel> sharedWithMe = MyShootsModel().obs;

  RxBool isLoading = false.obs;
  RxString error = "".obs;

  RxBool isError = false.obs;
  getMapUploads() async {
    isLoading.value = true;
    myUploads.value = await Profile.getMyMapUploads();
    myUploads.refresh();
    isLoading.value = false;
  }

  getMapUploadsForOtherUser(userId) async {
    isLoading.value = true;
    otherUserUploads.value = await Profile.getMapUploads(userId);
    otherUserUploads.refresh();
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
