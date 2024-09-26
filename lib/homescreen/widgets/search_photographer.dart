import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/text_consts/loading_message.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:shimmer/shimmer.dart';

class SearchPhotographer extends StatelessWidget {
  SearchPhotographer({required this.isWeb});
  bool isWeb;
  final TextEditingController _typeAheadController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    HomeController exploreController = Get.find();

    return TypeAheadField(
      suggestionsCallback: (pattern) async {
        print(pattern);
        return await exploreController.getPhotographerByUsername(pattern);
      },
      key: const Key('Search'),
      minCharsForSuggestions: 3,
      debounceDuration: const Duration(milliseconds: 500),
      textFieldConfiguration: TextFieldConfiguration(
        controller: _typeAheadController,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          fillColor: ColorConsts.kInputFieldColor,
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            borderSide: const BorderSide(
              color: ColorConsts.kInputFieldColor,
            ),
          ),
          hintText: AppString.searchPhotographer,
          hintStyle: AppStyles.smallBodySemiBold(ColorConsts.kBodyTextColor),
          prefixIcon: const Icon(
            Icons.search,
            color: ColorConsts.kHeadingsAndLogosColor,
          ),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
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
      loadingBuilder: (context) {
        return Center(
          child: SizedBox(
            height: 100,
            width: 100,
            child: Shimmer.fromColors(
              baseColor: ColorConsts.kHeadingsAndLogosColor,
              highlightColor: ColorConsts.kCardsColor,
              child: Center(
                child: Text(LoadingMessage.loading,
                    style: AppStyles.headingSemiBold()),
              ),
            ),
          ),
        );
      },
      noItemsFoundBuilder: (c) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: const Text('No photographers found'),
        );
      },
      itemBuilder: (context, suggestion) {
        return Container(
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(AlignmentConstants.borderRadius),
            color: ColorConsts.kCardsColor,
            border: Border.all(color: ColorConsts.kCardsColor),
          ),
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.symmetric(vertical: 3),
          child: ListTile(
            leading: CircleAvatar(
              radius: 30,
              child: ClipOval(
                child: CachedNetworkImage(
                  placeholder: (context, url) => Center(
                    child: Shimmer.fromColors(
                      baseColor: Colors.black,
                      highlightColor: Colors.grey,
                      child: const SizedBox(
                        height: 70,
                        width: 70,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, c) => Center(
                    child: Shimmer.fromColors(
                      baseColor: Colors.black,
                      highlightColor: Colors.grey,
                      child: const SizedBox(
                        height: 70,
                        width: 70,
                      ),
                    ),
                  ),
                  fit: BoxFit.cover,
                  width: 70,
                  height: 70,
                  imageUrl: suggestion.profilePhoto! != ""
                      ? suggestion.profilePhoto!
                      : 'assets/spinner.gif',
                ),
              ),
            ),
            trailing: IconButton(
              onPressed: () => exploreController.openPhotographerProfile(
                  context, suggestion.id, isWeb),
              icon: const Icon(
                Icons.arrow_forward_ios,
                color: ColorConsts.kHeadingsAndLogosColor,
              ),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${suggestion.firstName} ${suggestion.lastName}'.capitalize!,
                  style: AppStyles.bodySemiBold(
                    color: ColorConsts.kHeadingsAndLogosColor,
                  ),
                ),
                Text(
                  suggestion.username ?? '',
                  style:
                      AppStyles.smallBody(ColorConsts.kHeadingsAndLogosColor),
                ),
              ],
            ),
          ),
        );
      },
      onSuggestionSelected: (suggestion) {
        _typeAheadController.clear();
        exploreController.openPhotographerProfile(
            context, suggestion.id, isWeb);
      },
    );
  }
}
