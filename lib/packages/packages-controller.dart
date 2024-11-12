import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

class PackagesController extends GetxController {
  RxBool locationSelected = false.obs;
  RxList<PackageModel> packages = <PackageModel>[].obs;
  // int? noOfPackage;
  RxBool isLoading = false.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;

  //edit package
  DashboardController dashboardController = Get.find();

  Rx<TextEditingController> titleController = TextEditingController().obs;
  Rx<TextEditingController> priceController = TextEditingController().obs;
  Rx<TextEditingController> durationController = TextEditingController().obs;

  Rx<TextEditingController> photoController = TextEditingController().obs;
  Rx<TextEditingController> descriptionController = TextEditingController().obs;
  Rx<TextEditingController> locationController = TextEditingController().obs;

  RxBool locationLoading = false.obs;

  Rx<BookingCatagory>? selectedCategory;
  var formKey = GlobalKey<FormState>();
  late UpdateBookingItem bookingItemToBeUpdated;

  bool serviceEnabled = false;

  RxList<BookingCatagory> catagories = <BookingCatagory>[].obs;
  RxString selectedImagePath = "".obs;
  XFile? file;

  int longerThenExpected = 5;
  String currentLocation = '';
  Rx<Location> location = Location().obs;
  Rx<int> locationIds = (-1).obs;
  RxList portfolioIds = [].obs;
  RxList localportfolioIds = [].obs;

  // RxList imageIds = [].obs;
  RxList<PortfolioModel> imagesFromGallery = <PortfolioModel>[].obs;

  Rx<FindAutocompletePredictionsResponse> predictions =
      const FindAutocompletePredictionsResponse([]).obs;
  ProfileController profileController = Get.put(ProfileController());
  PortfolioController portfolioController = Get.find();
  @override
  void onInit() {
    // TODO: implement onInit
    getPackages();
    profileController.getMyCurrency();
    getAllCatagories();

    super.onInit();
  }

  Future<void> getPackages() async {
    isLoading.value = true;
    packages.value = await Bookings().getMyPackages();
    isLoading.value = false;
  }

  deletePackage(index, context) async {
    Bookings()
        .deleteBookingItem(packages[index].bookingItem!.id!)
        .then((value) => {
              if (value == 200)
                {
                  packages.removeAt(index),
                  packages.refresh(),
                  profileController.getFullProfile(),
                  dashboardController.getDashboardData(),
                  Navigator.pop(context),
                  // Navigator.pop(context)
                }
            });
  }

  getLocations(index) {
    return location;
  }

  resetControllers() {
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();
    formKey = GlobalKey<FormState>();
    portfolioIds.value = [];
    titleController.value.text = "";
    imagesFromGallery.value = [];
    selectedCategory = null;
    priceController.value.text = "";
    selectedImagePath.value = "";
    durationController.value.text = "";
    photoController.value.text = "";
    descriptionController.value.text = "";
    error.value = "";
    isError.value = false;
    locationIds.value = -1;
    location.value = Location();
  }

  resetErrors() {
    error.value = "";
    isError.value = false;
  }

  initializeEditPackage(index) async {
    imagesFromGallery.value = [];
    for (var element in packages[index].bookingItem!.portfolioImages!) {
      if (portfolioController.portfolio.any((e) => e.id == element.id)) {
      } else {
        imagesFromGallery.value.add(element);
      }

      portfolioIds.add(element.id);
    }

    isLoading.value = true;

    var localprice = packages[index].bookingItem?.price = packages[index]
        .bookingItem!
        .price
        .toString()
        .replaceAll(RegExp('[^0-9.]'), '')
        .toString();
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();
    titleController.value.text =
        '${packages[index].bookingItem?.name}'.capitalize ?? '';
    priceController.value.text = localprice ?? '';
    durationController.value.text =
        packages[index].bookingItem?.time.toString() ?? '';
    photoController.value.text = packages[index].bookingItem?.photos ?? '';
    descriptionController.value.text =
        '${packages[index].bookingItem?.description}'.capitalize ?? '';
    selectedImagePath.value = packages[index].bookingItem?.coverImage ?? "";
    localportfolioIds = portfolioIds;

    await getAllCatagories();
    selectedCategory = catagories
        .where((element) => element.id == packages[index].catagory!.id)
        .first
        .obs;
    location.value = Location(
        id: packages[index].location![0].id,
        address: packages[index].location![0].address);

    locationIds.value = packages[index].location![0].id!;
    isLoading.value = false;
    bookingItemToBeUpdated = UpdateBookingItem(
      portfolioImages: portfolioIds.value,
      id: packages[index].bookingItem!.id ?? 0,
      catagoryId: packages[index].bookingItem!.catagoryId ?? 0,
      name: titleController.value.text,
      price: priceController.value.text,
      time: int.parse(durationController.value.text),
      photos: photoController.value.text,
      description: descriptionController.value.text,
      coverImage: selectedImagePath.value,
    );
  }

