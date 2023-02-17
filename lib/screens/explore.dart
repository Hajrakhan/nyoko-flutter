import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/explorep.dart';
import 'package:nyoko/screens/bookings/widgets/searchedpkg.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/featured_image.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categories',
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
            const SizedBox(
              height: 20,
            ),
            //Categories in Grid view
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 250,
                child: Consumer<ExploreProvider>(
                  builder: (context, ExploreProvider explore, child) {
                    return FutureBuilder(
                      future: explore.getCategories(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: Shimmer.fromColors(
                              baseColor: Colors.grey,
                              highlightColor: Colors.white,
                              child: const SpinKitRing(
                                color: kAccentColor,
                                size: 50,
                              ),
                            ),
                          );
                        } else {
                          if (snapshot.error != null) {
                            return const Center(
                              child: Text('An error occured'),
                            );
                          } else {
                            return GridView(
                                shrinkWrap: true,
                                scrollDirection: Axis.horizontal,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: 160,
                                  childAspectRatio: 1 / 1,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                                children: [
                                  //show first 4 categories
                                  for (var i = 0; i < 4; i++)
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: kAccentColor,
                                      ),
                                      child: Center(
                                        child: Text(
                                          snapshot.data?[i].name ?? '',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontFamily: kFontFamily,
                                          ),
                                        ),
                                      ),
                                    ),
                                ]);
                          }
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            //Featured photographers heading
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Featured',
                style: Theme.of(context).textTheme.headline6,
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return featuredImage('https://picsum.photos/200/300', 4.5);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomBar(
        currentIndex: 2,
      ),
    );
  }
}
