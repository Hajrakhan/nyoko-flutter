import 'dart:convert';

import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/utils/api.dart';

class Bookings {
  //get all bookings
  Future<List<BookingModel>> getBookings() async {
    final response = await ApiWrapper.get('/booking/', isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<BookingModel> bookings = [];
      for (var i = 0; i < data.length; i++) {
        //replace the bookingStatus with the status from the booking
        data[i]['booking']['bookingStatus'] =
            BookingStatus.fromMap(data[i]['status']);
        data[i]['booking']['user'] = UserModel.fromJson(
            await UserData().getUserData(data[i]['booking']['user']));
        data[i]['booking']['photographer'] =
            UserData().getUserData(data[i]['booking']['photographer']);
        data[i]['booking']['photographer'] =
            UserModel.fromJson(await data[i]['booking']['photographer']);
        bookings.add(BookingModel.fromMap(data[i]['booking']));
      }

      return bookings;
    } else {
      return [];
    }
  }
}
