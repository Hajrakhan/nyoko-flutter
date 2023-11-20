import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:shimmer/shimmer.dart';

Widget searchBar(
  BuildContext context, {
  required TextEditingController controller,
  required String hintText,
  required Function(String value) inSubmit,
}) {
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      // ignore: prefer_const_constructors
      Future.value(FindAutocompletePredictionsResponse([]));
  return TypeAheadField(
    suggestionsCallback: (pattern) async {
      predictions = places.findAutocompletePredictions(pattern);
      return (await predictions).predictions;
    },
    key: const Key('Search'),
    minCharsForSuggestions: 3,
    debounceDuration: const Duration(milliseconds: 500),
    textFieldConfiguration: TextFieldConfiguration(
      decoration: InputDecoration(
        fillColor: ColorConsts.kInputFieldColor,
        filled: true,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          borderSide: const BorderSide(
            color: ColorConsts.kInputFieldColor,
          ),
        ),
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: kFontFamily,
          letterSpacing: 1,
          color: ColorConsts.kHeadingsAndLogosColor,
          height: 1.2,
        ),
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(
            Icons.search,
            color: ColorConsts.kHeadingsAndLogosColor,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          borderSide: const BorderSide(
            color: ColorConsts.kInputFieldColor,
          ),
        ),
      ),
    ),
    suggestionsBoxDecoration: SuggestionsBoxDecoration(
      borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
      color: ColorConsts.kCardsColor,
    ),
    onSuggestionSelected: (suggestion) {
      controller.text = suggestion.fullText;
      inSubmit(suggestion.fullText);
    },
    loadingBuilder: (context) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          color: ColorConsts.kCardsColor,
          border: Border.all(color: ColorConsts.kCardsColor),
        ),
        child: Shimmer.fromColors(
          baseColor: ColorConsts.kBodyTextColor,
          highlightColor: ColorConsts.kHeadingsAndLogosColor,
          child: const ListTile(
            leading: Icon(
              Icons.location_on_outlined,
              color: ColorConsts.kCancelButtonColor,
            ),
            title: Text(
              'searching...',
              style: TextStyle(
                color: ColorConsts.kBodyTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontFamily: kFontFamily,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      );
    },
    itemBuilder: (context, suggestion) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius),
          color: ColorConsts.kCardsColor.withOpacity(0.5),
          border: Border.all(color: ColorConsts.kCardsColor),
        ),
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(vertical: 3),
        child: ListTile(
          leading: const Icon(
            Icons.location_on_outlined,
            color: ColorConsts.kCancelButtonColor,
          ),
          title: Text(
            suggestion.fullText,
            style: const TextStyle(
              color: ColorConsts.kBodyTextColor,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              fontFamily: kFontFamily,
              letterSpacing: 1,
            ),
          ),
        ),
      );
    },
  );
}
