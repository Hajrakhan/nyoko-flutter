import 'dart:io';

import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:http/http.dart' as http;

import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:http_parser/http_parser.dart';

class ProfileController extends GetxController {
  var formKey = GlobalKey<FormState>();

  Rx<ProfileModel> profile = ProfileModel().obs;
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  PortfolioController portfolioController = Get.put(PortfolioController());
  RxBool isLoading = false.obs;
  RxBool isProfileLoadin = false.obs;
  RxString error = "".obs;
  GlobalKey<ContainedTabBarViewState> key = GlobalKey();

  RxBool isError = false.obs;
  Rx<TransactionModel> transactions = TransactionModel().obs;

  //Edit profile
  TextEditingController firstName = TextEditingController();
  TextEditingController lastName = TextEditingController();
  RxString gender = "".obs;
  TextEditingController homeAdress = TextEditingController();
  Rx<TextEditingController> dobController = TextEditingController().obs;
  Rx<DateTime> initialValue = DateTime((DateTime.now().year - 18)).obs;
  TextEditingController phoneController = TextEditingController();
  TextEditingController languageController = TextEditingController();
  TextEditingController bioController = TextEditingController();
  TextEditingController cameraController = TextEditingController();
  TextEditingController otherEquipmentController = TextEditingController();

  RxString selectedCurrency = "".obs;
  RxString currency = "".obs;
  final List<String> genderOptions = ['Male', 'Female', 'Prefer not to say'];
  @override
  void onInit() {
    getFullProfile();

    super.onInit();
  }

  DateTime? selectedDate;

  getProfile() async {
    isProfileLoadin.value = true;
    profile.value = await Profile.getProfile();
    profile.refresh();
    isProfileLoadin.value = false;
  }

  bool get isVerifiedPhotographer {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified') &&
          storage.getItem('role') == 'photographer') {
        return true;
      }

