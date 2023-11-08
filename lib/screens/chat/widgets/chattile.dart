import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget chatTile(
    {required String title,
    required String subtitle,
    required String time,
    required String image,
    required bool isSeen,
    required Function onTap}) {
  return ListTile(
    onTap: () => onTap(),
    selected: isSeen ? false : true,
    selectedTileColor: ColorConsts.kCardsColor.withOpacity(0.2),
    contentPadding: const EdgeInsets.symmetric(
        vertical: AlignmentConstants.spaceBetweenCards, horizontal: 0),
    leading: image == '' || image == 'null'
        ? const CircleAvatar(
            radius: 30,
            backgroundColor: ColorConsts.kCardsColor,
            child: Icon(
              Icons.person,
              color: Colors.black,
              size: 30,
            ),
          )
        : Hero(
            tag: 'chatImage$image',
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                width: 60,
                height: 60,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    color: Colors.grey,
                    width: 60,
                    height: 60,
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            title,
            style: const TextStyle(
              color: ColorConsts.kHeadingsAndLogosColor,
              fontSize: 18,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        Text(
          time,
          style: TextStyle(
            color: ColorConsts.kBodyTextColor,
            fontSize: 14,
            fontWeight: isSeen ? FontWeight.normal : FontWeight.bold,
          ),
        ),
      ],
    ),
    subtitle: Text(subtitle,
        maxLines: 2,
        softWrap: true,
        style: TextStyle(
          color: ColorConsts.kBodyTextColor,
          fontSize: 14,
          fontWeight: isSeen ? FontWeight.normal : FontWeight.bold,
        ),
        overflow: TextOverflow.ellipsis),
  );
}
