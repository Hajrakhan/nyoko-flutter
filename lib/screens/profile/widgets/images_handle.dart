import 'package:flutter/material.dart';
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
        Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            image: DecorationImage(
              image: bgImage == ''
                  ? const NetworkImage('https://via.placeholder.com/150')
                  : NetworkImage(bgImage),
              fit: BoxFit.cover,
              repeat: ImageRepeat.noRepeat,
              //darken the image
              opacity: 0.9,
              colorFilter: const ColorFilter.mode(
                Colors.black54,
                BlendMode.darken,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: 0,
          child: Container(
            height: 100,
            width: 100,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              image: DecorationImage(
                image: ppImage == ''
                    ? const NetworkImage('https://via.placeholder.com/150')
                    : NetworkImage(ppImage),
                fit: BoxFit.cover,
                repeat: ImageRepeat.noRepeat,
              ),
              //rounded corners
              borderRadius: const BorderRadius.all(Radius.circular(50)),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget shimmerbgandPP() {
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
