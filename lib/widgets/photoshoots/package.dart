import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:shimmer/shimmer.dart';

Widget packageCard({
  required String title,
  required String category,
  required String price,
  required String image,
  required String location,
  required Function() onPressed,
}) {
  return GestureDetector(
    onTap: onPressed,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: kCardsColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'packageImage$image',
            child: CachedNetworkImage(
              imageUrl: image,
              imageBuilder: (context, imageProvider) => Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              placeholder: (context, url) => Center(
                child: Shimmer.fromColors(
                  baseColor: Colors.black,
                  highlightColor: Colors.grey,
                  child: const SizedBox(
                    height: 150,
                    child: Icon(
                      Icons.image,
                      size: 50,
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              title,
              style: const TextStyle(
                color: kHeadingsAndLogosColor,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                fontFamily: kFontFamily,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  flex: 7,
                  child: Text(
                    category,
                    style: const TextStyle(
                        color: kBodyTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: kFontFamily,
                        letterSpacing: 1.2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.fitWidth,
                    child: Text(
                      price,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                          color: kBodyTextColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: kFontFamily,
                          letterSpacing: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 0),
          //Divider
          const Divider(
            color: kCardsColor,
            thickness: 1,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: kHeadingsAndLogosColor,
                ),
                const SizedBox(width: 10),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    location,
                    style: const TextStyle(
                        color: kHeadingsAndLogosColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                        letterSpacing: 1.2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}