      return false;
    }
    return false;
  }

  getFullProfile() async {
    isLoading.value = true;
    await getProfile();

    await SearchData()
        .getPhotographerProfileById(profile.value.id!)
        .then((value) => {
              photographerProfile.value = value,
            });
    if (isVerifiedPhotographer == true) {
      await portfolioController.getPortfolioBe();
    }
    isLoading.value = false;
  }

  getProfilePortfolio() async {
    isLoading.value = true;
    await getProfile();

    await portfolioController.getPortfolioBe();
    isLoading.value = false;
  }

  get portflio => portfolioController.portfolio;

  initializeController() {
    error.value = "";
    isError.value = false;
    firstName.text = profile.value.firstName!;
    lastName.text = profile.value.lastName!;
    gender.value = genderOptions.contains(profile.value.gender)
        ? profile.value.gender!
        : "";

    homeAdress.text = profile.value.homeLocation!;
    if (profile.value.dateBirth != null) {
      dobController.value.text =
          '${profile.value.dateBirth!.day} ${monthName(profile.value.dateBirth!.month!)} ${profile.value.dateBirth!.year}';
      initialValue!.value = profile.value.dateBirth!;
    }
    selectedDate = profile.value.dateBirth;
    phoneController.text = profile.value.phone!;
    languageController.text = profile.value.languages!;
    bioController.text = profile.value.about!;
    cameraController.text = profile.value.camera!;
  }

  reset() {
    firstName.dispose();
    lastName.dispose();
    gender.value = "";
    homeAdress.dispose();
    dobController.value.dispose();
    phoneController.dispose();
    languageController.dispose();
    bioController.dispose();
    cameraController.dispose();
  }

  editProfile(context, {bool goBackToFirstTab = true}) async {
    if (profile.value.profileImage == "") {
      error.value = 'Please upload profile photo';
      isError.value = true;
    } else if (profile.value.coverImage == "") {
      error.value = 'Please upload cover photo';
      isError.value = true;
    } else if (!isAdult(selectedDate)) {
      error.value = 'Age must be greater then 18';
      isError.value = true;
    } else {
      FocusScope.of(context).unfocus();

      if (formKey.currentState!.validate()) {
        ProfileModel profileModel = ProfileModel(
            firstName: firstName.text,
            lastName: lastName.text,
            gender: gender.value,
            homeLocation: homeAdress.text,
            // dateBirth: selectedDate ??
            //     DateTime.now().subtract(const Duration(days: 18 * 365)),
            phone: phoneController.text,
            languages: languageController.text,
            about: bioController.text,
            camera: cameraController.text,
            equipment: otherEquipmentController.text);
        EasyLoading.show(status: 'Updating');
        int status = await Profile.updateProfile(profileModel);
        EasyLoading.dismiss();
        if (status == 200) {
          error.value = "Your profile has been updated successfully";
          isError.value = false;
          getProfile();
          if (goBackToFirstTab) {
            key.currentState!.previous();
          }
          return true;

          //alert
        } else if (status == 500) {
          isError.value = true;
          error.value = "Try again Later";
          return false;
        }
      } else {
        error.value =
            "Please ensure you fill in all mandatory details correctly and try again";
        isError.value = true;
      }
    }
  }

  getTransactions() async {
    isLoading.value = true;
    transactions.value = await TransactionsBe.payments();
    isLoading.value = false;
  }

  Future<List<CurrencyModel>> getCurrency() async {
    List<CurrencyModel> currency = await Profile.getCurrency();
    return currency;
  }

  Future<String>? getMyCurrency() async {
    LocalStorage storage = LocalStorage('nyoko');
    await storage.ready;
    String currency = storage.getItem('currency') ?? 'USD';
    selectedCurrency.value = currency;
    return currency;
  }

  updateCurrency(context) async {
    if (currency.value != "") {
      EasyLoading.show(status: 'Loading...');

      Profile.updateCurrency(currency.value).then((value) async {
        PackagesController().getPackages();
        DashboardController dashboardController = Get.find();
        await dashboardController.getDashboardData();

        if (value == 200) {
          selectedCurrency.value = currency.value;
          selectedCurrency.refresh();
          LocalStorage storage = LocalStorage('nyoko');
          storage.setItem('currency', currency.value);
          isError.value = false;
          error.value = 'Currency updated successfully';
          EasyLoading.dismiss();
        } else {
          isError.value = false;
          error.value = 'Something went wrong';
        }
      });
    }
  }

  Future<String> uplaodIdCard(
    String nationalId,
  ) async {
    print('nation id is $nationalId, ');
    String status = await Profile.uploadIdCard(nationalId);
    return status;
  }

  Future<String> uplaodPortfolioPdf(
    String portfolio,
  ) async {
    String status = await Profile.uploadPortfoliopdf(portfolio);
    return status;
  }

  uploadCoverPhoto(context, isWeb) async {
    bool? temp;
    temp = !isWeb ? await checkForPermissions(context) : temp = true;
    if (temp == true) {
      ImagePicker()
          .pickImage(source: ImageSource.gallery, requestFullMetadata: false)
          .then((value) async {
        if (value != null) {
          EasyLoading.show(status: 'Uploading');
          int status;
          if (isWeb) {
            Uint8List imageBytes = await value.readAsBytes();

            status = await Profile.updateCoverImageWeb(imageBytes);
          } else {
            status = await Profile.updateCoverPhoto(value.path);
          }
          if (status == 200) {
            getProfile();
            EasyLoading.dismiss();
            error.value = "Cover photo updated successfuly";
            isError.value = false;
          } else {
            EasyLoading.dismiss();
            error.value = "Failed to update cover photo. Try again";
            isError.value = true;
          }
        }
      });
    }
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

  uploadProfileImage(context, isWeb) async {
    bool? temp;
    temp = !isWeb ? await checkForPermissions(context) : temp = true;
    if (temp == true) {
      ImagePicker()
          .pickImage(source: ImageSource.gallery, requestFullMetadata: false)
          .then((value) async {
        if (value != null) {
          EasyLoading.show(status: 'Uploading');

          int status;
          if (isWeb) {
            Uint8List imageBytes = await value.readAsBytes();

            status = await Profile.updateProfileImageWeb(imageBytes);
          } else {
            status = await Profile.updateProfileImage(value.path);
          }
          if (status == 200) {
            getProfile();
            EasyLoading.dismiss();
            error.value = "Profile photo updated successfully";
            isError.value = false;
          } else {
            EasyLoading.dismiss();
            error.value = "Failed to update profile photo. Try again";
            isError.value = true;
          }
        }
      });
    }
  }

  Future<void> uploadProfileImageForWeb(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      Uint8List imageBytes = await image.readAsBytes();

      Profile.updateProfileImageWeb(imageBytes).then((value) => {
            if (value == 200)
              {
                getProfile(),
                EasyLoading.dismiss(),
                error.value = "Profile photo updated successfully",
                isError.value = false
              }
            else
              {
                EasyLoading.dismiss(),
                error.value = "Failed to update profile photo. Try again",
                isError.value = true
              }
          });
    }
  }

  bool get ableToRequest {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('data_verified') != null) {
      if (storage.getItem('data_verified')) {
        return false;
      }
      return true;
    }
    return true;
  }

  bool isAdult(DateTime? birthDate) {
    if (birthDate == null) {
      return true;
    } else {
      DateTime today = DateTime.now();

      int yearDiff = today.year - birthDate.year;
      int monthDiff = today.month - birthDate.month;
      int dayDiff = today.day - birthDate.day;

      return yearDiff > 18 ||
          yearDiff == 18 && monthDiff > 0 ||
          yearDiff == 18 && monthDiff == 0 && dayDiff >= 0;
    }
  }
}
