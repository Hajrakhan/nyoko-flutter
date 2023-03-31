import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/models/searchedUser.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SearchedUser extends StatelessWidget {
  final SearchedUserModel searched;
  final String? location;
  const SearchedUser({super.key, required this.searched, this.location});

  @override
  Widget build(BuildContext context) {
    var reviews = Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(searched.photographer!.id);
    //a container with rounded corners a background picture and a text with slightlu darken from bottom
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => PhotographerProfile(
                      id: searched.photographer!.id ?? 0,
                      location: location,
                      // id of the photographer bookingitems
                      packagesonSearch: [
                        for (var i in searched.bookingItems!) i.id ?? 0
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
            image: searched.photographer!.coverPhoto != null
                ? CachedNetworkImageProvider(
                    searched.photographer!.coverPhoto ?? '',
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
                top: 20,
                right: 20,
                child: Row(
                  children: const [
                    Icon(
                      Icons.bookmark_outline,
                      color: Colors.white,
                      size: 30,
                    ),
                  ],
                ),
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
                          image: searched.photographer!.profilePhoto != null
                              ? CachedNetworkImageProvider(
                                  searched.photographer!.profilePhoto ?? '',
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
                          '${searched.photographer!.firstName} ${searched.photographer!.lastName}',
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
                          'Min Price - ${searched.minPrice}',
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
                      '${searched.rating}',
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
