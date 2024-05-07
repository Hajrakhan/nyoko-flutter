import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';

Widget featuredImage(String image, double rating) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
    child: Card(
      color: ColorConsts.kCardsColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(image),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('John Doe',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: List.generate(5, (index) {
                        if (index < rating.floor()) {
                          return const Icon(Icons.star,
                              color: Colors.yellow, size: 16);
                        } else if (index == rating.floor() && rating % 1 > 0) {
                          return const Icon(Icons.star_half,
                              color: Colors.yellow, size: 16);
                        } else {
                          return const Icon(Icons.star_border,
                              color: Colors.yellow, size: 16);
                        }
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          CachedNetworkImage(
            imageUrl: image,
            fit: BoxFit.cover,
            height: 200,
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Nairobi, Kenya'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
