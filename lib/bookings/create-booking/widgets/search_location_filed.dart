import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/functions/autocompletetextfieldplaces.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/bookings/create-booking/controller/create-booking-controller.dart';
import 'package:http/http.dart' as http;
import 'package:nyoko/models/prediction.dart';
import 'package:shimmer/shimmer.dart';

autoCompleteTextFieldWeb(bool isMapDragged, {bool isWeb = false}) {
  CreateBookingController createBookingController = Get.find();
  final TextEditingController _typeAheadController = TextEditingController();

  return GooglePlaceAutoCompleteTextField(
    textEditingController: createBookingController.searchController,
    googleAPIKey: "AIzaSyBPeksKlYPwV5r7Xp84EifVReCnqvG6VAE", showError: false,

    inputDecoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      fillColor: ColorConsts.kInputFieldColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
      hintText: createBookingController.searchController.text == ""
          ? 'Search Location'
          : createBookingController.searchController.text,
      hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
      prefixIcon: const Icon(
        Icons.search,
        color: ColorConsts.kHeadingsAndLogosColor,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
        borderSide: const BorderSide(
          color: ColorConsts.kInputFieldColor,
        ),
      ),
    ),
    boxDecoration: BoxDecoration(
      // color: ColorConsts.kCardsColor,
      border: Border.all(
          color: isWeb ? ColorConsts.popupColor : ColorConsts.kBackgroundColor),
    ),
    debounceTime: 500, // default 600 ms,
    isLatLngRequired: true, // if you required coordinates from place detail
    getPlaceDetailWithLatLng: (Prediction prediction) async {
      isMapDragged = false;
      createBookingController.mapController?.animateCamera(
          CameraUpdate.newCameraPosition(CameraPosition(
              target: LatLng(
                  double.parse(prediction.lat!), double.parse(prediction.lng!)),
              zoom: 17)));

      FocusManager.instance.primaryFocus?.unfocus();

      createBookingController.searchController.text = prediction.description!;
    }, // this callback is called when isLatLngRzequired is true

    //if user searched the location then it would take that location, if he drags it, it would detect location from the map.
    itemClick: (Prediction prediction) {
      isMapDragged = false;
      createBookingController.searchController.text = prediction.description!;
      FocusManager.instance.primaryFocus?.unfocus();
      createBookingController.searchController.selection =
          TextSelection.fromPosition(
              TextPosition(offset: prediction.description!.length));
    },
    // if we want to make custom list item builder
    itemBuilder: (context, index, Prediction prediction) {
      return Container(
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor.withOpacity(0.8),
          ),
          padding: const EdgeInsets.all(0),
          child: ListTile(
            contentPadding: EdgeInsets.all(0),
            leading: const Icon(
              Icons.location_on_outlined,
              color: ColorConsts.kCancelButtonColor,
            ),
            title: Text(
              prediction.description!,
              style: const TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontFamily: kFontFamily,
                letterSpacing: 1,
              ),
            ),
          ));
    },
    // want to show close icon
    isCrossBtnShown: false,
  );
}
