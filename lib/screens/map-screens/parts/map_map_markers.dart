part of 'package:qpc/screens/map-screens/map-map.dart';

extension _HomeScreenMapMarkers on _HomeScreenMapState {
  Future<void> _loadCustomMarker() async {
    await _prepareCategoryIcons();
  }

  Future<void> _prepareCategoryIcons() async {
    for (final category in controller.mapLocationCategories) {
      if (category.name != null && category.icon != null) {
        final categoryName = category.name!.toLowerCase();
        _categoryIconCache[categoryName] = await _createCategoryIcon(
          icon: category.icon!,
        );
      }
    }
  }

  Future<BitmapDescriptor> _createCategoryIcon({
    required String icon,
    double targetWidth = 54,
  }) async {
    try {
      final String assetPath = 'assets/map-icons/$icon';
      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image originalImage = frameInfo.image;

      final double aspectRatio = originalImage.width / originalImage.height;
      final double targetHeight = targetWidth / aspectRatio;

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
        Rect.fromLTWH(0, 0, targetWidth, targetHeight),
        paint,
      );

      final ui.Image resized = await recorder
          .endRecording()
          .toImage(targetWidth.toInt(), targetHeight.toInt());
      final ByteData? resizedBytes =
          await resized.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.fromBytes(resizedBytes!.buffer.asUint8List());
    } catch (e) {
      print('❌ Error loading category icon: $e');
      return BitmapDescriptor.defaultMarker;
    }
  }

  List<ExploreLocation> _getVisibleLocations(
      List<ExploreLocation> allLocations) {
    if (_visibleBounds == null) {
      return allLocations;
    }

    return allLocations.where((location) {
      final lat = location.latitude;
      final lng = location.longitude;

      return lat >= _visibleBounds!.southwest.latitude &&
          lat <= _visibleBounds!.northeast.latitude &&
          lng >= _visibleBounds!.southwest.longitude &&
          lng <= _visibleBounds!.northeast.longitude;
    }).toList();
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    if (controller.showHeatmap.value) return {};

    final visibleLocations = _getVisibleLocations(locations);

    return visibleLocations.asMap().entries.map((entry) {
      final location = entry.value;
      final zoom = controller.currentZoom.value;
      final showPlaceName = zoom >= MapController.placeNameZoomThreshold;

      final BitmapDescriptor markerIcon = showPlaceName
          ? _getPlaceNameIcon(location)
          : _getCategoryIcon(location);

      return Marker(
        markerId: MarkerId('marker_${entry.key}_${location.id}'),
        position: LatLng(location.latitude, location.longitude),
        icon: markerIcon,
        onTap: () => _onLocationSelected(location),
      );
    }).toSet();
  }

  Set<Heatmap> _buildHeatmaps() {
    if (!controller.showHeatmap.value || controller.heatmapPoints.isEmpty) {
      return {};
    }

    final List<WeightedLatLng> weightedPoints = [];
    for (final point in controller.heatmapPoints) {
      final int pointCount = (point.intensity * 25).round().clamp(1, 25);
      for (int i = 0; i < pointCount; i++) {
        weightedPoints.add(WeightedLatLng(point.center));
      }
    }

    final int radius = switch (defaultTargetPlatform) {
      TargetPlatform.android => 50,
      TargetPlatform.iOS => 60,
      _ => 50,
    };

    return {
      Heatmap(
        heatmapId: const HeatmapId('locations_heatmap'),
        data: weightedPoints,
        gradient: const HeatmapGradient(<HeatmapGradientColor>[
          HeatmapGradientColor(Color.fromRGBO(112, 196, 188, 0.0), 0.0),
          HeatmapGradientColor(Color.fromRGBO(112, 196, 188, 1.0), 0.2),
          HeatmapGradientColor(Color.fromRGBO(255, 255, 0, 1.0), 0.5),
          HeatmapGradientColor(Color.fromRGBO(0, 255, 0, 1.0), 0.7),
          HeatmapGradientColor(Color.fromARGB(255, 255, 0, 0), 1.0),
        ]),
        maxIntensity: 1,
        radius: HeatmapRadius.fromPixels(radius),
      ),
    };
  }

  BitmapDescriptor _getPlaceNameIcon(ExploreLocation location) {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;
    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;

    if (!_placeNameIconCache.containsKey(cacheKey)) {
      _buildPlaceNameIcon(location).then((icon) {
        if (mounted) {
          final _ = controller.mapLocations.length;
          _safeSetState(() {});
        }
      });
    }

    return _placeNameIconCache[cacheKey] ?? BitmapDescriptor.defaultMarker;
  }

  BitmapDescriptor _getCategoryIcon(ExploreLocation location) {
    if (location.category?.name != null && location.category?.icon != null) {
      final categoryName = location.category!.name!.toLowerCase();
      final cachedIcon = _categoryIconCache[categoryName];
      if (cachedIcon != null) {
        return cachedIcon;
      }
      _loadCategoryIconForLocation(location);
    }
    return BitmapDescriptor.defaultMarker;
  }

  void _loadCategoryIconForLocation(ExploreLocation location) {
    if (location.category?.name == null || location.category?.icon == null) {
      return;
    }

    final categoryName = location.category!.name!.toLowerCase();
    if (_categoryIconCache.containsKey(categoryName) ||
        _loadingCategoryIcons.contains(categoryName)) {
      return;
    }

    _loadingCategoryIcons.add(categoryName);
    _createCategoryIcon(icon: location.category!.icon!).then((icon) {
      if (mounted) {
        _categoryIconCache[categoryName] = icon;
        _loadingCategoryIcons.remove(categoryName);
        final _ = controller.mapLocations.length;
        _safeSetState(() {});
      }
    }).catchError((e) {
      _loadingCategoryIcons.remove(categoryName);
      print('Error loading category icon for ${location.category!.name}: $e');
    });
  }

  void _preGeneratePlaceNameIcons() {
    final visibleLocations = _getVisibleLocations(controller.mapLocations);

    for (final location in visibleLocations) {
      final placeName = location.name;
      final categoryIcon = location.category?.icon;
      final cacheKey =
          categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;

      if (!_placeNameIconCache.containsKey(cacheKey)) {
        _buildPlaceNameIcon(location).then((icon) {
          if (mounted) {
            final _ = controller.mapLocations.length;
            _safeSetState(() {});
          }
        });
      }
    }
  }

  void _preGenerateCategoryIcons() {
    for (final location in controller.mapLocations) {
      if (location.category?.name != null && location.category?.icon != null) {
        final categoryName = location.category!.name!.toLowerCase();
        if (!_categoryIconCache.containsKey(categoryName) &&
            !_loadingCategoryIcons.contains(categoryName)) {
          _loadingCategoryIcons.add(categoryName);
          _createCategoryIconForLocation(location).then((icon) {
            _loadingCategoryIcons.remove(categoryName);
            if (mounted) {
              final _ = controller.mapLocations.length;
              _safeSetState(() {});
            }
          }).catchError((e) {
            _loadingCategoryIcons.remove(categoryName);
            print(
                'Error pre-generating category icon for ${location.category!.name}: $e');
          });
        }
      }
    }
  }

  Future<BitmapDescriptor> _createCategoryIconForLocation(
      ExploreLocation location) async {
    if (location.category?.name == null || location.category?.icon == null) {
      return BitmapDescriptor.defaultMarker;
    }

    final categoryName = location.category!.name!.toLowerCase();
    if (_categoryIconCache.containsKey(categoryName)) {
      return _categoryIconCache[categoryName]!;
    }

    final icon = location.category!.icon!;
    final uiIcon = await _createCategoryIcon(icon: icon);
    _categoryIconCache[categoryName] = uiIcon;
    return uiIcon;
  }

  Future<BitmapDescriptor> _buildPlaceNameIcon(ExploreLocation location) async {
    final placeName = location.name;
    final categoryIcon = location.category?.icon;

    final cacheKey =
        categoryIcon != null ? '${placeName}_${categoryIcon}' : placeName;
    if (_placeNameIconCache.containsKey(cacheKey)) {
      return _placeNameIconCache[cacheKey]!;
    }

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    ui.Image? categoryImage;
    if (categoryIcon != null) {
      try {
        final String assetPath = 'assets/map-icons/$categoryIcon';
        final ByteData iconData = await rootBundle.load(assetPath);
        final Uint8List bytes = iconData.buffer.asUint8List();
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frameInfo = await codec.getNextFrame();
        categoryImage = frameInfo.image;
      } catch (e) {
        print('Error loading category icon for place name: $e');
      }
    }

    const double iconSize = 80.0;
    const double iconPadding = 10.0;
    const double verticalPadding = 8.0;
    const double horizontalPadding = 12.0;

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: placeName,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final double textWidth = textPainter.width;
    final double textHeight = textPainter.height;

    double drawWidth = 0, drawHeight = 0;
    if (categoryImage != null) {
      final double aspectRatio =
          categoryImage.width.toDouble() / categoryImage.height.toDouble();

      if (aspectRatio > 1) {
        drawWidth = iconSize;
        drawHeight = iconSize / aspectRatio;
      } else {
        drawWidth = iconSize * aspectRatio;
        drawHeight = iconSize;
      }
    }

    final double totalContentWidth =
        (categoryImage != null ? drawWidth + iconPadding : 0) + textWidth;
    final double contentHeight = max(drawHeight, textHeight);
    final double iconWidth = totalContentWidth + (horizontalPadding * 2);
    final double iconHeight = contentHeight + (verticalPadding * 2);

    if (categoryImage != null) {
      final double iconX = horizontalPadding;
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

    final double textX = horizontalPadding +
        (categoryImage != null ? drawWidth + iconPadding : 0);
    final double textY = (iconHeight - textHeight) / 2;
    textPainter.paint(canvas, Offset(textX, textY));

    final ui.Image img = await recorder.endRecording().toImage(
          iconWidth.toInt(),
          iconHeight.toInt(),
        );
    final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
    final BitmapDescriptor bitmap =
        BitmapDescriptor.fromBytes(data!.buffer.asUint8List());

    categoryImage?.dispose();
    _placeNameIconCache[cacheKey] = bitmap;

    return bitmap;
  }
}