  getAllCatagories() async {
    catagories.value = await Bookings().getCatagories();
    catagories.refresh();
  }

  updatePackage(context, index, {bool pop = true}) async {
    if (selectedImagePath.value == "") {
      error.value = "Please select a cover image";
      isError.value = true;
    } else if (portfolioIds.isEmpty) {
      error.value = "Please attach portfolio images";
      isError.value = true;
    } else if (formKey.currentState!.validate()) {
      error.value = "";
      isError.value = false;
      EasyLoading.show(
        status: 'Updating package...',
      );
      durationController.value.text.isEmpty
          ? durationController.value.text = '60'
          : durationController.value.text;
      bookingItemToBeUpdated = UpdateBookingItem(
        portfolioImages: portfolioIds,
        id: packages[index].bookingItem!.id ?? 0,
        name: titleController.value.text,
        description: descriptionController.value.text,
        time: int.parse(durationController.value.text),
        catagoryId: selectedCategory!.value.id,
        price: priceController.value.text,
        coverImage: selectedImagePath.value,
        photos: photoController.value.text,
      );
      Map bookingItem;
      bookingItem = bookingItemToBeUpdated.toMap();

      if (bookingItemToBeUpdated.coverImage!.startsWith('http')) {
        bookingItem.removeWhere((key, value) => key == 'cover_image');
      }

      int status;
      if (kIsWeb && file != null) {
        Uint8List bytes = await file!.readAsBytes();
        status = await Bookings().updateBookingItem(bookingItem, bytes);
      } else {
        status = await Bookings().updateBookingItem(bookingItem, null);
      }

      // int status = await Bookings().updateBookingItem(bookingItem);
      EasyLoading.dismiss();

      if (status == 200) {
        await getPackages();
        isLoading.value = false;
        isError.value = false;
        error.value = 'Package updated successfully';
        Future.delayed(const Duration(seconds: 3), () {
          error.value = "";
          isError.value = false;
        });
        if (pop == true) {
          profileController.getFullProfile();

          dashboardController.getDashboardData();

          Navigator.of(context).pop();
          Navigator.of(context).pop();
        }
        return true;
      }
      if (status == 400) {
        EasyLoading.dismiss();
        isLoading.value = false;
        return false;
      }
      if (status == 403) {
        isLoading.value = false;
        isError.value = true;
        error.value = 'You are not authorized to edit this package';
        return false;
      }

      //too many requests
      if (status == 429) {
        isLoading.value = false;
        isError.value = true;
        error.value = 'You Exceeded the limit of 4 packages on your account';
        return false;
      }
    } else {
      error.value =
          "Please ensure you fill in all mandatory details correctly and try again";
      isError.value = true;
    }
  }

  Future<LocationsModel> addLocation(LocationsModel location) async {
    LocationData locationData = LocationData();
    final response = await locationData.addLocation(location);
    return response;
  }

  onLocationUpdated(packageIndex, index) {
    LocationsModel location1 = LocationsModel(
      name: predictions.value.predictions[index].primaryText,
      googlePlaceId: predictions.value.predictions[index].placeId,
      address: predictions.value.predictions[index].fullText,
      locality: predictions.value.predictions[index].secondaryText
          .trim()
          .split(',')
          .first,
      areaLevel1: predictions.value.predictions[index].primaryText,
      areaLevel2: predictions.value.predictions[index].secondaryText,
      country: predictions.value.predictions[index].secondaryText
          .trim()
          .split(',')
          .last,
    );
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();

    addLocation(location1).then((value) {
      packages[packageIndex].location![0].address = value.address;
      // locations.add(value);
      locationIds.value = value.id!;
      locationSelected.value = true;
      location.value.address = value.address!;
      location.refresh();
      packages.refresh();
      Bookings()
          .updateLocation(value.id!, packages[packageIndex].bookingItem!.id!);
    });
  }

