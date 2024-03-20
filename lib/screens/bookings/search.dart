import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/search.dart';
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
  final PagingController<int, SearchedUserModel> _pagingController =
      PagingController(firstPageKey: 0);
  static const _pageSize = 5;
  bool? searchIsEmpty = false;
  bool? isLoading;
  @override
  void initState() {
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(
        pageKey,
      );
    });
    super.initState();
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

  Future<void> _fetchPage(int pageKey) async {
    try {
      isLoading = true;
      List<SearchedUserModel> newItems =
          await Provider.of<SearchP>(context, listen: false)
              .getPhotographersonSearch(widget.search!,
                  pageKey: pageKey, pageSize: _pageSize);
      isLoading = false;
      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        _pagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        _pagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print(error);
      _pagingController.error = error;
    }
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
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            searchBar(
              context,
              controller: controller,
              hintText: controller.text,
              inSubmit: (value) {
                _pagingController.addPageRequestListener((pageKey) {
                  widget.search = value;
                  _fetchPage(pageKey);
                });
                _pagingController.refresh();
              },
            ),
            const SizedBox(
              height: 20,
            ),
            Consumer<SearchP>(builder: (context, SearchP searchP, child) {
              return Expanded(
                child: PagedListView<int, SearchedUserModel>(
                    padding: const EdgeInsets.all(0),
                    pagingController: _pagingController,
                    builderDelegate:
                        PagedChildBuilderDelegate<SearchedUserModel>(
                            noItemsFoundIndicatorBuilder: (context) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No Photographers found in ${widget.search}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontWeight: FontWeight.bold),
                          ),
                          const Text(
                            'OTHER PHOTOGRAPHERS',
                            style: TextStyle(
                              color: ColorConsts.kHeadingsAndLogosColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          // Use a for loop to build the list of SearchedUser widgets
                          for (int index = 0;
                              index < searchP.inyourAO.length;
                              index++)
                            SearchedUser(
                              searched: searchP.inyourAO[index],
                              selectedsDate: start!,
                              selectedeDate: end!,
                              location: widget.search,
                            ),
                        ],
                      );
                    }, firstPageProgressIndicatorBuilder: (context) {
                      return lazyLoading();
                    }, firstPageErrorIndicatorBuilder: (context) {
                      return lazyLoading();
                    }, itemBuilder: (context, searched, index) {
                      if (index == 0) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Photographers in ${controller.text}',
                              style: const TextStyle(
                                color: ColorConsts.kTextColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                fontFamily: kFontFamily,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            SearchedUser(
                              searched: searched,
                              selectedsDate: DateTime.now(),
                              selectedeDate: DateTime.now(),
                              location: controller.text,
                            )
                          ],
                        );
                      }
                      return SearchedUser(
                        searched: searched,
                        selectedsDate: DateTime.now(),
                        selectedeDate: DateTime.now(),
                        location: controller.text,
                      );
                    })),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget lazyLoading() => Shimmer.fromColors(
        baseColor: ColorConsts.kBackgroundColor,
        highlightColor: ColorConsts.kCardsColor,
        child: Column(
          children: [
            //search bar like skeleton
            Container(
              margin: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards,
              ),
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(
                vertical: AlignmentConstants.spaceBetweenCards,
              ),
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorConsts.kCardsColor,
                borderRadius:
                    BorderRadius.circular(AlignmentConstants.borderRadius),
              ),
            ),
          ],
        ),
      );
}
