import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/styles/package_view_style.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/location.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/packages/edit.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';

import '../../Utils/consts/color_consts.dart';

class ViewPackage extends StatefulWidget {
  static const routeName = '/packages/view';
  //get package as argument
  final PackageModel package;
  const ViewPackage({super.key, required this.package});

  @override
  State<ViewPackage> createState() => _ViewPackageState();
}

class _ViewPackageState extends State<ViewPackage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));
  @override
  Widget build(BuildContext context) {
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
                        'packageImage${widget.package.bookingItem?.coverImage}',
                    child: CachedNetworkImage(
                      imageUrl: widget.package.bookingItem?.coverImage ?? "",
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
                                    '${widget.package.bookingItem?.name}'
                                            .capitalize() ??
                                        "",
                                    style: PackageViewStyles
                                        .packageHeadingStyle()),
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
                                                  onPressed: () {
                                                    Provider.of<PackageProvider>(
                                                            context,
                                                            listen: false)
                                                        .deleteBookingItem(
                                                            widget
                                                                .package
                                                                .bookingItem!
                                                                .id!);
                                                    //remove that from list
                                                    Provider.of<PackageProvider>(
                                                            context,
                                                            listen: false)
                                                        .removePackage(
                                                            widget.package);

                                                    Navigator.pop(context);
                                                  },
                                                ),
                                              ],
                                            )).then((value) => {
                                          Navigator.pop(context),
                                        });
                                  } else if (value == 'edit') {
                                    PersistentNavBarNavigator.pushNewScreen(
                                        context,
                                        screen: EditPkgWidget(
                                          pkg: widget.package,
                                        ),
                                        withNavBar: true);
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
                          const SizedBox(
                            height: 30,
                          ),
                          //heading for package details
                          Text('Package Details',
                              style:
                                  PackageViewStyles.packageSubHeadingStyle()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(widget.package.bookingItem?.description ?? "",
                              style: PackageViewStyles.packageBodyStyle()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text('Price',
                              style:
                                  PackageViewStyles.packageSubHeadingStyle()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),
                          Text(widget.package.bookingItem?.price ?? "",
                              style: PackageViewStyles.packageBodyStyle()),
                          const SizedBox(
                            height: AlignmentConstants.spaceBetweenCards,
                          ),

                          //heading of locations
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Location',
                                  style: PackageViewStyles
                                      .packageSubHeadingStyle()),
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
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.6,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            //heading
                                            const Text(
                                              'Choose Location',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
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
                                                    minCharsForSuggestions: 3,
                                                    hideOnEmpty: true,
                                                    scrollController:
                                                        ScrollController(),
                                                    textFieldConfiguration:
                                                        TextFieldConfiguration(
                                                      decoration:
                                                          InputDecoration(
                                                        hintText:
                                                            'Search Location',
                                                        fillColor: ColorConsts
                                                            .kCardsColor,
                                                        filled: true,
                                                        hintStyle: const TextStyle(
                                                            fontSize: 15,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: ColorConsts
                                                                .kBodyTextColor,
                                                            fontFamily:
                                                                kFontFamily),
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                        ),
                                                      ),
                                                    ),
                                                    suggestionsCallback:
                                                        (pattern) async {
                                                      final response = await places
                                                          .findAutocompletePredictions(
                                                              pattern);
                                                      return response
                                                          .predictions;
                                                    },
                                                    itemBuilder:
                                                        (context, suggestion) {
                                                      return Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                          color: ColorConsts
                                                              .kCardsColor,
                                                          border: Border.all(
                                                              color: ColorConsts
                                                                  .kCardsColor),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(10),
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 3),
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
                                                                  color: ColorConsts
                                                                      .kHeadingsAndLogosColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 16,
                                                                  letterSpacing:
                                                                      1,
                                                                ),
                                                              ),
                                                              Text(
                                                                '',
                                                                style:
                                                                    const TextStyle(
                                                                  color: ColorConsts
                                                                      .kHeadingsAndLogosColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  fontSize: 14,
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
                                                      LocationsModel location =
                                                          LocationsModel(
                                                        name: suggestion
                                                            .primaryText,
                                                        googlePlaceId:
                                                            suggestion.placeId,
                                                        address:
                                                            suggestion.fullText,
                                                        locality: suggestion
                                                            .secondaryText
                                                            .trim()
                                                            .split(',')
                                                            .first,
                                                        areaLevel1: suggestion
                                                            .primaryText,
                                                        areaLevel2: suggestion
                                                            .secondaryText,
                                                        country: suggestion
                                                            .secondaryText
                                                            .trim()
                                                            .split(',')
                                                            .last,
                                                      );
                                                      Provider.of<LocationP>(
                                                              context,
                                                              listen: false)
                                                          .addLocation(location)
                                                          .then((value) {
                                                        setState(() {
                                                          widget
                                                                  .package
                                                                  .location![0]
                                                                  .address =
                                                              value.address;

                                                          Bookings()
                                                              .updateLocation(
                                                                  value.id!,
                                                                  widget
                                                                      .package
                                                                      .bookingItem!
                                                                      .id!);
                                                        });
                                                      });
                                                      Navigator.pop(context);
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
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                ),
                              ),
                            ],
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: AlignmentConstants.spaceBetweenCards,
                            ),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    AlignmentConstants.borderRadius)),
                            child: Wrap(
                              clipBehavior: Clip.antiAlias,
                              spacing: 10,
                              children: [
                                for (var location in widget.package.location!)
                                  Chip(
                                    padding: EdgeInsets.zero,
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(AlignmentConstants
                                                .borderRadius))),
                                    backgroundColor: ColorConsts.other,
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            location.address ?? "",
                                            style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w400,
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ]),
                  )
                ],
              ),
            ),
          )),
    );
  }
}
