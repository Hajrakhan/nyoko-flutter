import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:shimmer/shimmer.dart';

Widget coverPic({required String url}) {
  return CachedNetworkImage(
    imageUrl: url == '' ? 'https://via.placeholder.com/150' : url,
    imageBuilder: (context, imageProvider) => Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: imageProvider,
          fit: BoxFit.cover,
          repeat: ImageRepeat.noRepeat,
        ),
        //rounded corners
        borderRadius: const BorderRadius.all(
            Radius.circular(AlignmentConstants.borderRadius)),
      ),
    ),
    placeholder: (context, url) => Center(
      child: Shimmer.fromColors(
        baseColor: Colors.black,
        highlightColor: Colors.grey,
        child: Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(
                Radius.circular(AlignmentConstants.borderRadius)),
            color: Colors.white,
          ),
        ),
      ),
    ),
    errorWidget: (context, url, error) => const Icon(Icons.error),
  );
}
