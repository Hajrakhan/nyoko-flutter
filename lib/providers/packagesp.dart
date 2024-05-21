import 'package:flutter/foundation.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';

class PackageProvider with ChangeNotifier {
  List<PackageModel> _packages = [];
  int? noOfPackage;
  bool getIsLoading = false;
  String _currntCurrency = 'USD';
  get currentCurrency => _currntCurrency;
  get isloading => getIsLoading;
  setcurrentCurrency(String value) {
    _currntCurrency = value;
    notifyListeners();
  }

  //remove a package from the list
  void removePackage(PackageModel package) {
    packages.remove(package);
    notifyListeners();
  }

  List<PackageModel> get packages => _packages;
  set packages(List<PackageModel> value) {
    _packages = value;
  }

  //on create
  PackageProvider() {
    LocalStorage storage = LocalStorage('nyoko');
    if (storage.getItem('currency') != null) {
      _currntCurrency = storage.getItem('currency');
    }
  }

  Future<void> getPackages() async {
    getIsLoading = true;
    packages = await Bookings().getMyPackages();
    getIsLoading = false;
    notifyListeners();
  }

  Future<void> getPackageCount() async {
    getIsLoading = true;
    noOfPackage = await Bookings().getMyPackagesCount();
    getIsLoading = false;
    notifyListeners();
  }

  //get all catagories
  Future<List<BookingCatagory>> getAllCatagories() async {
    var response = await Bookings().getCatagories();
    return response;
  }

  //get catagory by id
  Future<BookingCatagory> getCatagoryById(int id) async {
    var response = await Bookings().getByCatagoryId(id);
    return response;
  }

  //Create a package
  Future<int> createBookingItem(CreateBookingItem package) async {
    var response = await Bookings().createnewBookingItem(package);
    await getPackages();
    return response;
  }

  //update a package
  Future<int> updateBookingItem(Map package) async {
    //if cover image is a url set it to null
    // if (package.coverImage.startsWith('http') ?? false) {
    // package.coverImage = '';
    // }
    var response = await Bookings().updateBookingItem(package);
    return response;
  }

  //delete a package
  Future<Set<Set<void>>> deleteBookingItem(int id) async {
    var response = await Bookings().deleteBookingItem(id).then((value) => {
          if (value == 200)
            {
              packages.removeWhere((element) => element.bookingItem?.id == id),
              notifyListeners()
            }
        });

    return response;
  }

  //update bookingitem location
  Future<int> updateBookingItemLocation(
      int locationId, int bookingItemId) async {
    return await Bookings().updateLocation(locationId, bookingItemId);
  }
}
