import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ExploreScreen extends StatefulWidget {
  static const routeName = 'explore';
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String _currentImage;

  @override
  void initState() {
    super.initState();
    _currentImage = 'assets/explore/${Random().nextInt(19) + 1}.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        //on scroll up, change the image
        onVerticalDragEnd: (details) {
          //get all teh files in the assets/explore folder which are lik 1.png to 20.png
          //then change the image to a random one
          setState(() {
            _currentImage = 'assets/explore/${Random().nextInt(19) + 1}.png';
          });
        },
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(_currentImage),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AlignmentConstants.horizontalPadding,
                vertical: AlignmentConstants.topPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TypeAheadField(
                  suggestionsBoxDecoration: SuggestionsBoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    color: ColorConsts.kCardsColor,
                  ),
                  minCharsForSuggestions: 3,
                  hideOnEmpty: true,
                  scrollController: ScrollController(),
                  textFieldConfiguration: TextFieldConfiguration(
                    decoration: InputDecoration(
                      hintText: 'Search Photographer',
                      fillColor: ColorConsts.kCardsColor.withOpacity(0.5),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: ColorConsts.kHeadingsAndLogosColor,
                      ),
                      filled: true,
                      hintStyle: Theme.of(context).textTheme.bodyLarge,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                  suggestionsCallback: (pattern) async {
                    return await Provider.of<SearchP>(context, listen: false)
                        .getPhotographerByUsername(pattern);
                  },
                  loadingBuilder: (context) {
                    return Center(
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: Shimmer.fromColors(
                          baseColor: ColorConsts.kHeadingsAndLogosColor,
                          highlightColor: ColorConsts.kCardsColor,
                          child: const Center(
                            child: Text(
                              'Loading...',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  itemBuilder: (context, suggestion) {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                            AlignmentConstants.borderRadius),
                        color: ColorConsts.kCardsColor,
                        border: Border.all(color: ColorConsts.kCardsColor),
                      ),
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          child: ClipOval(
                              child: CachedNetworkImage(
                                  placeholder: (context, url) => Center(
                                        child: Shimmer.fromColors(
                                          baseColor: Colors.black,
                                          highlightColor: Colors.grey,
                                          child: Container(
                                            height: 70,
                                            width: 70,
                                          ),
                                        ),
                                      ),
                                  errorWidget: (context, url, c) => Center(
                                        child: Shimmer.fromColors(
                                          baseColor: Colors.black,
                                          highlightColor: Colors.grey,
                                          child: Container(
                                            height: 70,
                                            width: 70,
                                          ),
                                        ),
                                      ),
                                  fit: BoxFit.cover,
                                  width: 70,
                                  height: 70,
                                  imageUrl: suggestion.profilePhoto! != ""
                                      ? suggestion.profilePhoto!
                                      : 'assets/spinner.gif')),
                        ),
                        trailing: IconButton(
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) =>
                                    PhotographerProfile(id: suggestion.id!)));
                          },
                          icon: const Icon(
                            Icons.arrow_forward_ios,
                            color: ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${suggestion.firstName} ${suggestion.lastName}',
                              style: const TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              suggestion.username ?? '',
                              style: const TextStyle(
                                color: ColorConsts.kHeadingsAndLogosColor,
                                fontWeight: FontWeight.w300,
                                fontSize: 14,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  onSuggestionSelected: (suggestion) {
                    PersistentNavBarNavigator.pushNewScreen(context,
                        screen: PhotographerProfile(id: suggestion.id!));
                    // GoRouter.of(context)
                    //     .push('/photographer-profile/${suggestion.id!}');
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
