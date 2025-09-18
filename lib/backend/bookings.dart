import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/functions/api.dart';
import 'package:nyoko/Utils/functions/parse_error.dart';
import 'package:nyoko/backend/dispute.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/quote.dart';
import 'package:nyoko/splash/auth_controller.dart';

import 'package:nyoko/Utils/functions/facebook_pixel.dart'
    if (dart.library.io) 'package:nyoko/Utils/functions/facebook-pixel-app.dart'
    as facebookPixel;

class Bookings {
  //call the getBookings api on init

  //get all bookings
  Future<List<BookingModel>> getBookings() async {
    try {
      final response = await ApiWrapper.get('/booking/', isauthenticated: true);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        List<BookingModel> bookings = [];
        for (var i = 0; i < data.length; i++) {
          BookingModel booking = BookingModel.fromMap(data[i]);
          bookings.add(booking);
        }
        return bookings;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  //get all bookings
  Future<BookingModel?> getBookingById(id) async {
    try {
      final response =
          await ApiWrapper.get('/booking/booking/$id/', isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        BookingModel booking = BookingModel.fromMap(data);

        return booking;
      } else {
        return null;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<String> sendProposal(Map proposal) async {
    try {
      if (kIsWeb) {
        facebookPixel.addToCart();
      }
      final response = await ApiWrapper.post('/booking/proposal/',
          body: proposal, isauthenticated: true);
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 201) {
        return "success";
      } else if (decodedJson.containsKey('message')) {
        return decodedJson["message"];
      } else {
        return "Try again later";
      }
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }

  //book a package
  Future<String> bookPackage(
    BookingModel booking,
  ) async {
    try {
      if (kIsWeb) {
        facebookPixel.addToCart();
      }
      final response = await ApiWrapper.post('/booking/',
          body: booking.toMap(), isauthenticated: true);
      var decodedJson = json.decode(response.body);

      if (response.statusCode == 201) {
        if (kIsWeb) {
          facebookPixel.lead();
        }
        return "success";
      } else if (decodedJson.containsKey('message')) {
        return decodedJson["message"];
      } else {
        return "Try again later";
      }
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }

  Future<int> revisePackage(Map booking) async {
    try {
      print(booking);

      final response = await ApiWrapper.put('/booking/',
          body: booking, isauthenticated: true);
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<int> requestARevision(message) async {
    try {
      final response = await ApiWrapper.post('/chat/message/',
          body: message, isauthenticated: true);
      if (response.statusCode == 201) {
        return response.statusCode;
      } else {
        return response.statusCode;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<int> updateRevisionStatus(messageId, status) async {
    try {
      final response = await ApiWrapper.post('/chat/revision/',
          body: {"message_id": messageId, "status": status},
          isauthenticated: true);
      if (response.statusCode == 201) {
        return response.statusCode;
      } else {
        return response.statusCode;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //book a package
  Future<int> startaDispute({int? id, String? reason}) async {
    try {
      final response = await ApiWrapper.post('/booking/dispute/',
          body: {
            "booking": id, //booking id
            "reason": reason
          },
          isauthenticated: true);
      return response.statusCode;
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }

  getDisputeDetails(bookingId) async {
    try {
      final response = await ApiWrapper.get(
          '/booking/dispute/?booking_id=$bookingId',
          isauthenticated: true);
      final data = json.decode(utf8.decode(response.bodyBytes)) as List;

      List<BookingDsipute> bookingDsipute =
          data.map((json) => BookingDsipute.fromJson(json)).toList();

      return bookingDsipute;
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }

  Future<BookingCatagory> getByCatagoryId(int id) async {
    try {
      final response = await ApiWrapper.get('/booking/catagory/?id=$id',
          isauthenticated: false);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return BookingCatagory.fromMap(data[0]);
      } else {
        return BookingCatagory.fromMap({});
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //get all catagories
  Future<List<BookingCatagory>> getCatagories() async {
    // Make a get request to the booking/catagory endpoint
    try {
      final response = await ApiWrapper.get('/booking/catagory/availability/',
          isauthenticated: true);
      if (response.statusCode == 200) {
        // If the request is successful, decode the response body
        final data1 = json.decode(utf8.decode(response.bodyBytes));
        final data = data1["available_categories"];
        final List<BookingCatagory> catagories = [];
        // Loop over the response data
        for (var i = 0; i < data.length; i++) {
          // Create a new booking catagory from the data
          catagories.add(BookingCatagory.fromMap(data[i]));
        }
        // Return the list of catagories
        return catagories;
      } else {
        // If the request is unsuccessful, return an empty list
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<BookingCatagory>> getFilteredCatagories() async {
    // Make a get request to the booking/catagory endpoint
    try {
      final response =
          await ApiWrapper.get('/search/categories', isauthenticated: false);
      if (response.statusCode == 200) {
        // If the request is successful, decode the response body
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        final List<BookingCatagory> catagories = [];
        // Loop over the response data
        for (var i = 0; i < data.length; i++) {
          // Create a new booking catagory from the data
          catagories.add(BookingCatagory.fromMap(data[i]));
        }
        // Return the list of catagories
        return catagories;
      } else {
        // If the request is unsuccessful, return an empty list
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  //get a package by login user
  Future<List<PackageModel>> getMyPackages() async {
    //call the api to get the packages
    try {
      final response =
          await ApiWrapper.get('/booking/bookingItem/', isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<PackageModel> packages = [];
        for (var i = 0; i < data.length; i++) {
          packages.add(PackageModel.fromMap(data[i]));
        }

        return packages;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<PackageModel?> getPackageById(id) async {
    try {
      bool isloggedIn = Get.find<AuthController>().isLoggedIn.value;
      final response = await ApiWrapper.get('/booking/bookingItem/$id/',
          isauthenticated: isloggedIn);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        final map = {
          "booking_item": data["booking_item"][0],
          "location": data["location"]
        };
        PackageModel packages = PackageModel.fromMap(map);

        return packages;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<int> getMyPackagesCount() async {
    //call the api to get the packages
    try {
      final response =
          await ApiWrapper.get('/booking/bookingItem/', isauthenticated: true);
      //check if the response was successfull
      if (response.statusCode == 200) {
        //decode the response data
        final data = json.decode(utf8.decode(response.bodyBytes));
        //create a list of packages
        final List<PackageModel> packages = [];
        //loop through the data
        for (var i = 0; i < data.length; i++) {
          //add catagory to the package
          packages.add(PackageModel.fromMap(data[i]));
        }
        //return the packages
        return packages.length;
      } else {
        //return an empty list
        return 0;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  // // This is the endpoint that returns the package details
  // // it takes the package id as a parameter
  // Future<BookingItem?> getPackage(int id) async {
  //   // Make a GET request to the endpoint
  //   final response = await ApiWrapper.get('/booking/bookingItem/$id/',
  //       isauthenticated: false);
  //   // Check that the response is OK
  //   if (response.statusCode == 200) {
  //     // Decode the JSON data
  //     final data = json.decode(utf8.decode(response.bodyBytes));
  //     debugPrint(data.toString());
  //     // Return the response as a Package object
  //     return BookingItem.fromMap(data['booking']);
  //   } else {
  //     return null;
  //   }
  // }

  //get packages by photographer id
  Future<List<BookingItem>> getBookingItems(int id) async {
    // 1. Use the ApiWrapper.get method to get the list of booking items from the API.
    try {
      final response = await ApiWrapper.get(
          '/booking/bookingItem/photographer/$id/',
          isauthenticated: true);
      // 2. If the response is successful, decode the JSON data and store it in a variable.
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<BookingItem> packages = [];
        for (var i = 0; i < data.length; i++) {
          packages.add(BookingItem.fromMap(data[i]));
        }
        // 5. Return the list of booking items.

        return packages;
      } else {
        return [];
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  // delete a package
  Future<int> deleteBookingItem(int id) async {
    // Make the API call to delete the item
    try {
      final response = await ApiWrapper.delete('/booking/bookingItem/?id=$id',
          isauthenticated: true);
      // Decode the response body to a string
      debugPrint(utf8.decode(response.bodyBytes));
      // Return the status code
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  //update a package
  // Update booking item by id
  Future<int> updateBookingItem(
    Map bookingItem,
    Uint8List? bytes,
  ) async {
    try {
      final response;
      if (kIsWeb) {
        if (bytes == null) {
          response = await ApiWrapper.updatePackageWithWeb(
              '/booking/bookingItem/', null,
              body: bookingItem, isauthenticated: true);
        } else {
          response = await ApiWrapper.updatePackageWithWeb(
              '/booking/bookingItem/', bytes!,
              body: bookingItem, isauthenticated: true);
        }
      } else {
        response = await ApiWrapper.updatePackageWithMultipart(
            '/booking/bookingItem/',
            body: bookingItem,
            isauthenticated: true);
      }

      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        String responseBody = await response.stream.bytesToString();
        Map<String, dynamic> map = json.decode(responseBody);
        if (map.containsKey('error')) {
          throw Exception(map['error']); // Server-specific error message
        }
        if (map.containsKey('message')) {
          throw Exception(map['message']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while creating the package. Please check your details and try again.");
        }
      }
    } catch (e) {
      debugPrint("Error in createnewBookingItem: $e");

      rethrow;
    }
  }

  Future<PortfolioImage> addPackageImages(XFile file) async {
    try {
      Uint8List imageBytes = await file.readAsBytes();
      final response = await ApiWrapper.uploadImageByUint8(
          '/files/upload-file/',
          isauthenticated: true,
          imagesBytes: imageBytes!,
          body: {"type": "package"},
          fieldName: 'file',
          imageName: 'image_${DateTime.now().millisecondsSinceEpoch}.png');
      // response.stream.transform(utf8.decoder).listen((value) {});
      String m = await response.stream.bytesToString();
      final message = PortfolioImage.fromJson(m);
      return message;
    } catch (e, s) {
      throw Exception(e);
    }
  }

  Future<int> createnewBookingItem(
    CreateBookingItem bookingItem,
    Uint8List? bytes,
  ) async {
    try {
      final response;
      if (kIsWeb) {
        response = await ApiWrapper.createPackageWithWeb(
          '/booking/bookingItem/',
          bytes!,
          body: bookingItem.toMap(),
          isauthenticated: true,
        );
      } else {
        response = await ApiWrapper.createPackageWithMultipart(
          '/booking/bookingItem/',
          body: bookingItem.toMap(),
          isauthenticated: true,
        );
      }

      if (response.statusCode == 201) {
        return response.statusCode;
      } else {
        String responseBody = await response.stream.bytesToString();
        Map<String, dynamic> map = json.decode(responseBody);
        if (map.containsKey('message')) {
          throw Exception(map['message']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while creating the package. Please check your details and try again.");
        }
      }
    } catch (e) {
      debugPrint("Error in createnewBookingItem: $e");

      rethrow;
    }
  }

  //update status /booking/update/status/
  Future<int> updateStatus(int id, String status) async {
    try {
      final response = await ApiWrapper.put('/booking/update/status/',
          body: {'id': id, 'status': status}, isauthenticated: true);
      debugPrint(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        String responseBody = response.body;
        Map<String, dynamic> map = json.decode(responseBody);
        if (map.containsKey('message')) {
          throw Exception(map['message']);
        } else if (map.containsKey('error')) {
          throw Exception(map['error']);
        } else {
          throw Exception(
              "An error occurred while updating the booking. Please try again later.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<int> attachALink(int bookingId, String link) async {
    try {
      final response = await ApiWrapper.post('/files/external-link/',
          body: {'booking_id': bookingId, 'link': link}, isauthenticated: true);
      debugPrint(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        Map<String, dynamic> map = json.decode(response.body);
        if (map.containsKey('message')) {
          throw Exception(map['message']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while adding the link. Please check your link and try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<int> attachADriveLink(String link, context) async {
    try {
      final response = await ApiWrapper.post('/files/deliverable/add/',
          body: {'link': link}, isauthenticated: true);
      debugPrint(utf8.decode(response.bodyBytes));
      if (response.statusCode == 201) {
        showSnackBar("Link Attached", true, context);
        return response.statusCode;
      } else {
        Map<String, dynamic> map = json.decode(response.body);
        if (map.containsKey('message')) {
          throw Exception(map['message']); // Server-specific error message
        } else {
          throw Exception(
              "An error occurred while adding the link. Please check your link and try again.");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DateTime>> getAvailability(int id, String date) async {
    try {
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
    } catch (e) {
      throw Exception(e);
    }
  }

  ///bookingItem/location/update/
  ///update the location of a booking item
  /// takes location_id and booking_item_id
  /// return status code

  Future<int> updateLocation(int locationId, int bookingItemId) async {
    try {
      final response = await ApiWrapper.put(
          '/booking/bookingItem/location/update/',
          body: {'location_id': locationId, 'booking_item_id': bookingItemId},
          isauthenticated: true);
      debugPrint(utf8.decode(response.bodyBytes));
      return response.statusCode;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<Map<String, int>> getTotalPrice(
      {required String startDate,
      required String endDate,
      required int packageId}) async {
    try {
      if (packageId == 0) {
        return {'total': 0, 'calculated': 0, 'difference': 0};
      }
      final response = await ApiWrapper.get(
          '/booking/total/?start_date=$startDate&end_date=$endDate&package_id=$packageId',
          isauthenticated: true);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return {
          'total': data['total'],
          'calculated': data['calculated'],
          'difference': data['difference']
        };
      } else {
        return {
          'total': 0,
          'calculated': 0,
          'difference': 0,
        };
      }
    } catch (e) {
      throw Exception(e);
    }
  }
}
