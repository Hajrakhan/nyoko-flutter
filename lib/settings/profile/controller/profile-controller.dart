import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:get/get_rx/get_rx.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/search/controller/home_controller.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class ProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();

  Rx<ProfileModel> profile = ProfileModel().obs;
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  PortfolioController portfolioController = Get.put(PortfolioController());
  RxBool isLoading = false.obs;
  RxBool isProfileLoadin = false.obs;
  RxString error = "".obs;
  RxBool isError = false.obs;
  Rx<TransactionModel> transactions = TransactionModel().obs;

  //Edit profile
  TextEditingController firstName = TextEditingController();
  TextEditingController lastName = TextEditingController();
  TextEditingController gender = TextEditingController();
  TextEditingController homeAdress = TextEditingController();
  Rx<TextEditingController> dobController = TextEditingController().obs;
  TextEditingController phoneController = TextEditingController();
  TextEditingController languageController = TextEditingController();
  TextEditingController bioController = TextEditingController();
  TextEditingController cameraController = TextEditingController();
  RxString selectedCurrency = "".obs;
  RxString currency = "".obs;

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
      await getPortfolio();
    }
    isLoading.value = false;
  }

  getPortfolio() => portfolioController.getPortfolioBe();

  get portflio => portfolioController.portfolio;

  initializeController() {
    firstName.text = profile.value.firstName!;
    lastName.text = profile.value.lastName!;
    gender.text = profile.value.gender!;
    homeAdress.text = profile.value.homeLocation!;
    dobController.value.text =
        '${profile.value.dateBirth!.day} ${monthName(profile.value.dateBirth!.month!)} ${profile.value.dateBirth!.year}';
    selectedDate = profile.value.dateBirth;
    phoneController.text = profile.value.phone!;
    languageController.text = profile.value.languages!;
    bioController.text = profile.value.about!;
    cameraController.text = profile.value.camera!;
  }

  reset() {
    firstName.dispose();
    lastName.dispose();
    gender.dispose();
    homeAdress.dispose();
    dobController.value.dispose();
    phoneController.dispose();
    languageController.dispose();
    bioController.dispose();
    cameraController.dispose();
  }

  editProfile(context) {
    if (!isAdult(selectedDate!)) {
      error.value = 'Age must be greater then 18';
      isError.value = true;
    } else {
      FocusScope.of(context).unfocus();

      ProfileModel profileModel = ProfileModel(
        firstName: firstName.text,
        lastName: lastName.text,
        gender: gender.text,
        homeLocation: homeAdress.text,
        dateBirth: selectedDate ??
            DateTime.now().subtract(const Duration(days: 18 * 365)),
        phone: phoneController.text,
        languages: languageController.text,
        about: bioController.text,
        camera: cameraController.text,
      );
      if (formKey.currentState!.validate()) {
        EasyLoading.show(status: 'Updating');

        Profile.updateProfile(profileModel).then((value) => {
              EasyLoading.dismiss(),
              if (value == 200)
                {
                  //alert
                  isError.value = false,
                  error.value = 'Profile Updated Successfully',
                  getProfile()
                }
              else if (value == 500)
                {
                  isError.value = true,
                  error.value = "Age must be greater than 18"
                }
            });
      } else {
        isError.value = true;
        error.value = "something went wrong";
      }
    }
  }

  getTransactions() async {
    isLoading.value = true;
    transactions.value = await TransactionsBe.payments();
    isLoading.value = false;
  }

  double getTotalAmount() {
    var totalAmount = 0.0;
    if (transactions.value.data!.isNotEmpty) {
      for (var i = 0; i < transactions.value.data!.length; i++) {
        if (transactions.value.data![i].statusId!.name == "Success") {
          totalAmount = transactions.value.data![i].amount! + totalAmount;
        }
      }
    } else {
      totalAmount = 0;
    }

    return totalAmount;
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
      EasyLoading.show(status: 'loading...');

      Profile.updateCurrency(currency.value).then((value) async {
        EasyLoading.dismiss();
        PackagesController().getPackages();
        DashboardController dashboardController = Get.find();
        await dashboardController.getDashboardData();

        if (value == 200) {
          selectedCurrency.value = currency.value;
          selectedCurrency.refresh();
          LocalStorage storage = LocalStorage('nyoko');
          storage.setItem('currency', currency.value);
          isError.value = false;
          error.value = 'Currency Updated Successfully';
          HomeController homeController = Get.find();
          homeController.pagingController.value.refresh();
        } else {
          isError.value = false;
          error.value = 'Something went wrong';
        }
      });
    }
  }

  Future<int> becomePhotographer(String nationalId, String portfolio) async {
    print('nation id is $nationalId,  $portfolio');
    int status = await Profile.becomePhotographer(nationalId, portfolio);
    return status;
  }

  uploadCoverPhoto(context) async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker().pickImage(source: ImageSource.gallery).then((value) {
        if (value != null) {
          EasyLoading.show(status: 'Uploading');
          Profile.updateCoverPhoto(value.path).then((value) async => {
                if (value == 200) {getProfile(), EasyLoading.dismiss()}
              });
        }
      });
    }
  }

  uploadProfileImage(context) async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker().pickImage(source: ImageSource.gallery).then((value) {
        if (value != null) {
          EasyLoading.show(status: 'Uploading');
          Profile.updateProfileImage(value.path).then((value) => {
                if (value == 200) {getProfile(), EasyLoading.dismiss()}
              });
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

  bool isAdult(DateTime birthDate) {
    DateTime today = DateTime.now();

    int yearDiff = today.year - birthDate.year;
    int monthDiff = today.month - birthDate.month;
    int dayDiff = today.day - birthDate.day;

    return yearDiff > 18 ||
        yearDiff == 18 && monthDiff > 0 ||
        yearDiff == 18 && monthDiff == 0 && dayDiff >= 0;
  }
}
