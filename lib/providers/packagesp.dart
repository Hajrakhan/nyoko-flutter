import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/packages.dart';

class PackageProvider with ChangeNotifier {
  List<PackageModel> _packages = [];
  bool getIsLoading = false;
  List<PackageModel> get packages => _packages;
  get isloading => getIsLoading;
  set packages(List<PackageModel> value) {
    _packages = value;
    notifyListeners();
  }

  Future<void> getPackages() async {
    getIsLoading = true;
    packages = await Bookings().getMyPackages();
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
    return response;
  }

  //update a package
  Future<int> updateBookingItem(UpdateBookingItem package) async {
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
}
