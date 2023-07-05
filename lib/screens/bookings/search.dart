import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:intl/intl.dart';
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
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          )).then((value) {
                        if (value != null) {
                          setState(() {
                            startDate = value;
                          });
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
                        }
                      });

                      //  range picker
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${DateFormat.yMMMd().format(startDate!)}',
                          style: TextStyle(
                              color: kSecondaryColor.withOpacity(0.5),
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Text(
                          'From ${DateFormat.jm().format(startDate!)} to ${DateFormat.jm().format(endDate!)}',
                          style: TextStyle(
                              color: kSecondaryColor.withOpacity(0.5),
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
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
