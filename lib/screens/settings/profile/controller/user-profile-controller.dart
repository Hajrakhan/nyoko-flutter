import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/common.dart';

import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/my-shoots.dart';
import 'package:nyoko/models/my-submissions.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/screens/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/screens/settings/profile/tabs/edit-profile-tab.dart';
import 'package:nyoko/splash/auth_controller.dart';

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
