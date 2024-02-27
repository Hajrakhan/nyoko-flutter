import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/widgets/searchedusr.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class BookMarkedUserScreen extends StatefulWidget {
  static const String routeName = 'bookmarkeduser';
  const BookMarkedUserScreen({super.key});

  @override
  State<BookMarkedUserScreen> createState() => _BookMarkedUserScreenState();
}

class _BookMarkedUserScreenState extends State<BookMarkedUserScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: Container(
        padding: const EdgeInsets.only(right: 20, left: 20, top: 10, bottom: 0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headingCommon('Saved Photographers'),
              const SizedBox(height: 20),
              Consumer<UserP>(
                builder: (context, UserP userP, child) {
                  return FutureBuilder(
                    future: userP.getSavedUserData(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.white,
                            child: Column(
                              children: [
                                Container(
                                  height: 200,
                                  decoration: const BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  height: 200,
                                  decoration: const BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      } else {
                        if (snapshot.error != null) {
                          return const Center(
                            child: Card(
                              child: Text('Something went wrong'),
                            ),
                          );
                        } else if (snapshot.data!.isEmpty) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 20,
                                ),
                                Text('No photographers found!',
                                    style: TextStyle(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18)),
                                SizedBox(
                                  height: 10,
                                ),
                                Text("You don't have any saved photographers",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: ColorConsts.kBodyTextColor,
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14)),
                              ],
                            ),
                          );
                        } else {
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return SearchedUser(
                                searched: SearchedUserModel(
                                  isBookmarked: true,
                                  minPrice: 'QAR111',
                                  bookingItems: [],
                                  rating: double.parse(
                                      snapshot.data![index].rating ?? "0.0"),
                                  photographer: Photographer(
                                    id: snapshot
                                        .data![index].bookmarkedUser!.id,
                                    firstName: snapshot
                                        .data![index].bookmarkedUser!.firstName,
                                    lastName: snapshot
                                        .data![index].bookmarkedUser!.lastName,
                                    username: snapshot
                                        .data![index].bookmarkedUser!.username,
                                    profilePhoto: snapshot.data![index]
                                        .bookmarkedUser!.profilePhoto,
                                    coverPhoto: snapshot.data![index]
                                        .bookmarkedUser!.coverPhoto,
                                  ),
                                ),
                                selectedsDate: DateTime.now(),
                                selectedeDate: DateTime.now(),
                                location: "",
                                showBookmarked: false,
                              );
                              // return SaveUserTile(
                              //     snapshot.data![index], context);
                            },
                          );
                        }
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
