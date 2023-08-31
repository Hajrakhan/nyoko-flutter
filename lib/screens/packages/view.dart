import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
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
                  CachedNetworkImage(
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
                              fontWeight: FontWeight.w800,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          //theme settings
                          color: kAccentColor,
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
                                            child: const Text('Cancel'),
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                          ),
                                          CupertinoDialogAction(
                                            child: const Text('Delete'),
                                            onPressed: () {
                                              Provider.of<PackageProvider>(
                                                      context,
                                                      listen: false)
                                                  .deleteBookingItem(widget
                                                      .package
                                                      .bookingItem!
                                                      .id!);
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
                            color: kSecondaryColor,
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
                        Text(
                          'Locations',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: kFontFamily,
                          ),
                        ),
                        //add location button
                        InkWell(
                          onTap: () {
                            //show dialog to add location
                            bool _locationLoading = false;
                            TextEditingController _locationController =
                                TextEditingController();
                            List<String> _locationIds = [];
                            List<String> _locationNames = [];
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
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    //heading
                                    const Text(
                                      'Add Location',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: kFontFamily,
                                        color: kSecondaryColor,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    //form to add location
                                    Form(
                                      child: Column(
                                        children: [
                                          inputFeildCommon(
                                            hintText: 'Location',
                                            controller: _locationController,
                                            inputType: TextInputType.text,
                                            obscureText: false,
                                            enabled:
                                                _locationLoading ? false : true,
                                            onChanged: (value) {
                                              setState(() {
                                                predictions = places
                                                    .findAutocompletePredictions(
                                                  value,
                                                );
                                              });
                                            },
                                            validator: (value) {
                                              if (_locationIds.isEmpty) {
                                                return 'Please enter a location';
                                              }
                                              return null;
                                            },
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          FutureBuilder(
                                            future: predictions,
                                            builder: (context, snapshot) {
                                              if (snapshot.hasError) {
                                                return const Text('Error');
                                              }
                                              if (snapshot.connectionState ==
                                                  ConnectionState.waiting) {
                                                return const LinearProgressIndicator();
                                              }
                                              if (snapshot.hasData) {
                                                return ListView.builder(
                                                  shrinkWrap: true,
                                                  itemCount: snapshot
                                                      .data?.predictions.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return ListTile(
                                                      title: Text(
                                                          snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .fullText,
                                                          style:
                                                              const TextStyle(
                                                            color:
                                                                kSecondaryColor,
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontFamily:
                                                                kFontFamily,
                                                          )),
                                                      onTap: () {
                                                        setState(() {
                                                          _locationController
                                                              .text = '';
                                                          predictions =
                                                              Future.value(
                                                                  const FindAutocompletePredictionsResponse(
                                                                      []));
                                                        });
                                                        LocationsModel
                                                            location =
                                                            LocationsModel(
                                                          name: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .primaryText,
                                                          googlePlaceId:
                                                              snapshot
                                                                  .data!
                                                                  .predictions[
                                                                      index]
                                                                  .placeId,
                                                          address: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .fullText,
                                                          locality: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .secondaryText
                                                              .trim()
                                                              .split(',')
                                                              .first,
                                                          areaLevel1: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .primaryText,
                                                          areaLevel2: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .secondaryText,
                                                          country: snapshot
                                                              .data!
                                                              .predictions[
                                                                  index]
                                                              .secondaryText
                                                              .trim()
                                                              .split(',')
                                                              .last,
                                                        );
                                                        setState(() {
                                                          _locationLoading =
                                                              true;
                                                        });
                                                        Provider.of<LocationP>(
                                                                context,
                                                                listen: false)
                                                            .addLocation(
                                                                location)
                                                            .then((value) {
                                                          setState(() {
                                                            _locationLoading =
                                                                false;
                                                          });
                                                        });
                                                      },
                                                    );
                                                  },
                                                );
                                              }
                                              return const SizedBox();
                                            },
                                          ),
                                          const SizedBox(height: 20),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.add,
                            size: 20,
                            color: kSecondaryColor,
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
                                const SizedBox(
                                  width: 5,
                                ),
                                //icon to remove location
                                InkWell(
                                  mouseCursor: SystemMouseCursors.click,
                                  onTap: () {
                                    setState(() {
                                      widget.package.location!.remove(location);
                                    });
                                  },
                                  child: const Icon(
                                    Icons.close,
                                    size: 15,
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
