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

  Future<void> getPackageCount() async {
    getIsLoading = true;
    noOfPackage = await Bookings().getMyPackagesCount();
    getIsLoading = false;
    notifyListeners();
  }

  //get all catagories

  //get catagory by id
  Future<BookingCatagory> getCatagoryById(int id) async {
    var response = await Bookings().getByCatagoryId(id);
    return response;
  }

  //delete a package

  //update bookingitem location
  Future<int> updateBookingItemLocation(
      int locationId, int bookingItemId) async {
    return await Bookings().updateLocation(locationId, bookingItemId);
  }
}
