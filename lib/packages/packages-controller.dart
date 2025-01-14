import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/locations.dart';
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
  RxInt currentIndex = 0.obs;

  Rx<PackageModel> selectedPackage = PackageModel().obs;
  RxList<PackageModel> packages = <PackageModel>[].obs;
  RxBool isLoading = false.obs;
  Rx<String> error = ''.obs;
  Rx<bool> isError = false.obs;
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
  RxList<PortfolioModel> imagesFromGallery = <PortfolioModel>[].obs;

  Rx<FindAutocompletePredictionsResponse> predictions =
      const FindAutocompletePredictionsResponse([]).obs;
  ProfileController profileController = Get.put(ProfileController());
  PortfolioController portfolioController = Get.find();
  @override
  void onInit() {
    getPackages();
    profileController.getMyCurrency();
    getAllCatagories();
    super.onInit();
  }

  List<PortfolioModel> getAllImages() {
    PortfolioModel portfolioModel = PortfolioModel(
        id: null,
        user: null,
        file: selectedPackage.value.bookingItem!.coverImage!);

    return [
      portfolioModel,
      ...selectedPackage.value.bookingItem!.portfolioImages!
    ];
  }

  Future<void> getPackages() async {
    isLoading.value = true;
    packages.value = await Bookings().getMyPackages();
    isLoading.value = false;
  }

  getPackageById(int packageId) async {
    isLoading.value = true;
    PackageModel? package = await Bookings().getPackageById(packageId);
    print(package);
    if (package != null) {
      selectedPackage.value = package;
      isLoading.value = false;
    }
  }

  deletePackage(id, context) async {
    Bookings().deleteBookingItem(id).then((value) => {
          if (value == 200)
            {
              packages.refresh(),
              Navigator.pop(context),
            }
        });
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
    localportfolioIds.value = [];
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

  initializeEditPackage() async {
    imagesFromGallery.value = [];
    for (var element in selectedPackage.value.bookingItem!.portfolioImages!) {
      if (portfolioController.portfolio.any((e) => e.id == element.id)) {
      } else {
        imagesFromGallery.add(element);
      }

      portfolioIds.add(element.id);
    }

    isLoading.value = true;

    var localprice = selectedPackage.value.bookingItem?.price = selectedPackage
        .value.bookingItem!.price
        .toString()
        .replaceAll(RegExp('[^0-9.]'), '')
        .toString();
    predictions.value = const FindAutocompletePredictionsResponse([]);
    predictions.refresh();
    titleController.value.text =
        '${selectedPackage.value.bookingItem?.name}'.capitalize ?? '';
    priceController.value.text = localprice ?? '';
    durationController.value.text =
        selectedPackage.value.bookingItem?.time.toString() ?? '';
    photoController.value.text =
        selectedPackage.value.bookingItem?.photos ?? '';
    descriptionController.value.text =
        '${selectedPackage.value.bookingItem?.description}'.capitalize ?? '';
    selectedImagePath.value =
        selectedPackage.value.bookingItem?.coverImage ?? "";
    localportfolioIds.value = [...portfolioIds];

    await getAllCatagories();
    selectedCategory = catagories
        .where((element) =>
            element.id == selectedPackage.value.bookingItem!.catagory!.id)
        .first
        .obs;
    location.value = Location(
        id: selectedPackage.value.location![0].id,
        address: selectedPackage.value.location![0].address);

    locationIds.value = selectedPackage.value.location![0].id!;
    isLoading.value = false;
    bookingItemToBeUpdated = UpdateBookingItem(
      portfolioImages: portfolioIds.value,
      id: selectedPackage.value.bookingItem!.id ?? 0,
      catagoryId: selectedPackage.value.bookingItem!.catagoryId ?? 0,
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

  updatePackage(context, {bool pop = true}) async {
    try {
      if (selectedImagePath.value == "") {
        throw Exception("Please select a cover image.");
      } else if (portfolioIds.isEmpty) {
        throw Exception("Please attach portfolio images.");
      } else if (selectedCategory == null) {
        throw Exception("Please select a category.");
      } else if (locationIds.value == -1) {
        throw Exception("Please add a location.");
      } else if (!formKey.currentState!.validate()) {
        throw Exception(
            "Please ensure you fill in all mandatory details correctly and try again.");
      } else {
        error.value = "";
        isError.value = false;
        EasyLoading.show(
          status: 'Updating package',
        );
        durationController.value.text.isEmpty
            ? durationController.value.text = '60'
            : durationController.value.text;
        bookingItemToBeUpdated = UpdateBookingItem(
          portfolioImages: portfolioIds,
          id: selectedPackage.value.bookingItem!.id ?? 0,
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

        if (status == 200) {
          await getPackages();
          isLoading.value = false;
          isError.value = false;
          error.value = 'Package updated successfully';
          Future.delayed(const Duration(seconds: 3), () {
            error.value = "";
            isError.value = false;
          });
          Navigator.of(context).pop();

          if (pop == true) {
            profileController.getFullProfile();
            EasyLoading.dismiss();
            Navigator.of(context).pop();
          }
          return true;
        }
      }
    } catch (e) {
      // Handle errors gracefully
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
      debugPrint("Error in editing: $errorMessage");
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<LocationsModel> addLocation(LocationsModel location) async {
    LocationData locationData = LocationData();
    final response = await locationData.addLocation(location);
    return response;
  }

  onLocationUpdated(index) {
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
      selectedPackage.value.location![0].address = value.address;
      // locations.add(value);
      locationIds.value = value.id!;
      locationSelected.value = true;
      location.value.address = value.address!;
      location.refresh();
      packages.refresh();
      Bookings()
          .updateLocation(value.id!, selectedPackage.value.bookingItem!.id!);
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
    try {
      // Input validation
      if (selectedImagePath.value == "") {
        throw Exception("Please select a cover image.");
      } else if (portfolioIds.isEmpty) {
        throw Exception("Please attach portfolio images.");
      } else if (portfolioIds.length < 4) {
        throw Exception("Please attach at least 4 portfolio images");
      } else if (selectedCategory == null) {
        throw Exception("Please select a category.");
      } else if (locationIds.value == -1) {
        throw Exception("Please add a location.");
      } else if (!formKey.currentState!.validate()) {
        throw Exception(
            "Please ensure you fill in all mandatory details correctly and try again.");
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
            EasyLoading.dismiss();
            Navigator.of(context).pop();
          }
          EasyLoading.dismiss();

          return true;
        }
      }
    } catch (e) {
      // Handle errors gracefully
      EasyLoading.dismiss();
      String errorMessage = parseError(e);
      error.value = errorMessage;
      isError.value = true;
      debugPrint("Error in createPackage: $errorMessage");
    } finally {
      EasyLoading.dismiss();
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
            int allowedNo = 30 - localportfolioIds.length;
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
            }
          }
        }
      });
    }
  }

  List<PortfolioModel> getPortfolioImages(index) {
    return packages[index].bookingItem!.portfolioImages!;
  }

  String name(index) => packages[index].bookingItem!.name!;
  //  image(index) => packages[index].bookingItem!.photographerId!;
  // String name(index) => packages[index].bookingItem!.name!;
  // String name(index) => packages[index].bookingItem!.name!;
  // String name(index) => packages[index].bookingItem!.name!;
}