  onLocationSelected(context, index) {
    EasyLoading.show(status: 'Adding location');

    locationController.value.text = '';
    LocationsModel location1 = LocationsModel(
      name: predictions.value.predictions[index].primaryText,
      googlePlaceId: predictions.value.predictions[index].placeId,
      address: predictions.value.predictions[index].fullText,
      locality: predictions.value.predictions[index].secondaryText
          .trim()
          .split(',')
          .first,
      areaLevel1: predictions.value.predictions[index].primaryText,
      areaLevel2: predictions.value.predictions[index].secondaryText,
      country: predictions.value.predictions[index].secondaryText
          .trim()
          .split(',')
          .last,
    );
    predictions.value = const FindAutocompletePredictionsResponse([]);

    predictions.refresh();

    print(" predicitions:  ${predictions.value.predictions}");

    locationLoading.value = true;
    addLocation(location1).then((value) {
      location.value = Location(id: value.id, address: value.address);
      locationIds.value = value.id!;
      print(" predicitions:  ${locationIds.value}");

      EasyLoading.dismiss();
      locationSelected.value = true;
      locationLoading.value = false;
    });
  }

  deleteLocation(Location e) {
    predictions.value = const FindAutocompletePredictionsResponse([]);

    predictions.refresh();
    location.value = Location();
    locationIds.value = -1;
    locationSelected.value = false;
    location.refresh();
  }

  createPackage(context, {bool? pop = true}) async {
    if (selectedImagePath.value == "") {
      error.value = "Please select a cover image";
      isError.value = true;
    } else if (portfolioIds.isEmpty) {
      error.value = "Please attach portfolio images";
      isError.value = true;
    } else if (selectedCategory == null) {
      error.value = "Please select a category";
      isError.value = true;
    } else if (formKey.currentState!.validate()) {
      if (locationIds.value == -1) {
        error.value = "Please add a location";
        isError.value = true;
      } else {
        isError.value = false;
        error.value = "";
        durationController.value.text.isEmpty
            ? durationController.value.text = '60'
            : durationController.value.text;
        CreateBookingItem bookingItem = CreateBookingItem(
          portfolioImages: portfolioIds,
          name: titleController.value.text,
          description: descriptionController.value.text,
          locations: [locationIds.value],
          time: int.parse(durationController.value.text),
          catagoryId: selectedCategory!.value.id,
          coverImage: selectedImagePath.value,
          price: priceController.value.text,
          photos: photoController.value.text,
        );
        EasyLoading.show(status: 'Creating package');
        int status;
        if (kIsWeb) {
          Uint8List bytes = await file!.readAsBytes();
          status = await Bookings().createnewBookingItem(bookingItem, bytes);
        } else {
          status = await Bookings().createnewBookingItem(bookingItem, null);
        }

        EasyLoading.dismiss();

        if (status == 201) {
          getPackages();
          error.value = 'Package created successfully';
          isError.value = false;
          Future.delayed(const Duration(seconds: 3), () {
            error.value = "";
            isError.value = false;
          });
          if (pop == true) {
            profileController.getFullProfile();
            dashboardController.getDashboardData();
            Navigator.of(context).pop();
          }
          return true;
        }
        if (status == 400) {
          error.value = 'Try again later';
          isError.value = true;
          return false;
        }
        if (status == 403) {
          error.value = 'Unauthorized';
          isError.value = true;
          return false;
        }
        if (status == 500) {
          error.value = 'Server error';
          isError.value = true;
          return false;
        }
        //too many requests
        if (status == 429) {
          EasyLoading.showError(
              'You Exceeded the limit of 4 packages on your account');
          return false;
        }
      }
    } else {
      error.value =
          "Please ensure you fill in all mandatory details correctly and try again";
      isError.value = true;
    }
  }

  attachImagesFromGallery(
    context,
  ) async {
    bool? temp = kIsWeb ? true : await checkForPermissions(context);
    if (temp == true) {
      pickImages(
        //landscape
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      ).then((value) {
        if (value != null) {
          if (value.isNotEmpty) {
            int allowedNo = 20 - portfolioIds.length;
            if (value.length > allowedNo) {
              value = value.take(allowedNo).toList();
            }
            if (value.isNotEmpty) {
              EasyLoading.show(status: 'Uploading...');
              for (var i = 0; i < value.length; i++) {
                Bookings().addPackageImages(value[i]).then((value) => {
                      EasyLoading.dismiss(),
                      EasyLoading.showSuccess("Uploaded"),
                      imagesFromGallery.add(value),
                      localportfolioIds.add(value.id)
                    });
              }
            } else {
              showSnackBar(
                  "You can't attach more than 20 Images", false, context);
            }
          }
        }
      });
    }
  }
}
