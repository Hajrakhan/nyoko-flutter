import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/models/searched.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/reviewsp.dart';
import 'package:nyoko/screens/bookings/photographer.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SearchedPackage extends StatelessWidget {
  final SearchedModel searched;
  const SearchedPackage({super.key, required this.searched});

  @override
  Widget build(BuildContext context) {
    var reviews = Provider.of<ReviewsProvider>(context, listen: false)
        .fetchReviewsCountandAvrage(searched.bookingitem.photographerId);
    //a container with rounded corners a background picture and a text with slightlu darken from bottom
    return GestureDetector(
      onTap: () {
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: PhotographerProfile(
            id: searched.bookingitem.photographerId ?? 0,
          ),
          withNavBar: true,
          pageTransitionAnimation: PageTransitionAnimation.cupertino,
        );
      },
      child: Container(
        height: 230,
        margin: const EdgeInsets.only(bottom: 20),
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: searched.bookingitem.coverImage != null
                ? CachedNetworkImageProvider(
                    searched.bookingitem.coverImage!,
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
                      Icons.favorite_border,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      searched.bookingitem.name ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    FutureBuilder(
                      future: Provider.of<PackageProvider>(context,
                              listen: false)
                          .getCatagoryById(searched.bookingitem.catagoryId!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Shimmer.fromColors(
                            baseColor: Colors.white,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 20,
                              width: 50,
                              color: Colors.transparent,
                            ),
                          );
                        } else {
                          return Text(
                            '${snapshot.data?.name} - ${searched.bookingitem.price}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          );
                        }
                      },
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
                    FutureBuilder(
                      future: reviews,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Shimmer.fromColors(
                            baseColor: Colors.white,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 20,
                              width: 50,
                              color: Colors.transparent,
                            ),
                          );
                        } else {
                          if (snapshot.data == null) {
                            return const Text(
                              '0.0',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            );
                          } else {
                            return Text(
                              //total rating and avrage rating
                              '${snapshot.data?[0]} (${snapshot.data?[1]})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            );
                          }
                        }
                      },
                    ),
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
