import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/explorep.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:nyoko/screens/bookings/widgets/searchedpkg.dart';
import 'package:nyoko/screens/leaderboard/widgets/topthree.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/featured_image.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class ExploreScreen extends StatefulWidget {
  static const routeName = '/explore';
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: TopBar(
        title: 'NYOKO',
        logedIn: true,
      )),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 20,
            ),
            //Search Photographer bu username Heading
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Search Photographer by username',
                style: Theme.of(context).textTheme.headline5,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: TypeAheadField(
                suggestionsBoxDecoration: SuggestionsBoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: kPrimaryColor,
                ),
                minCharsForSuggestions: 3,
                hideOnEmpty: true,
                scrollController: ScrollController(),
                textFieldConfiguration: TextFieldConfiguration(
                  decoration: InputDecoration(
                    hintText: 'Search Photographer',
                    fillColor: kInputFieldColor,
                    filled: true,
                    hintStyle: Theme.of(context).textTheme.bodyText1,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                suggestionsCallback: (pattern) async {
                  return await Provider.of<SearchP>(context, listen: false)
                      .getPhotographerByUsername(pattern);
                },
                itemBuilder: (context, suggestion) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: kAccentColor,
                      border: Border.all(color: kPrimaryColor),
                    ),
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: suggestion.profilePhoto != null
                            ? NetworkImage(suggestion.profilePhoto!)
                            : Image.asset('assets/spinner.gif')
                                as ImageProvider,
                        radius: 30,
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          PersistentNavBarNavigator.pushNewScreen(
                            context,
                            screen: PhotographerProfile(
                              id: suggestion.id ?? 0,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.arrow_forward_ios,
                          color: kSecondaryColor,
                        ),
                      ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${suggestion.firstName} ${suggestion.lastName}',
                            style: const TextStyle(
                              color: kSecondaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            suggestion.username ?? '',
                            style: const TextStyle(
                              color: kSecondaryColor,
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
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: PhotographerProfile(
                      id: suggestion.id ?? 0,
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              height: 20,
            ),
            TopThreeLeaderBoard(),
            SizedBox(
              height: 20,
            ),
            //Heading for recommended photographers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended ',
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'See all',
                      style: Theme.of(context).textTheme.bodyText1,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            //Recommended photographers in horizontal list view
            Container(
              height: 200,
              child: Consumer<ExploreProvider>(
                builder: (context, ExploreProvider explore, child) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: explore.explore.length,
                    itemBuilder: (context, index) {
                      return SearchedPackage(searched: explore.explore[index]);
                    },
                  );
                },
              ),
            ),
            SizedBox(
              height: 10,
            ),
            //Categories heading
          ],
        ),
      ),
    );
  }
}
