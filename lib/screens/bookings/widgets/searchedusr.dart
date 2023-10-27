import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:provider/provider.dart';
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
  bool bookmarkLoading = false;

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
        height: 230,
        margin: const EdgeInsets.only(bottom: 20),
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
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
            borderRadius: BorderRadius.circular(20),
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
                      Provider.of<UserP>(context, listen: false)
                          .saveUserData(widget.searched.photographer!.id ?? 0)
                          .then((value) => {
                                if (value == 200)
                                  {
                                    setState(() {
                                      widget.searched.isBookmarked =
                                          !widget.searched.isBookmarked!;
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
                                Icons.bookmark,
                                size: 30,
                                color: ColorConsts.kHeadingsAndLogosColor,
                              )
                            : const Icon(
                                Icons.bookmark_border,
                                size: 30,
                                color: ColorConsts.kHeadingsAndLogosColor,
                              )),
              ),
              Positioned(
                bottom: 20,
                left: 10,
                child: Row(
                  children: [
                    //profile picture
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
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
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.searched.photographer!.firstName} ${widget.searched.photographer!.lastName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Text(
                          'Min Price - ${widget.searched.minPrice}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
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
                right: 20,
                child: Row(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
