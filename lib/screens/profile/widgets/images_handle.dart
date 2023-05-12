import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:nyoko/Utils/cache.dart';
import 'package:shimmer/shimmer.dart';

Widget bgAndPP({
  required String bgImage,
  required String ppImage,
}) {
  return Container(
    height: 150,
    width: double.infinity,
    decoration: const BoxDecoration(
      //rounded corners
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child:
        //background image and profile image on bottom left corner half clipped
        Stack(
      clipBehavior: Clip.none,
      children: [
        CachedNetworkImage(
          imageUrl: bgImage == '' ? 'https://via.placeholder.com/150' : bgImage,
          cacheManager: DefaultCacheManager(),
          imageBuilder: (context, imageProvider) => Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
                repeat: ImageRepeat.noRepeat,
              ),
              //rounded corners
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
          placeholder: (context, url) => Center(
            child: Shimmer.fromColors(
              baseColor: Colors.black,
              highlightColor: Colors.grey,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  color: Colors.white,
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error),
        ),
        Positioned(
          bottom: -50,
          left: 0,
          child: CachedNetworkImage(
            imageUrl:
                ppImage == '' ? 'https://via.placeholder.com/150' : ppImage,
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
        ),
      ],
    ),
  );
}

Widget shimmerbgandPP() {
  // The shimmer widget is the background of the card
  return Container(
    height: 150,
    width: double.infinity,
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // The shimmer widget is the background of the card
        Shimmer.fromColors(
          baseColor: Colors.black,
          highlightColor: Colors.grey,
          child: Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              color: Colors.white,
            ),
          ),
        ),
        // The shimmer widget is the background of the profile picture
        Positioned(
          bottom: -50,
          left: 0,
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
      ],
    ),
  );
}
