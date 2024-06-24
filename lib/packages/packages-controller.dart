import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/locations.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/dashboard/dashboard-controller.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class PackagesController extends GetxController {
  RxBool locationSelected = false.obs;
  RxList<PackageModel> packages = <PackageModel>[].obs;
  // int? noOfPackage;
  RxBool isLoading = false.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
  //edit package
  DashboardController dashboardController = Get.find();
  ProfileController profileContreoller = Get.find();

  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final durationController = TextEditingController();

  final photoController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  RxBool locationLoading = false.obs;

  Rx<BookingCatagory>? selectedCategory;
  final formKey = GlobalKey<FormState>();
  late UpdateBookingItem bookingItemToBeUpdated;

  bool serviceEnabled = false;

  RxList<BookingCatagory> catagories = <BookingCatagory>[].obs;
  RxString selectedImagePath = "".obs;
  //check if the provided path is a url or a local path
  int longerThenExpected = 5;
  String currentLocation = '';
  RxList location = <Location>[].obs;
  RxList<LocationsModel> locations = <LocationsModel>[].obs;
  List<int> locationIds = [];

  Rx<FindAutocompletePredictionsResponse> predictions =
      const FindAutocompletePredictionsResponse([]).obs;
  ProfileController profileController = Get.put(ProfileController());

  @override
  void onInit() {
    // TODO: implement onInit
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
                  profileContreoller.getFullProfile(),
                  dashboardController.getDashboardData(),
                  Navigator.pop(context)
                }
            });
  }

  getLocations(index) {
    return location;
  }

  resetControllers() {
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();

    titleController.text = "";
    selectedCategory = null;
    priceController.text = "";
    selectedImagePath.value = "";
    durationController.text = "";
    photoController.text = "";
    descriptionController.text = "";
    error.value = "";
    isError.value = false;
    locationIds = [];
    locations.value = [];
  }

  initializeEditPackage(index) async {
    var localprice = packages[index].bookingItem?.price = double.parse(
            packages[index]
                .bookingItem!
                .price
                .toString()
                .replaceAll(RegExp('[^0-9.]'), ''))
        .toString();
    isLoading.value = true;

    titleController.text =
        '${packages[index].bookingItem?.name}'.capitalize ?? '';
    priceController.text = localprice ?? '';
    durationController.text =
        packages[index].bookingItem?.time.toString() ?? '';
    photoController.text = packages[index].bookingItem?.photos ?? '';
    descriptionController.text =
        '${packages[index].bookingItem?.description}'.capitalize ?? '';
    selectedImagePath.value = packages[index].bookingItem?.coverImage ?? "";
    await getAllCatagories();
    selectedCategory = catagories
        .where((element) => element.id == packages[index].catagory!.id)
        .first
        .obs;
    isLoading.value = false;
    bookingItemToBeUpdated = UpdateBookingItem(
      id: packages[index].bookingItem!.id ?? 0,
      catagoryId: packages[index].bookingItem!.catagoryId ?? 0,
      name: titleController.text,
      price: priceController.text,
      time: int.parse(durationController.text),
      photos: photoController.text,
      description: descriptionController.text,
      coverImage: selectedImagePath.value,
    );
  }

  getAllCatagories() async {
    catagories.value = await Bookings().getCatagories();
    catagories.refresh();
  }

  updatePackage(context, index) {
    if (formKey.currentState!.validate()) {
      EasyLoading.show(
        status: 'Updating Package...',
      );
      durationController.text.isEmpty
          ? durationController.text = '60'
          : durationController.text;
      bookingItemToBeUpdated = UpdateBookingItem(
        id: packages[index].bookingItem!.id ?? 0,
        name: titleController.text,
        description: descriptionController.text,
        time: int.parse(durationController.text),
        catagoryId: selectedCategory!.value.id,
        price: priceController.text,
        coverImage: selectedImagePath.value,
        photos: photoController.text,
      );
      Map bookingItem;
      bookingItem = bookingItemToBeUpdated.toMap();

      if (bookingItemToBeUpdated.coverImage!.startsWith('http')) {
        bookingItem.removeWhere((key, value) => key == 'cover_image');
      }
      EasyLoading.dismiss();

      Bookings().updateBookingItem(bookingItem).then((value) {
        if (value == 200) {
          PackagesController().getPackages().then((value) {
            isLoading.value = false;
            isError.value = false;
            error.value = 'Package updated';
            getPackages();
            profileContreoller.getFullProfile();
            dashboardController.getDashboardData();
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          });
        }
        if (value == 400) {
          EasyLoading.dismiss();
          isLoading.value = false;
        }
        if (value == 403) {
          isLoading.value = false;
          isError.value = true;
          error.value = 'You are not authorized to edit this package';
        }

        //too many requests
        if (value == 429) {
          isLoading.value = false;
          isError.value = true;
          error.value = 'You Exceeded the limit of 4 packages on your account';
        }
      });
    }
  }

  Future<LocationsModel> addLocation(LocationsModel location) async {
    LocationData locationData = LocationData();
    final response = await locationData.addLocation(location);
    return response;
  }

  onLocationUpdated(suggestion, index) {
    LocationsModel location1 = LocationsModel(
      name: suggestion.primaryText,
      googlePlaceId: suggestion.placeId,
      address: suggestion.fullText,
      locality: suggestion.secondaryText.trim().split(',').first,
      areaLevel1: suggestion.primaryText,
      areaLevel2: suggestion.secondaryText,
      country: suggestion.secondaryText.trim().split(',').last,
    );
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();

    addLocation(location1).then((value) {
      packages[index].location![0].address = value.address;
      location[0].address = value.address!;
      location.refresh();
      packages.refresh();
      Bookings().updateLocation(value.id!, packages[index].bookingItem!.id!);
    });
  }

  onLocationSelected(context, index) {
    EasyLoading.show(status: 'Adding location');

    locationController.text = '';
    LocationsModel location = LocationsModel(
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

    locationLoading.value = true;
    addLocation(location).then((value) {
      locationLoading.value = false;
      locations.add(value);
      locationIds.add(value.id!);
      EasyLoading.dismiss();
      isError.value = false;
      locationSelected.value = true;

      error.value = 'Location added successfully';
    });
  }

  deleteLocation(LocationsModel e) {
    locations.remove(e);
    locationIds.remove(e.id);
    locationSelected.value = false;
    location.refresh();
  }

  createPackage(context) {
    if (formKey.currentState!.validate()) {
      if (locationIds.isEmpty) {
        EasyLoading.showError('Please add a location');
        return;
      }
      //if there is no cover image
      if (selectedImagePath.value == "") {
        EasyLoading.showError('Please select a cover image');
        return;
      }
      durationController.text.isEmpty
          ? durationController.text = '60'
          : durationController.text;
      CreateBookingItem bookingItem = CreateBookingItem(
        name: titleController.text,
        description: descriptionController.text,
        locations: locationIds,
        time: int.parse(durationController.text),
        catagoryId: selectedCategory!.value.id,
        coverImage: selectedImagePath.value,
        price: priceController.text,
        photos: photoController.text,
      );
      EasyLoading.show(status: 'Creating package');
      Bookings().createnewBookingItem(bookingItem).then((value) {
        dashboardController.getDashboardData();

        getPackages();
        EasyLoading.dismiss();
        profileContreoller.getFullProfile();
        dashboardController.getDashboardData();
        if (value == 201) {
          EasyLoading.showSuccess('Package created successfully');
          Navigator.of(context).pop();
        }
        if (value == 400) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Something went wrong'),
            ),
          );
        }
        if (value == 403) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unauthorized'),
            ),
          );
        }
        if (value == 500) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Server error'),
            ),
          );
        }
        //too many requests
        if (value == 429) {
          EasyLoading.showError(
              'You Exceeded the limit of 4 packages on your account');
        }
      });
    }
  }
}
