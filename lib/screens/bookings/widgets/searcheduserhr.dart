import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SearchedUserHorizontal extends StatefulWidget {
  final SearchedUserModel searched;
  final DateTime selectedsDate;
  final DateTime selectedeDate;
  final String? location;

  const SearchedUserHorizontal(
      {super.key,
      required this.searched,
      this.location,
      required this.selectedsDate,
      required this.selectedeDate});

  @override
  State<SearchedUserHorizontal> createState() => _SearchedUserHorizontalState();
}

class _SearchedUserHorizontalState extends State<SearchedUserHorizontal> {
  @override
  Widget build(BuildContext context) {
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
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Flex(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          direction: Axis.horizontal,
          children: [
            Flexible(
              flex: 2,
              child: Stack(children: [
                Container(
                  height: 130,
                  margin: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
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
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.bottomRight,
                        colors: [
                          Colors.black.withOpacity(0.5),
                          Colors.black.withOpacity(0.2),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 2,
                  left: 2,
                  child: InkWell(
                    onTap: () async {
                      Provider.of<UserP>(context, listen: false)
                          .saveUserData(widget.searched.photographer!.id ?? 0)
                          .then((value) => {
                                if (value == 201)
                                  {
                                    setState(() {
                                      widget.searched.isBookmarked = true;
                                    })
                                  }
                                else if (value == 200)
                                  {
                                    setState(() {
                                      widget.searched.isBookmarked = false;
                                    })
                                  }
                              });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: widget.searched.isBookmarked == true
                          ? const Icon(
                              Icons.bookmark,
                              color: ColorConsts.kCancelButtonColor,
                              size: 20,
                            )
                          : const Icon(
                              Icons.bookmark_border_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ),
              ]),
            ),
            Flexible(
                flex: 3,
                fit: FlexFit.tight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                '${widget.searched.photographer!.firstName} ${widget.searched.photographer!.lastName}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.yellow,
                                  size: 20,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  //total rating and avrage rating
                                  '${widget.searched.rating}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 50,
                        child: Text(
                          '${widget.searched.photographer!.about}',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  Expanded(
                                    child: Text(
                                      widget.searched.photographer!
                                                  .homeLocation ==
                                              ''
                                          ? "Not Available"
                                          : widget.searched.photographer!
                                              .homeLocation!,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontFamily: kFontFamily,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Min',
                                    style: TextStyle(
                                      color: Colors.white,
                                      overflow: TextOverflow.ellipsis,
                                      fontSize: 12.6,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '-${widget.searched.minPrice}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.6,
                                      fontFamily: kFontFamily,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ))
          ],
        ),
      ),
    );
  }
}
