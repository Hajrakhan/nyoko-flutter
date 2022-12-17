import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget profilePic({required String url}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: CachedNetworkImage(
      imageUrl: url == '' ? 'https://via.placeholder.com/150' : url,
      imageBuilder: (context, imageProvider) => Container(
        height: 100,
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
            repeat: ImageRepeat.noRepeat,
          ),
          //rounded corners
          borderRadius: const BorderRadius.all(Radius.circular(50)),
        ),
      ),
      placeholder: (context, url) => Center(
        child: Shimmer.fromColors(
          baseColor: Colors.black,
          highlightColor: Colors.grey,
          child: Container(
            height: 100,
            width: 100,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(50)),
            ),
          ),
        ),
      ),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    ),
  );
}
