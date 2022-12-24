import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/screens/bookings/widgets/searchedpkg.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SearcedScreen extends StatefulWidget {
  static const routeName = '/searched';
  String? search;
  SearcedScreen(this.search, {super.key});

  @override
  State<SearcedScreen> createState() => _SearcedScreenState();
}

class _SearcedScreenState extends State<SearcedScreen> {
  TextEditingController controller = TextEditingController();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.text = widget.search!;
    Provider.of<SearchP>(context, listen: false)
        .getSearchedPhotographers(widget.search!);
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
                searchBar(context, controller: controller),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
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
                              backgroundColor: Colors.transparent,
                              context: context,
                              elevation: 10,
                              barrierColor: Colors.black.withOpacity(0.9),
                              builder: (context) {
                                var currentRangeValues =
                                    const RangeValues(0, 1000);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  height:
                                      MediaQuery.of(context).size.height * 0.8,
                                  decoration: const BoxDecoration(
                                      color: kAccentColor,
                                      borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20))),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                                .headline6!
                                                .copyWith(
                                                    color: kSecondaryColor,
                                                    fontWeight:
                                                        FontWeight.bold),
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
                                                .headline6!
                                                .copyWith(
                                                    color: kSecondaryColor,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      //categories chips list in a row auto break to next line
                                      Wrap(
                                        spacing: 5,
                                        runSpacing: 5,
                                        children: [
                                          FilterChip(
                                            label: const Text('Wedding'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Birthday'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Graduation'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Baby Shower'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Engagement'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Anniversary'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                          FilterChip(
                                            label: const Text('Other'),
                                            selected: true,
                                            onSelected: (value) {},
                                          ),
                                        ],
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
                                                .headline6!
                                                .copyWith(
                                                    color: kSecondaryColor,
                                                    fontWeight:
                                                        FontWeight.bold),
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
                                                .headline6!
                                                .copyWith(
                                                    color: kSecondaryColor,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      //makt two checkboxes in a row
                                      Row(
                                        children: [
                                          Checkbox(
                                              value: false,
                                              onChanged: (value) {}),

                                          //spacing
                                          const SizedBox(
                                            width: 10,
                                          ),

                                          //text
                                          Checkbox(
                                              value: false, onChanged: (v) {}),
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
                        child: Row(
                          children: const [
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
                    Container(
                      width: MediaQuery.of(context).size.width * 0.6,
                      child: Text(
                        '${Provider.of<SearchP>(context).searched.length} Photographers found in ${widget.search}',
                        style: Theme.of(context).textTheme.headline6!.copyWith(
                            color: kSecondaryColor,
                            fontWeight: FontWeight.bold),
                      ),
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
                    if (searchP.loading) {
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
                                    color: kPrimaryColor),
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
                            return SearchedPackage(
                              searched: searchP.searched[index],
                            );
                          });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: isPhotographer
            ? const AuthBottomBar(currentIndex: 0)
            : const BottomBar(
                currentIndex: 0,
              ));
  }
}
