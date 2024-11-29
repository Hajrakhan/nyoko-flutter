import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

Widget imageLoader(String imageUrl,
    {double? width, double? height, BoxFit? fit, List<int>? borderRadius}) {
  String? fileName = imageUrl.split('/').last.split('?')[0];
  return CachedNetworkImage(
    imageUrl: imageUrl,
    httpHeaders: const {
      'Origin': 'https://stage.nyoko.com',
      'Access-Control-Allow-Origin': '*',
    },
    width: width,
    height: height,
    fit: fit ?? BoxFit.cover,
    imageBuilder: (context, imageProvider) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius?[0].toDouble() ?? 0),
          topRight: Radius.circular(borderRadius?[1].toDouble() ?? 0),
          bottomLeft: Radius.circular(borderRadius?[2].toDouble() ?? 0),
          bottomRight: Radius.circular(borderRadius?[3].toDouble() ?? 0),
        ),
        image: DecorationImage(
          image: imageProvider,
          fit: fit ?? BoxFit.cover,
        ),
      ),
    ),
    placeholder: (context, url) => Center(
      child: Shimmer.fromColors(
        baseColor: Colors.black,
        highlightColor: Colors.grey,
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          height: 200,
        ),
      ),
    ),
    errorWidget: (context, s, url) => Center(
      child: Shimmer.fromColors(
        baseColor: Colors.black,
        highlightColor: Colors.grey,
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          height: 200,
        ),
      ),
    ),
    cacheKey: fileName,
    cacheManager: customCacheManager,
  );
}

ImageProvider imageLoaderProvider(String imageUrl,
    {double? width, double? height}) {
  String? fileName = imageUrl.split('/').last.split('?')[0];
  return CachedNetworkImageProvider(
    imageUrl,
    cacheKey: fileName,
    maxHeight: height?.toInt(),
    maxWidth: width?.toInt(),
  );
}

final customCacheManager = CacheManager(
  Config(
    'imageCache',
    stalePeriod: const Duration(days: 1),
    maxNrOfCacheObjects: 200,
    repo: JsonCacheInfoRepository(databaseName: 'imageCache'),
    fileService: HttpFileService(),
  ),
);

String getImageName(String imageUrl) {
  return imageUrl.split('/').last.split('?')[0];
}
