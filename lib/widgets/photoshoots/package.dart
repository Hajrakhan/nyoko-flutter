import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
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
      margin: const EdgeInsets.symmetric(
          vertical: AlignmentConstants.spaceBetweenCards),
      decoration: BoxDecoration(
          color: ColorConsts.kCardsColor,
          borderRadius: BorderRadius.circular(AlignmentConstants.borderRadius)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'packageImage$image',
            child: CachedNetworkImage(
              imageUrl: image,
              imageBuilder: (context, imageProvider) => Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(7),
                    topRight: Radius.circular(7),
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
                    height: 200,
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    title.capitalize(),
                    style: const TextStyle(
                      color: ColorConsts.kHeadingsAndLogosColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: kFontFamily,
                    ),
                  ),
                ),
              ),
              Container(
                width: 150,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: ColorConsts.kCancelButtonColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      location.length > 15
                          ? '${location.substring(0, 15)}...'
                          : location,
                      style: const TextStyle(
                          color: ColorConsts.kBodyTextColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: kFontFamily,
                          overflow: TextOverflow.ellipsis),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  flex: 7,
                  child: Text(
                    category,
                    style: const TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                        overflow: TextOverflow.ellipsis),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  price.replaceAllMapped(
                    RegExp(r'QAR(\d+)'),
                    (match) => 'QAR ${match.group(1)}',
                  ),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}
