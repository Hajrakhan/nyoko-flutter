import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/common_functions.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

class SearchedUser extends StatefulWidget {
  final SearchedUserModel searched;
  final DateTime selectedsDate;
  final DateTime selectedeDate;
  final String? location;

  const SearchedUser(
      {super.key,
      required this.searched,
      this.location,
      required this.selectedsDate,
      required this.selectedeDate});

  @override
  State<SearchedUser> createState() => _SearchedUserState();
}

class _SearchedUserState extends State<SearchedUser> {
  @override
  Widget build(BuildContext context) {
    bool bookmarkLoading = widget.searched.isBookmarked!;

    var reviews = Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(widget.searched.photographer!.id);
    //a container with rounded corners a background picture and a text with slightlu darken from bottom
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => PhotographerProfile(
                      id: widget.searched.photographer!.id ?? 0,
                      location: widget.location,
                      selectedsDate: widget.selectedsDate,
                      selectedeDate: widget.selectedeDate,
                      // id of the photographer bookingitems
                      packagesonSearch: [
                        for (var i in widget.searched.bookingItems!) i.id ?? 0
                      ],
                    )));
      },
      child: Container(
        height: 290,
        color: ColorConsts.kBackgroundColor,
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Stack(
          children: [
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
                  image: DecorationImage(
                    image: widget.searched.photographer!.coverPhoto != null
                        ? CachedNetworkImageProvider(
                            widget.searched.photographer!.coverPhoto ?? '',
                          )
                        : const CachedNetworkImageProvider(
                            'https://picsum.photos/250?image=9',
                          ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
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
                  child: Stack(
                    children: [
                      // top right corner for three dots and favourite
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton(
                            onPressed: () {
                              print('is oressed');
                              Provider.of<UserP>(context, listen: false)
                                  .saveUserData(
                                      widget.searched.photographer!.id ?? 0)
                                  .then((value) => {
                                        if (value == 201)
                                          {
                                            setState(() {
                                              widget.searched.isBookmarked =
                                                  !widget
                                                      .searched.isBookmarked!;
                                              print(
                                                  widget.searched.isBookmarked);
                                            })
                                          }
                                      });
                            },
                            icon: bookmarkLoading
                                ? Shimmer.fromColors(
                                    baseColor: Colors.grey,
                                    highlightColor: Colors.white,
                                    child: const Icon(
                                      Icons.bookmark_border,
                                      size: 30,
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ))
                                : widget.searched.isBookmarked!
                                    ? const Icon(
                                        Icons.favorite,
                                        size: 30,
                                        weight: 0.1,
                                        color: ColorConsts.kCardsColor,
                                      )
                                    : const Icon(
                                        Icons.favorite_border,
                                        size: 27,
                                        weight: 0.1,
                                        grade: 0.1,
                                        color: ColorConsts.kBodyTextColor,
                                      )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 5,
              left: 0,
              child: Row(
                children: [
                  //profile picture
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
            Positioned(
              bottom: 20,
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
