import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:nyoko/packages/screens/edit-package.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

import '../../Utils/consts/color_consts.dart';

class ViewPackage extends StatelessWidget {
  //get package as argument
  final int index;
  ViewPackage({super.key, required this.index});
  PackagesController packagesController = Get.find();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    // packagesController.location.value =
    //     packagesController.packages[index].location!;
    return SafeArea(
      child: Scaffold(
          extendBodyBehindAppBar: true,
          key: _scaffoldKey,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            child: Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //cover image 30 percent of screen
                  Hero(
                    tag:
                        'packageImage${packagesController.packages[index].bookingItem?.coverImage}',
                    child: CachedNetworkImage(
                      imageUrl: packagesController
                              .packages[index].bookingItem?.coverImage ??
                          "",
                      placeholder: (context, url) => Center(
                        child: Shimmer.fromColors(
                          baseColor: Colors.black,
                          highlightColor: Colors.grey,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.4,
                            child: const Icon(
                              Icons.image,
                              size: 50,
                            ),
                          ),
                        ),
                      ),
                      imageBuilder: (context, imageProvider) => Container(
                        height: MediaQuery.of(context).size.height * 0.4,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: AlignmentConstants.horizontalPadding,
                        right: AlignmentConstants.horizontalPadding),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                    packagesController
                                            .packages[index].bookingItem?.name!
                                            .toString()
                                            .capitalize ??
                                        "",
                                    style: AppStyles.headingSemiBold()),
                              ),
                              PopupMenuButton<String>(
                                //theme settings
                                color: ColorConsts.kCardsColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 10,

                                onSelected: (value) {
                                  if (value == 'delete') {
                                    // delete option
                                    showCupertinoDialog(
                                        context: context,
                                        builder: (BuildContext context) =>
                                            CupertinoAlertDialog(
                                              title: const Padding(
                                                padding:
                                                    EdgeInsets.only(bottom: 10),
                                                child: Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                      fontFamily: kFontFamily,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                              content: const Text(
                                                'Are you sure you want to delete this package?',
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    fontFamily: kFontFamily,
                                                    color: ColorConsts
                                                        .kBodyTextColor,
                                                    fontWeight:
                                                        FontWeight.w400),
                                              ),
                                              actions: [
                                                CupertinoDialogAction(
                                                  child: const Text(
                                                    'Cancel',
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                  },
                                                ),
                                                CupertinoDialogAction(
                                                    child: const Text('Delete',
                                                        style: TextStyle(
                                                            color: ColorConsts
                                                                .kCancelButtonColor)),
                                                    onPressed: () =>
                                                        packagesController
                                                            .deletePackage(
                                                                index,
                                                                context)),
                                              ],
                                            )).then((value) => {
                                          Navigator.pop(context),
                                        });
                                  } else if (value == 'edit') {
                                    packagesController.error.value = "";
                                    packagesController.isError.value = false;

                                    packagesController
                                        .initializeEditPackage(index);

                                    PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        screen: EditPkgWidget(index: index));
                                  }
                                },
                                itemBuilder: (BuildContext context) =>
                                    <PopupMenuEntry<String>>[
                                  const PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                ],
                                child: const Icon(
                                  Icons.more_vert,
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                ),
                              ),
                            ],
                          ),

                          //heading for package details
                          if (packagesController.packages[index].bookingItem!
                              .portfolioImages!.isNotEmpty)
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: 30,
                                  ),
                                  Text('Portfolio Images',
                                      style: AppStyles.mediumSemiBoldBody()),
                                  const SizedBox(
                                      height:
                                          AlignmentConstants.spaceBetweenCards +
                                              10),
                                  Obx(() => SizedBox(
                                        height: 110,
                                        child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: packagesController
                                              .packages[index]
                                              .bookingItem!
                                              .portfolioImages!
                                              .length,
                                          itemBuilder: (context, index1) {
                                            return GestureDetector(
                                              onTap: () {
                                                currentIndex = index1;
                                                _showImagePreview(
                                                  context,
                                                );
                                              },
                                              child: Container(
                                                width: 120,
                                                margin: const EdgeInsets.only(
                                                    right: 10),
                                                height: 115,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AlignmentConstants
                                                              .borderRadius),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AlignmentConstants
                                                              .borderRadius),
                                                  child: CachedNetworkImage(
                                                    imageUrl: packagesController
                                                        .packages[index]
                                                        .bookingItem!
                                                        .portfolioImages![
                                                            index1]
                                                        .file,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      )),
                                ]),
                          const SizedBox(
                            height: 30,
                          ),
                          //heading for package details
                          Text('Package Details',
                              style: AppStyles.mediumSemiBoldBody()),

                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              packagesController.packages[index].bookingItem
                                      ?.description ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text('Price', style: AppStyles.mediumSemiBoldBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(
                              packagesController
                                      .packages[index].bookingItem?.price ??
                                  "",
                              style: AppStyles.mediumBody()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Obx(() => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  //heading of locations
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Location',
                                          style:
                                              AppStyles.mediumSemiBoldBody()),
                                      //add location button
                                      InkWell(
                                        onTap: () {
                                          showModalBottomSheet(
                                            isScrollControlled: true,
                                            showDragHandle: true,
                                            useSafeArea: true,
                                            context: context,
                                            shape: const RoundedRectangleBorder(
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(10),
                                                topRight: Radius.circular(10),
                                              ),
                                            ),
                                            backgroundColor:
                                                ColorConsts.kBackgroundColor,
                                            builder: (BuildContext context) =>
                                                Container(
                                              padding: const EdgeInsets.all(10),
                                              child: Container(
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.6,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    //heading
                                                    const Text(
                                                      'Choose Location',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontFamily: kFontFamily,
                                                        color: ColorConsts
                                                            .kHeadingsAndLogosColor,
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 20,
                                                    ),
                                                    //form to add location
                                                    Form(
                                                      child: Column(
                                                        children: [
                                                          TypeAheadField(
                                                            suggestionsBoxDecoration:
                                                                SuggestionsBoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                      AlignmentConstants
                                                                          .borderRadius),
                                                              color: ColorConsts
                                                                  .kCardsColor,
                                                            ),
                                                            minCharsForSuggestions:
                                                                3,
                                                            hideOnEmpty: true,
                                                            scrollController:
                                                                ScrollController(),
                                                            textFieldConfiguration:
                                                                TextFieldConfiguration(
                                                              decoration:
                                                                  InputDecoration(
                                                                hintText:
                                                                    'Search Location',
                                                                fillColor:
                                                                    ColorConsts
                                                                        .kCardsColor,
                                                                filled: true,
                                                                hintStyle: const TextStyle(
                                                                    fontSize:
                                                                        15,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: ColorConsts
                                                                        .kBodyTextColor,
                                                                    fontFamily:
                                                                        kFontFamily),
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                ),
                                                              ),
                                                            ),
                                                            suggestionsCallback:
                                                                (pattern) async {
                                                              final response =
                                                                  await places
                                                                      .findAutocompletePredictions(
                                                                          pattern);
                                                              return response
                                                                  .predictions;
                                                            },
                                                            itemBuilder:
                                                                (context,
                                                                    suggestion) {
                                                              return Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  color: ColorConsts
                                                                      .kCardsColor,
                                                                  border: Border.all(
                                                                      color: ColorConsts
                                                                          .kCardsColor),
                                                                ),
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        10),
                                                                margin: const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        3),
                                                                child: ListTile(
                                                                  title: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        suggestion
                                                                            .fullText,
                                                                        style:
                                                                            const TextStyle(
                                                                          color:
                                                                              ColorConsts.kHeadingsAndLogosColor,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          fontSize:
                                                                              16,
                                                                          letterSpacing:
                                                                              1,
                                                                        ),
                                                                      ),
                                                                      const Text(
                                                                        '',
                                                                        style:
                                                                            TextStyle(
                                                                          color:
                                                                              ColorConsts.kHeadingsAndLogosColor,
                                                                          fontWeight:
                                                                              FontWeight.w300,
                                                                          fontSize:
                                                                              14,
                                                                          letterSpacing:
                                                                              1,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                            onSuggestionSelected:
                                                                (suggestion) {
                                                              packagesController
                                                                  .onLocationUpdated(
                                                                      suggestion,
                                                                      index);
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                            },
                                                          ),
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Icon(
                                          Icons.add,
                                          size: 20,
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                        ),
                                      ),
                                    ],
                                  ),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical:
                                          AlignmentConstants.spaceBetweenCards,
                                    ),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius)),
                                    child: Wrap(
                                      clipBehavior: Clip.antiAlias,
                                      spacing: 10,
                                      children: [
                                        if (packagesController
                                            .packages.isNotEmpty)
                                          if (packagesController.packages[index]
                                              .location!.isNotEmpty)
                                            Chip(
                                              padding: EdgeInsets.zero,
                                              shape: const RoundedRectangleBorder(
                                                  borderRadius: BorderRadius
                                                      .all(Radius.circular(
                                                          AlignmentConstants
                                                              .borderRadius))),
                                              backgroundColor:
                                                  ColorConsts.other,
                                              label: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      packagesController
                                                              .packages[index]
                                                              .location![0]
                                                              .address ??
                                                          "",
                                                      style: const TextStyle(
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: ColorConsts
                                                              .kHeadingsAndLogosColor),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      ],
                                    ),
                                  ),
                                ],
                              ))
                        ]),
                  )
                ],
              ),
            ),
          )),
    );
  }

  static Widget packageHeading(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title.toUpperCase(),
          style: AppStyles.bodyBold(
            color: ColorConsts.kBodyTextColor,
          )),
    );
  }

  void _showImagePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.only(bottom: 69),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    color: ColorConsts.kBackgroundColor,
                    padding: const EdgeInsets.only(bottom: 60),
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: PageView.builder(
                      itemCount: packagesController
                          .packages[index].bookingItem!.portfolioImages!.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                      itemBuilder: (context, index1) {
                        return PhotoView(
                          imageProvider: CachedNetworkImageProvider(
                              packagesController.packages[index].bookingItem!
                                  .portfolioImages![currentIndex].file),
                          minScale: PhotoViewComputedScale.contained * 0.9,
                          maxScale: PhotoViewComputedScale.covered * 2,
                          enableRotation: true,
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.1,
                        child: const CircleAvatar(
                          backgroundColor: Color(0xff3A3B3B),
                          child: ClipOval(
                            child: Icon(Icons.close,
                                color: ColorConsts.kHeadingsAndLogosColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
