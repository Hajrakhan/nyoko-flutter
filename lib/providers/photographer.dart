import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/user.dart';

class PhotographerProfilrProvider with ChangeNotifier {
  Future<UserModel> getPhotographerProfile(int id) async {
    var data = await UserData().getUserData(id);
    data = UserModel.fromJson(data);
    return data;
  }

  Future<List<PortfolioModel>> getPhotographerPortfolio(int id) async {
    var data = await UserData().getUserPortfolio(id);
    data = json.decode(data);
    final List<PortfolioModel> portfolio = [];
    for (var i = 0; i < data.length; i++) {
      portfolio.add(PortfolioModel.fromMap(data[i]));
    }
    return portfolio;
  }

  Future<List<BookingItem>> getPhotographerPackages(int id) async {
    var data = await Bookings().getBookingItems(id);
    return data;
  }
}
