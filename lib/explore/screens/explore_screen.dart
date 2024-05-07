import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/text_consts/loading_message.dart';
import 'package:nyoko/explore/controller/explore_controller.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ExploreScreen extends StatelessWidget {
  ExploreScreen({super.key});
  ExploreController exploreController = Get.put(ExploreController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: GestureDetector(
      onVerticalDragEnd: (details) => exploreController.onVerticalDrag(),
      child: Obx(
        () => Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(exploreController.currentImage.value),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AlignmentConstants.horizontalPadding,
                    vertical: AlignmentConstants.topPadding),
                child: TypeAheadField(
                    suggestionsBoxDecoration: SuggestionsBoxDecoration(
                      borderRadius: BorderRadius.circular(
                          AlignmentConstants.borderRadius),
                      color: ColorConsts.kCardsColor,
                    ),
                    minCharsForSuggestions: 3,
                    hideOnEmpty: true,
                    scrollController: ScrollController(),
                    textFieldConfiguration: TextFieldConfiguration(
                      decoration: InputDecoration(
                        hintText: AppString.searchPhotographer,
                        fillColor: ColorConsts.kCardsColor.withOpacity(0.5),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: ColorConsts.kHeadingsAndLogosColor,
                        ),
                        filled: true,
                        hintStyle: Theme.of(context).textTheme.bodyLarge,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 15),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    suggestionsCallback: (pattern) async {
                      return await exploreController
                          .getPhotographerByUsername(pattern);
                    },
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
                    itemBuilder: (context, suggestion) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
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
                                        : 'assets/spinner.gif')),
                          ),
                          trailing: IconButton(
                            onPressed: () => exploreController
                                .onSugestionSelected(suggestion, context),
                            icon: const Icon(
                              Icons.arrow_forward_ios,
                              color: ColorConsts.kHeadingsAndLogosColor,
                            ),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${suggestion.firstName} ${suggestion.lastName}',
                                  style: AppStyles.bodyBold(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                  )),
                              Text(suggestion.username ?? '',
                                  style: AppStyles.smallBody(
                                      ColorConsts.kHeadingsAndLogosColor)),
                            ],
                          ),
                        ),
                      );
                    },
                    onSuggestionSelected: (suggestion) => exploreController
                        .onSugestionSelected(suggestion, context)),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
