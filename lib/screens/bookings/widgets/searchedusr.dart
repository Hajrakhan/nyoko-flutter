import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/search.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

class SearchedUser extends StatefulWidget {
  final SearchedUserModel searched;
  final DateTime selectedsDate;
  final DateTime selectedeDate;
  final String? location;
  final bool? showBookmarked;

  const SearchedUser(
      {super.key,
      required this.searched,
      this.location,
      required this.selectedsDate,
      required this.selectedeDate,
      this.showBookmarked});

  @override
  State<SearchedUser> createState() => _SearchedUserState();
}

class _SearchedUserState extends State<SearchedUser> {
  int? saveUserList;
  @override
  void initState() {
    widget.searched.isBookmarked = Provider.of<SearchP>(context, listen: false)
        .savedUsers!
        .contains(widget.searched.photographer!.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //a container with rounded corners a background picture and a text with slightlu darken from bottom
    return GestureDetector(
      onTap: () async {
        print(widget.searched.photographer!.id);
        PersistentNavBarNavigator.pushNewScreen(context,
            screen: PhotographerProfile(id: widget.searched.photographer!.id!));

        // GoRouter.of(context).push(
        //   '/photographer-profile/${widget.searched.photographer!.id ?? 0}',
        //   extra: {
        //     "location": widget.location,
        //   },
        // );
        // setState(() {});
      },
      child: Container(
        height: 290,
        color: ColorConsts.kBackgroundColor,
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Stack(
          children: [
            //image
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                  height: 228,
                  margin: const EdgeInsets.only(bottom: 20),
                  width: MediaQuery.of(context).size.width * 0.9,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    gradient: LinearGradient(
                      begin: Alignment.bottomRight,
                      colors: [
                        Colors.black.withOpacity(.8),
                        Colors.black.withOpacity(.2),
                      ],
                    ),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: widget.searched.photographer!.coverPhoto ??
                        "https://picsum.photos/250?image=9",
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.black,
                        highlightColor: Colors.grey,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          height: 200,
                        ),
                      ),
                    ),
                    errorWidget: (context, s, url) => Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.black,
                        highlightColor: Colors.grey,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          height: 200,
                        ),
                      ),
                    ),
                  )),
            ),
            //bookmark sign
            Positioned(
              top: 10,
              right: 10,
              child: InkWell(
                  onTap: () {
                    Provider.of<UserP>(context, listen: false)
                        .saveUserData(widget.searched.photographer!.id ?? 0)
                        .then((value) => {
                              if (value == 201)
                                {
                                  setState(() {
                                    widget.searched.isBookmarked = true;
                                  })
                                }
                              else
                                {
                                  setState(() {
                                    widget.searched.isBookmarked = false;
                                  })
                                }
                            });
                  },
                  child: widget.searched.isBookmarked!
                      ? const Icon(
                          Icons.favorite,
                          size: 30,
                          weight: 0.1,
                          color: ColorConsts.kCancelButtonColor,
                        )
                      : const Icon(
                          Icons.favorite_border,
                          size: 27,
                          weight: 0.1,
                          grade: 0.1,
                          color: ColorConsts.kBodyTextColor,
                        )),
            ),
            //profile picture

            Positioned(
              bottom: 5,
              left: 0,
              child: Row(
                children: [
                  Container(
                    height: 84,
                    width: 84,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(42),
                      border: Border.all(
                        color: ColorConsts.kCardsColor,
                        width: 1,
                      ),
                      image: DecorationImage(
                        image: widget.searched.photographer!.profilePhoto !=
                                null
                            ? CachedNetworkImageProvider(
                                widget.searched.photographer!.profilePhoto ??
                                    '',
                              )
                            : const CachedNetworkImageProvider(
                                'https://picsum.photos/250?image=9',
                              ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            //name
            Positioned(
              bottom: 12,
              left: 95,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'${widget.searched.photographer!.firstName}'.capitalize()} ${'${widget.searched.photographer!.lastName}'.capitalize()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  Row(
                    children: [
                      Text(
                        CommonFunctions.formatPrice(
                            '${widget.searched.minPrice}'),
                        style: const TextStyle(
                          color: ColorConsts.kBodyTextColor,
                          fontSize: 12.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            //bottom right corner for rating
            Positioned(
              bottom: 20,
              right: 10,
              child: Row(
                children: [
                  Text(
                    //total rating and avrage rating
                    widget.searched.rating == null
                        ? '0.0'
                        : '${widget.searched.rating}',
                    style: const TextStyle(
                        color: ColorConsts.kHeadingsAndLogosColor,
                        fontSize: 12,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w300),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  const Icon(
                    Icons.star_border_outlined,
                    color: Color(0xffFF9500),
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
