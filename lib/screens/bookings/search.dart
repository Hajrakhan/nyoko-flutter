import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:intl/intl.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searcheduserhr.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

// ignore: must_be_immutable
class SearcedScreen extends StatefulWidget {
  static const routeName = 'searched';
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
  DateTime? start = DateTime.now().add(const Duration(hours: 1));
  DateTime? end = DateTime.now().add(const Duration(hours: 1));
  OverlayEntry? _overlayEntry;
  GlobalKey globalKey = GlobalKey();
  bool listview = false;
  //date related variables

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
        backgroundColor: ColorConsts.kBackgroundColor,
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

              // const SizedBox(
              //   height: 20,
              // ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     GestureDetector(
              //       onTap: () {
              //         showDatePicker(
              //             context: context,
              //             initialDate: DateTime.now(),
              //             firstDate: DateTime.now(),
              //             lastDate: DateTime.now().add(
              //               const Duration(days: 365),
              //             )).then((value) {
              //           if (value != null) {
              //             setState(() {
              //               start = value;
              //             });
              //             showDialog(
              //               context: context,
              //               builder: (context) {
              //                 return AlertDialog(
              //                   backgroundColor:ColorConsts.kCardsColor,
              //                   title: const Text('Select Date'),
              //                   content: SizedBox(
              //                     height: 200,
              //                     child: TimeRangePickCustom(
              //                       selectedDate: DateTime.now(),
              //                       busyHours: [],
              //                       onDateRangeSelected: (startNew, endNew) {
              //                         setState(() {
              //                           start = startNew;
              //                           end = endNew;
              //                         });
              //                       },
              //                     ),
              //                   ),
              //                   actions: [
              //                     TextButton(
              //                       onPressed: () {
              //                         Navigator.pop(context);
              //                       },
              //                       child: const Text(
              //                         'Confirm',
              //                         style: TextStyle(
              //                           color:ColorConsts.kCardsColor,
              //                         ),
              //                       ),
              //                     ),
              //                   ],
              //                 );
              //               },
              //             );
              //           }
              //         });

              //         //  range picker
              //       },
              //       child: Text(
              //         'From  ${dateTimeConverterWhole(start!)} to ${dateTimeConverterWhole(end!, timeOnly: true)}',
              //         style: TextStyle(
              //             color:ColorConsts.kHeadingsAndLogosColor.withOpacity(0.5),
              //             fontSize: 14,
              //             fontWeight: FontWeight.bold),
              //       ),
              //     ),
              //   ],
              // ),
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
                                      color: ColorConsts.kHeadingsAndLogosColor,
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
                                    color: ColorConsts.kHeadingsAndLogosColor,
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
                                .titleMedium!
                                .copyWith(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontWeight: FontWeight.bold),
                          ),
                        );
                      }
                    },
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            listview = !listview;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: ColorConsts.kCardsColor,
                          ),
                          child: Icon(
                            listview ? Icons.grid_view_rounded : Icons.list,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                      ),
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
                                  color: ColorConsts.kCardsColor),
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
                                  color: ColorConsts.kCardsColor),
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
                          if (listview) {
                            return SearchedUserHorizontal(
                              searched: searchP.searched[index],
                              selectedsDate: start!,
                              selectedeDate: end!,
                              location: widget.search,
                            );
                          }
                          return SearchedUser(
                            searched: searchP.searched[index],
                            selectedsDate: start!,
                            selectedeDate: end!,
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
