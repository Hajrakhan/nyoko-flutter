import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/functions/image_loader.dart';
import 'package:shimmer/shimmer.dart';

Widget profilePic({required String url, double? height, double? width}) {
  return imageLoader(
    url,
    height: height ?? 100,
    width: width ?? 100,
    fit: BoxFit.cover,
    borderRadius: [50, 50, 50, 50],
  );
}
