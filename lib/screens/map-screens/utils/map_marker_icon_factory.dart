import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:qap/not-used-screen/homescreen/models/map-location-category.dart';
import 'package:qap/not-used-screen/homescreen/models/mapLocation.dart';

typedef MarkerIconCallback = void Function();

class MapMarkerIconFactory {
  MapMarkerIconFactory({
    this.categoryIconWidth = 54,
    this.placeNameTextStyle = const TextStyle(
      color: Colors.white,
      fontSize: 32,
      fontWeight: FontWeight.bold,
    ),
    this.placeNameIconPadding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
    this.placeNameIconSize = 80,
  });

  final double categoryIconWidth;
  final TextStyle placeNameTextStyle;
  final EdgeInsets placeNameIconPadding;
  final double placeNameIconSize;

  final Map<String, BitmapDescriptor> _categoryIconCache = {};
  final Map<String, BitmapDescriptor> _placeNameIconCache = {};
  final Set<String> _loadingCategoryIcons = {};

  Future<void> preloadCategoryIcons(
      List<MapLocationCategory> categories) async {
    for (final category in categories) {
      if (category.name == null || category.icon == null) continue;
      final cacheKey = category.name!.toLowerCase();
      if (_categoryIconCache.containsKey(cacheKey)) continue;
      _categoryIconCache[cacheKey] =
          await _createCategoryIcon(icon: category.icon!);
    }
  }

  BitmapDescriptor getCategoryIcon(
    ExploreLocation location, {
    MarkerIconCallback? onIconReady,
    BitmapDescriptor? fallback,
  }) {
    final category = location.category;
    if (category?.name == null || category?.icon == null) {
      return fallback ?? BitmapDescriptor.defaultMarker;
    }

    final cacheKey = category!.name!.toLowerCase();
    final cachedIcon = _categoryIconCache[cacheKey];
    if (cachedIcon != null) {
      return cachedIcon;
    }

    if (!_loadingCategoryIcons.contains(cacheKey)) {
      _loadingCategoryIcons.add(cacheKey);
      _createCategoryIcon(icon: category.icon!).then((icon) {
        _categoryIconCache[cacheKey] = icon;
        _loadingCategoryIcons.remove(cacheKey);
        onIconReady?.call();
      }).catchError((_) {
        _loadingCategoryIcons.remove(cacheKey);
      });
    }

    return fallback ?? BitmapDescriptor.defaultMarker;
  }

  void prefetchCategoryIcon(
    ExploreLocation location, {
    MarkerIconCallback? onIconReady,
  }) {
    getCategoryIcon(location, onIconReady: onIconReady);
  }

  BitmapDescriptor getPlaceNameIcon(
    ExploreLocation location, {
    MarkerIconCallback? onIconReady,
    BitmapDescriptor? fallback,
  }) {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;
    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;

    if (_placeNameIconCache.containsKey(cacheKey)) {
      return _placeNameIconCache[cacheKey]!;
    }

    _buildPlaceNameIcon(location).then((icon) {
      _placeNameIconCache[cacheKey] = icon;
      onIconReady?.call();
    }).catchError((_) {});

    return fallback ?? BitmapDescriptor.defaultMarker;
  }

  void prefetchPlaceNameIcon(
    ExploreLocation location, {
    MarkerIconCallback? onIconReady,
  }) {
    getPlaceNameIcon(location, onIconReady: onIconReady);
  }

  Future<BitmapDescriptor> _createCategoryIcon({
    required String icon,
  }) async {
    try {
      final String assetPath = 'assets/map-icons/$icon';
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image originalImage = frameInfo.image;

      final double aspectRatio = originalImage.width / originalImage.height;
      final double targetHeight = categoryIconWidth / aspectRatio;

      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      final Paint paint = Paint()..isAntiAlias = true;

      canvas.drawImageRect(
        originalImage,
        Rect.fromLTWH(
          0,
          0,
          originalImage.width.toDouble(),
          originalImage.height.toDouble(),
        ),
        Rect.fromLTWH(0, 0, categoryIconWidth, targetHeight),
        paint,
      );

      final ui.Image resized = await recorder
          .endRecording()
          .toImage(categoryIconWidth.toInt(), targetHeight.toInt());
      final ByteData? resizedBytes =
          await resized.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.fromBytes(resizedBytes!.buffer.asUint8List());
    } catch (_) {
      return BitmapDescriptor.defaultMarker;
    }
  }

  Future<BitmapDescriptor> _buildPlaceNameIcon(ExploreLocation location) async {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;
    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;
    if (_placeNameIconCache.containsKey(cacheKey)) {
      return _placeNameIconCache[cacheKey]!;
    }

    ui.Image? categoryImage;
    if (categoryIcon != null) {
      try {
        final String assetPath = 'assets/map-icons/$categoryIcon';
        final ByteData iconData = await rootBundle.load(assetPath);
        final Uint8List bytes = iconData.buffer.asUint8List();
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frameInfo = await codec.getNextFrame();
        categoryImage = frameInfo.image;
      } catch (_) {
        categoryImage = null;
      }
    }

    const double iconPadding = 10.0;
    final double textWidth = _measureTextWidth(placeName);
    final double textHeight = placeNameTextStyle.fontSize ?? 32;

    double drawWidth = 0, drawHeight = 0;
    if (categoryImage != null) {
      final double aspectRatio =
          categoryImage.width.toDouble() / categoryImage.height.toDouble();

      if (aspectRatio > 1) {
        drawWidth = placeNameIconSize;
        drawHeight = placeNameIconSize / aspectRatio;
      } else {
        drawWidth = placeNameIconSize * aspectRatio;
        drawHeight = placeNameIconSize;
      }
    }

    final double totalContentWidth =
        (categoryImage != null ? drawWidth + iconPadding : 0) + textWidth;
    final double contentHeight = max(drawHeight, textHeight);
    final double iconWidth =
        totalContentWidth + (placeNameIconPadding.horizontal);
    final double iconHeight = contentHeight + (placeNameIconPadding.vertical);

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    if (categoryImage != null) {
      final double iconX = placeNameIconPadding.left;
      final double iconY = (iconHeight - drawHeight) / 2;

      canvas.drawImageRect(
        categoryImage,
        Rect.fromLTWH(
          0,
          0,
          categoryImage.width.toDouble(),
          categoryImage.height.toDouble(),
        ),
        Rect.fromLTWH(iconX, iconY, drawWidth, drawHeight),
        Paint(),
      );
    }

    final double textX = placeNameIconPadding.left +
        (categoryImage != null ? drawWidth + iconPadding : 0);
    final double textY = (iconHeight - textHeight) / 2;
    final textSpan = TextSpan(text: placeName, style: placeNameTextStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(textX, textY));

    final ui.Image img = await recorder.endRecording().toImage(
          iconWidth.toInt(),
          iconHeight.toInt(),
        );
    final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
    final BitmapDescriptor bitmap =
        BitmapDescriptor.fromBytes(data!.buffer.asUint8List());

    categoryImage?.dispose();
    return bitmap;
  }

  double _measureTextWidth(String text) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: placeNameTextStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    return textPainter.width;
  }
}
