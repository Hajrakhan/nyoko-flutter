import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searcheduserhr.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

// ignore: must_be_immutable
class SearcedScreen extends StatefulWidget {
  static const routeName = 'searched/:searched';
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
        overlayState.insert(_overlayEntry!);
      } else {
        _overlayEntry!.remove();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.text = widget.search!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                //STicky search bar
                Row(
                  children: [
                    //back button

                    Expanded(
                      child: searchBar(
                        context,
                        controller: controller,
                        hintText: controller.text,
                        inSubmit: (value) {
                          Provider.of<SearchP>(context, listen: false)
                              .getPhotographersonSearch(value);
                          widget.search = value;
                        },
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
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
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
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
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
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                height: 250,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: ColorConsts.kCardsColor),
                              ),
                            ],
                          ));
                    } else if (searchP.searched.isEmpty) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //showimg photographers in Qatar
                          const Text(
                            'OTHER PHOTOGRAPHERS',
                            style: TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: searchP.inyourAO.length,
                              itemBuilder: (context, index) {
                                if (listview) {
                                  return SearchedUserHorizontal(
                                    searched: searchP.inyourAO[index],
                                    selectedsDate: start!,
                                    selectedeDate: end!,
                                    location: widget.search,
                                  );
                                }
                                return SearchedUser(
                                  searched: searchP.inyourAO[index],
                                  selectedsDate: start!,
                                  selectedeDate: end!,
                                  location: widget.search,
                                );
                              }),
                        ],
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
      ),
    );
  }
}
