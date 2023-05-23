import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/screens/bookings/widgets/timerangepick.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

// ignore: must_be_immutable
class SearcedScreen extends StatefulWidget {
  static const routeName = '/searched';
  String? search;
  SearcedScreen(this.search, {super.key});

  @override
  State<SearcedScreen> createState() => _SearcedScreenState();
}

class _SearcedScreenState extends State<SearcedScreen> {
  TextEditingController controller = TextEditingController();
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  //start and end date for filter
  DateTime? startDate = DateTime.now();
  DateTime? endDate = DateTime.now().add(const Duration(days: 1));
  OverlayEntry? _overlayEntry;
  GlobalKey globalKey = GlobalKey();
  @override
  void initState() {
    super.initState();
    Provider.of<SearchP>(context, listen: false)
        .getPhotographersonSearch(widget.search!);

    OverlayState? overlayState = Overlay.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      globalKey;
    });
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _overlayEntry = _createOverlay();

        overlayState.insert(_overlayEntry!);
      } else {
        _overlayEntry!.remove();
      }
    });
  }

  OverlayEntry _createOverlay() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;

    var size = renderBox.size;
    return OverlayEntry(
        builder: (context) => Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0.0, size.height + 5.0),
                child: const Material(
                  elevation: 5.0,
                  child: Column(
                    children: [
                      ListTile(
                        title: Text('India'),
                      ),
                      ListTile(
                        title: Text('Australia'),
                      ),
                      ListTile(
                        title: Text('USA'),
                      ),
                      ListTile(
                        title: Text('Canada'),
                      ),
                    ],
                  ),
                ),
              ),
            ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.text = widget.search!;
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context, listen: false).isVerifiedPhotographer();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              //STicky search bar
              searchBar(
                context,
                controller: controller,
                onChanged: (value) => {},
                inSubmit: (value) {
                  Provider.of<SearchP>(context, listen: false)
                      .getPhotographersonSearch(value);
                  widget.search = value;
                },
              ),
              //overlay for the search bar

              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      //  range picker
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            backgroundColor: kPrimaryColor,
                            title: const Text('Select Date'),
                            content: SizedBox(
                              height: 200,
                              child: TimeRangePickCustom(
                                selectedDate: DateTime.now(),
                                busyHours: [],
                                onDateRangeSelected: (start, end) {
                                  setState(() {
                                    startDate = start;
                                    endDate = end;
                                  });
                                },
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  'Confirm',
                                  style: TextStyle(
                                    color: kAccentColor,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Text(
                      '${startDate?.hour}:${startDate?.minute} - ${endDate?.hour}:${endDate?.minute}',
                      style: TextStyle(
                          color: kSecondaryColor.withOpacity(0.5),
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: kSecondaryColor.withOpacity(0.4),
                        shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(25))),
                      ),
                      onPressed: () {
                        //open the bottom sheet
                        showModalBottomSheet(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            elevation: 10,
                            barrierColor: Colors.black.withOpacity(0.9),
                            builder: (context) {
                              var currentRangeValues =
                                  const RangeValues(0, 1000);
                              return Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                height:
                                    MediaQuery.of(context).size.height * 0.8,
                                decoration: const BoxDecoration(
                                    color: kAccentColor,
                                    borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20))),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //header
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Filter',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge!
                                              .copyWith(
                                                  color: kSecondaryColor,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                        IconButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                              color: kSecondaryColor,
                                            ))
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    //heading for Categories
                                    Row(
                                      children: [
                                        Text(
                                          'Categories',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge!
                                              .copyWith(
                                                  color: kSecondaryColor,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    //categories chips list in a row auto break to next line
                                    FutureBuilder(
                                      future: Provider.of<PackageProvider>(
                                              context,
                                              listen: false)
                                          .getAllCatagories(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          return Wrap(
                                            spacing: 10,
                                            runSpacing: 10,
                                            children: List.generate(
                                                snapshot.data?.length ?? 0,
                                                (index) {
                                              return FilterChip(
                                                label: Text(
                                                  snapshot.data![index].name,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge!
                                                      .copyWith(
                                                          color: kAccentColor,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                ),
                                                selected: false,
                                                onSelected: (value) {
                                                  print(snapshot
                                                      .data![index].name);
                                                  Provider.of<SearchP>(context,
                                                          listen: false)
                                                      .filterByCatagory(snapshot
                                                          .data![index].id);
                                                  Navigator.of(context).pop();
                                                },
                                                backgroundColor:
                                                    kSecondaryColor,
                                              );
                                            }),
                                          );
                                        } else {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    //heading for Price range
                                    Row(
                                      children: [
                                        Text(
                                          'Price Range',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge!
                                              .copyWith(
                                                  color: kSecondaryColor,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    //price range slider
                                    RangeSlider(
                                      values: currentRangeValues,
                                      min: 0,
                                      max: 100000,
                                      divisions: 100,
                                      labels: RangeLabels(
                                          currentRangeValues.start
                                              .round()
                                              .toString(),
                                          currentRangeValues.end
                                              .round()
                                              .toString()),
                                      onChanged: (RangeValues values) {
                                        setState(() {
                                          currentRangeValues = values;
                                        });
                                      },
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    //heading for Gender
                                    Row(
                                      children: [
                                        Text(
                                          'Gender',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge!
                                              .copyWith(
                                                  color: kSecondaryColor,
                                                  fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    //makt two checkboxes in a row
                                    const Row(
                                      children: [
                                        Chip(
                                          label: Text('Male'),
                                          backgroundColor: kSecondaryColor,
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Chip(
                                          label: Text('Female'),
                                          backgroundColor: kSecondaryColor,
                                        )
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                  ],
                                ),
                              );
                            });
                      },
                      child: const Row(
                        children: [
                          Text(
                            'Filter',
                            style: TextStyle(color: kPrimaryColor),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Icon(
                            Icons.sort,
                            color: kPrimaryColor,
                          ),
                        ],
                      )),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Consumer<SearchP>(
                    builder: (context, SearchP searchP, child) {
                      if (searchP.loading && searchP.searched.isEmpty) {
                        return Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Text(
                              'Loading...',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                      color: kSecondaryColor,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      } else if (searchP.searched.isEmpty) {
                        return SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: Text(
                            'No Photographers found in ${widget.search}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.bold),
                          ),
                        );
                      } else {
                        return SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: Text(
                            '${Provider.of<SearchP>(context).searched.length} Photographers found in ${widget.search}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                    color: kSecondaryColor,
                                    fontWeight: FontWeight.bold),
                          ),
                        );
                      }
                    },
                  ),
                  Row(
                    children: [
                      IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.compass_calibration_outlined,
                            color: kAccentColor,
                          )),
                      IconButton(
                          onPressed: () {},
                          style: ButtonStyle(
                              backgroundColor:
                                  MaterialStateProperty.all(kAccentColor)),
                          icon: const Icon(
                            Icons.list,
                            color: kSecondaryColor,
                          )),
                    ],
                  )
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Consumer<SearchP>(
                builder: (context, SearchP searchP, child) {
                  if (searchP.loading && searchP.searched.isEmpty) {
                    return Shimmer.fromColors(
                        baseColor: Colors.black,
                        highlightColor: Colors.grey,
                        child: Column(
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              height: 250,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: kPrimaryColor),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              height: 250,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: kPrimaryColor),
                            ),
                          ],
                        ));
                  } else if (searchP.searched.isEmpty) {
                    return const Center(
                      child: Text('No Photographers found'),
                    );
                  } else {
                    return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: searchP.searched.length,
                        itemBuilder: (context, index) {
                          return SearchedUser(
                            searched: searchP.searched[index],
                            location: widget.search,
                          );
                        });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
