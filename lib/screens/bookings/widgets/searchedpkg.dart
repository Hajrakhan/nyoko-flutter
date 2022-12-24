import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/models/searched.dart';
import 'package:shimmer/shimmer.dart';

class SearchedPackage extends StatelessWidget {
  final SearchedModel searched;
  const SearchedPackage({super.key, required this.searched});

  @override
  Widget build(BuildContext context) {
    //a container with rounded corners a background picture and a text with slightlu darken from bottom
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/photographer');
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
                    SizedBox(
                      height: 10,
                    ),
                    Text(
                      '${searched.bookingitem.catagoryId} - ${searched.bookingitem.price}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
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
                    Icon(
                      Icons.star,
                      color: Colors.yellow,
                      size: 20,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      searched.rating.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                      ),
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
