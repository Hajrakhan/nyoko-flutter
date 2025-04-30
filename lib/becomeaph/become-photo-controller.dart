import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/text_consts/errors/validation_errors.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

class BecomePhotographerController extends GetxController {
  ProfileController profileController = Get.put(ProfileController());
  PackagesController packagesController = Get.put(PackagesController());
  RxString nationalId = "".obs;
  RxInt currentIndex = 0.obs;
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);

  final places = FlutterGooglePlacesSdk(envConsts().GOOGLE_MAP_API_KEY);
  RxString portfolio = "".obs;
  RxString error = "".obs;

  RxBool isError = false.obs;

  Future<String> becomePhotographer() async {
    String? status = await Profile.becomeAPhotographer();
    return status!;
  }

  Future<bool> updateProfile(context) async {
    var status =
        await profileController.editProfile(context, goBackToFirstTab: false);
    if (status == true) {
      profileController.isError.value = false;
      profileController.error.value = "";

      EasyLoading.showSuccess(SuccessMessage.profileUpdated);
      await Future.delayed(const Duration(seconds: 3));
      EasyLoading.dismiss();
      return true;
    } else {
      return false;
    }
  }

  uploadPortfolioPdf(context) async {
    try {
      bool? temp = await checkForPermissions(context);
      if (temp == true) {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: [
            'pdf',
          ],
        );
        if (result != null) {
          if (result.files.first.name.endsWith('.pdf')) {
            EasyLoading.show(status: "uploading");

            if (kIsWeb) {
              Uint8List imageBytes = result.files.single.bytes!;

              int status1 = await Profile.updatePortfolioWeb(imageBytes);
              if (status1 == 200) {
                EasyLoading.dismiss();
                EasyLoading.showSuccess("Uploaded");
                profileController.profile.value.pdfAttached = true;

                portfolio.value = result.files.single.name;
              }
            } else {
              String status = await profileController
                  .uplaodPortfolioPdf(result.files.single.path!);
              EasyLoading.dismiss();
              EasyLoading.showSuccess("Uploaded");

              if (status == "success") {
                portfolio.value = result.files.single.path!;
                profileController.profile.update((val) {
                  if (val != null) {
                    val.pdfAttached = true;
                  }
                });
              } else {}
            }
          } else {
            showSnackBar(ValidationErrors.invalidPDFFile, false, context);
          }
        }
      }
    } catch (e) {
      EasyLoading.dismiss();

      showSnackBar(SystemErrorMessages.pDFUploadFailed, false, context);
    }
  }

  uploadIdCardWeb(context) async {
    ImagePicker()
        .pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    )
        .then((value) async {
      if (value != null) {
        final fileExtension = value.name.split('.').last.toLowerCase();
        if (fileExtension == 'png' ||
            fileExtension == 'jpg' ||
            fileExtension == 'jpeg') {
          EasyLoading.show(status: "Uploading");
          Uint8List bytes = await value.readAsBytes();
          String status = await Profile.uploadIdCardWeb(bytes);
          if (status == "success") {
            nationalId.value = value.path;
            EasyLoading.dismiss();
            profileController.isError.value = false;
            profileController.profile.value.cardAttached = true;
          } else {
            profileController.error.value = status;
            profileController.isError.value = false;
          }
        } else {
          showSnackBar(ValidationErrors.invalidImageType, false, context);
        }
      }
    });
  }

  Future<bool> updatePackage(context) async {
    bool status;
    if (packagesController.packages.isNotEmpty) {
      packagesController.selectedPackage.value = packagesController.packages[0];
      status = await packagesController.updatePackage(
        pop: false,
        context,
      );
      if (status == true) {
        packagesController.error.value = "";
        EasyLoading.showSuccess(SuccessMessage.packageUpdated);
        await Future.delayed(Duration(seconds: 2));
        return true;
      } else {
        return false;
      }
    } else {
      status = await packagesController.createPackage(context, pop: false);
      if (status == true) {
        packagesController.error.value = "";

        EasyLoading.showSuccess(SuccessMessage.packageUpdated);

        await Future.delayed(Duration(seconds: 2));
        return true;
      } else {
        return false;
      }
    }
  }

  publishUnpublishPhotographer() {}

  get isChecklistComplete =>
      isProfileComplete == true &&
      isPortfolioComplete &&
      isPackageUploaded &&
      isCardAttached;

  get isPortfolioComplete =>
      profileController.portfolioController.portfolio.length >= 10
          ? true
          : false;

  get isPackageUploaded => packagesController.packages.isNotEmpty;

  get isCardAttached => profileController.profile.value.cardAttached!;

  get isProfileComplete =>
      profileController.profile.value.profileImage != "" &&
      profileController.profile.value.coverImage != "" &&
      profileController.profile.value.firstName != "" &&
      profileController.profile.value.lastName != "" &&
      profileController.profile.value.homeLocation != "" &&
      profileController.profile.value.about != "";
}
