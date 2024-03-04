import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/chat.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/chatp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = 'home';
  const HomeScreen({Key? key}) : super(key: key);
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController controller = TextEditingController();
  static const _pageSize = 5;
  bool? isLoading;

  final PagingController<int, SearchedUserModel> _pagingController =
      PagingController(firstPageKey: 0);
//location service enabled or not
  Future<String> _getLocationInfo() async {
    try {
      return 'Qatar';
    } catch (e) {
      return 'Doha, Qatar';
    }
  }

  Future<void> _fetchPage(int pageKey) async {
    try {
      isLoading = true;
      List<SearchedUserModel> newItems = await Provider.of<SearchP>(context,
              listen: false)
          .getInyourAO('Doha, Qatar', pageKey: pageKey, pageSize: _pageSize);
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
  void initState() {
    // TODO: implement initState
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // clear the searched list
    //if role is photographer then navigate to photographer home screen
    bool ispr = Provider.of<ProfileP>(context, listen: false).isPhotographer();

    if (ispr) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()));
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: Container(
            padding: const EdgeInsets.only(
                left: AlignmentConstants.horizontalPadding,
                right: AlignmentConstants.horizontalPadding,
                top: AlignmentConstants.topPadding),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.start, children: [
              Padding(
                padding: EdgeInsets.only(bottom: 30),
                child: searchBar(
                  context,
                  controller: controller,
                  hintText: 'Search Location',
                  inSubmit: (value) async => {
                    // controller.text = value,
                    await GoRouter.of(context).push('/searched/$value'),
                    setState(() {})
                  },
                ),
              ),
              FutureBuilder(
                  future: _getLocationInfo(),
                  builder: (context, snapshot) {
                    controller.text = snapshot.data ?? '';
                    return Expanded(
                      child: PagedListView<int, SearchedUserModel>(
                          padding: const EdgeInsets.all(0),
                          pagingController: _pagingController,
                          builderDelegate:
                              PagedChildBuilderDelegate<SearchedUserModel>(
                                  firstPageProgressIndicatorBuilder: (context) {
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
            ])));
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
