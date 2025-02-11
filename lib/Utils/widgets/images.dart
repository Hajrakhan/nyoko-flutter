import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

getCachedImage(url) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(7),
    child: CachedNetworkImage(imageUrl: url, fit: BoxFit.cover),
  );
}
