import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/Utils/api.dart';

class Bookings {
  //get all bookings
  Future<List<BookingModel>> getBookings() async {
    final response = await ApiWrapper.get('/booking/', isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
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

  //book a package
  Future<int> bookPackage(BookingModel booking) async {
    final response = await ApiWrapper.post('/booking/',
        body: booking.toMap(), isauthenticated: true);
    debugPrint(utf8.decode(response.bodyBytes));
    return response.statusCode;
  }

  //get catagory by id ?id=1
  Future<BookingCatagory> getByCatagoryId(int id) async {
    final response = await ApiWrapper.get('/booking/catagory/?id=$id',
        isauthenticated: false);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return BookingCatagory.fromMap(data[0]);
    } else {
      return BookingCatagory.fromMap({});
    }
  }

  //get all catagories
  Future<List<BookingCatagory>> getCatagories() async {
    final response =
        await ApiWrapper.get('/booking/catagory/', isauthenticated: false);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<BookingCatagory> catagories = [];
      for (var i = 0; i < data.length; i++) {
        catagories.add(BookingCatagory.fromMap(data[i]));
      }
      return catagories;
    } else {
      return [];
    }
  }

  //get a package by login user
  Future<List<PackageModel>> getMyPackages() async {
    final response =
        await ApiWrapper.get('/booking/bookingItem/', isauthenticated: true);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<PackageModel> packages = [];
      for (var i = 0; i < data.length; i++) {
        //add catagory to the package
        data[i]['catagory'] =
            await getByCatagoryId(data[i]['booking_item']['catagory_id']);
        packages.add(PackageModel.fromMap(data[i]));
      }
      return packages;
    } else {
      return [];
    }
  }

  Future<BookingItem?> getPackage(int id) async {
    final response = await ApiWrapper.get('/booking/bookingItem/$id/',
        isauthenticated: false);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      debugPrint(data.toString());
      return BookingItem.fromMap(data['booking']);
    } else {
      return null;
    }
  }

  //get packages by photographer id
  Future<List<BookingItem>> getBookingItems(int id) async {
    final response = await ApiWrapper.get(
        '/booking/bookingItem/photographer/$id/',
        isauthenticated: false);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<BookingItem> packages = [];
      for (var i = 0; i < data.length; i++) {
        packages.add(BookingItem.fromMap(data[i]));
      }
      return packages;
    } else {
      return [];
    }
  }

  // delete a package
  Future<int> deleteBookingItem(int id) async {
    final response = await ApiWrapper.post('/booking/bookingItem/?id=$id',
        isauthenticated: true);
    debugPrint(utf8.decode(response.bodyBytes));
    return response.statusCode;
  }

  //create a booking item
  Future<int> createnewBookingItem(CreateBookingItem bookingItem) async {
    final response = await ApiWrapper.createPackageWithMultipart(
        '/booking/bookingItem/',
        body: bookingItem.toMap(),
        isauthenticated: true);
    response.stream.transform(utf8.decoder).listen((value) {});
    return response.statusCode;
  }

  //update status /booking/update/status/
  Future<int> updateStatus(int id, String status) async {
    final response = await ApiWrapper.put('/booking/update/status/',
        body: {'id': id, 'status': status}, isauthenticated: true);
    return response.statusCode;
  }

  ///booking/availability/2/2023-03-14
  ///get availability of a photographer
  ///booking/availability/{photographer_id}/{date}
  ///date format yyyy-mm-dd
  ///return a list of time

  Future<List<DateTime>> getAvailability(int id, String date) async {
    final response = await ApiWrapper.get('/booking/availability/$id/$date/',
        isauthenticated: false);
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final List<DateTime> times = [];
      for (var i = 0; i < data.length; i++) {
        times.add(DateTime.parse(data[i]));
      }
      return times;
    } else {
      return [];
    }
  }
}
