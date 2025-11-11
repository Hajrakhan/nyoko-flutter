import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:qpc/Utils/functions/image_picker.dart';
import 'package:qpc/Utils/functions/parse_error.dart';
import 'package:qpc/Utils/text_consts/errors/validation_errors.dart';
import 'package:qpc/Utils/text_consts/message_texts.dart';
import 'package:qpc/backend/profile.dart';
import 'package:qpc/backend/search.dart';
import 'package:qpc/backend/transactions.dart';
import 'package:qpc/common.dart';

import 'package:qpc/models/currency.dart';
import 'package:qpc/models/my-shoots.dart';
import 'package:qpc/models/my-submissions.dart';
import 'package:qpc/models/photogapherProfile.dart';
import 'package:qpc/models/profile.dart';
import 'package:qpc/models/transection.dart';
import 'package:qpc/screens/settings/profile/controller/porfolio_controller.dart';
import 'package:qpc/screens/settings/profile/tabs/edit-profile-tab.dart';
import 'package:qpc/splash/auth_controller.dart';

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
