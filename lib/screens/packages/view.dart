import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/consts.dart';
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
                        height: MediaQuery.of(context).size.height * 0.3,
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
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.package.bookingItem?.name ?? "",
                            style: const TextStyle(
                              fontSize: 24,
                              color: kHeadingsAndLogosColor,
                              fontWeight: FontWeight.w800,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          //theme settings
                          color: kCardsColor,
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
                                        title: const Text('Delete'),
                                        content: const Text(
                                            'Are you sure you want to delete this package?'),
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
                                                    color: Colors.white)),
                                            onPressed: () {
                                              Provider.of<PackageProvider>(
                                                      context,
                                                      listen: false)
                                                  .deleteBookingItem(widget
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
                              PersistentNavBarNavigator.pushNewScreen(context,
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
                            color: kHeadingsAndLogosColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      widget.package.bookingItem?.price ?? "",
                      style: const TextStyle(
                        fontSize: 20,
                        color: kBodyTextColor,
                        fontWeight: FontWeight.w400,
                        fontFamily: kFontFamily,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      widget.package.bookingItem?.description ?? "",
                      style: const TextStyle(
                        fontSize: 15,
                        color: kBodyTextColor,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  //heading for package details
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Package Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  //package details card with list of details
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Wrap(
                      clipBehavior: Clip.antiAlias,
                      spacing: 10,
                      children: [
                        //
                      ],
                    ),
                  ),
                  //heading of locations
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Location',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: kFontFamily,
                          ),
                        ),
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
                              backgroundColor: kBackgroundColor,
                              builder: (BuildContext context) => Container(
                                padding: const EdgeInsets.all(10),
                                child: Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.6,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      //heading
                                      const Text(
                                        'Choose Location',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: kFontFamily,
                                          color: kHeadingsAndLogosColor,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      //form to add location
                                      Form(
                                        child: Column(
                                          children: [
                                            TypeAheadField(
                                              suggestionsBoxDecoration:
                                                  SuggestionsBoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: kCardsColor,
                                              ),
                                              minCharsForSuggestions: 3,
                                              hideOnEmpty: true,
                                              scrollController:
                                                  ScrollController(),
                                              textFieldConfiguration:
                                                  TextFieldConfiguration(
                                                decoration: InputDecoration(
                                                  hintText: 'Search Location',
                                                  fillColor: kInputFieldColor,
                                                  filled: true,
                                                  hintStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge,
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                ),
                                              ),
                                              suggestionsCallback:
                                                  (pattern) async {
                                                final response = await places
                                                    .findAutocompletePredictions(
                                                        pattern);
                                                return response.predictions;
                                              },
                                              itemBuilder:
                                                  (context, suggestion) {
                                                return Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    color: kCardsColor,
                                                    border: Border.all(
                                                        color: kCardsColor),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.all(10),
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 3),
                                                  child: ListTile(
                                                    title: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          suggestion.fullText,
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                kHeadingsAndLogosColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 16,
                                                            letterSpacing: 1,
                                                          ),
                                                        ),
                                                        Text(
                                                          '',
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                kHeadingsAndLogosColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            fontSize: 14,
                                                            letterSpacing: 1,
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
                                                  name: suggestion.primaryText,
                                                  googlePlaceId:
                                                      suggestion.placeId,
                                                  address: suggestion.fullText,
                                                  locality: suggestion
                                                      .secondaryText
                                                      .trim()
                                                      .split(',')
                                                      .first,
                                                  areaLevel1:
                                                      suggestion.primaryText,
                                                  areaLevel2:
                                                      suggestion.secondaryText,
                                                  country: suggestion
                                                      .secondaryText
                                                      .trim()
                                                      .split(',')
                                                      .last,
                                                );
                                                Provider.of<LocationP>(context,
                                                        listen: false)
                                                    .addLocation(location)
                                                    .then((value) {
                                                  setState(() {
                                                    widget.package.location![0]
                                                            .address =
                                                        value.address;

                                                    Bookings().updateLocation(
                                                        value.id!,
                                                        widget.package
                                                            .bookingItem!.id!);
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
                            color: kHeadingsAndLogosColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Container(),
                  const SizedBox(
                    height: 10,
                  ),

                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Wrap(
                      clipBehavior: Clip.antiAlias,
                      spacing: 10,
                      children: [
                        for (var location in widget.package.location!)
                          Chip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    location.address ?? "",
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
