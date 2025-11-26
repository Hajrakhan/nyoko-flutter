part of 'package:qpc/screens/map-screens/map-map.dart';

extension _HomeScreenMapMarkers on _HomeScreenMapState {
  Future<void> _loadCustomMarker() async {
    await _markerIcons.preloadCategoryIcons(controller.mapLocationCategories);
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
      final showPlaceName = zoom >= controller.placeNameZoomThreshold;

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
    return _markerIcons.getPlaceNameIcon(
      location,
      onIconReady: _onMarkerIconsUpdated,
    );
  }

  BitmapDescriptor _getCategoryIcon(ExploreLocation location) {
    return _markerIcons.getCategoryIcon(
      location,
      onIconReady: _onMarkerIconsUpdated,
    );
  }

  void _preGeneratePlaceNameIcons() {
    final visibleLocations = _getVisibleLocations(controller.mapLocations);

    for (final location in visibleLocations) {
      _markerIcons.prefetchPlaceNameIcon(
        location,
        onIconReady: _onMarkerIconsUpdated,
      );
    }
  }

  void _preGenerateCategoryIcons() {
    for (final location in controller.mapLocations) {
      _markerIcons.prefetchCategoryIcon(
        location,
        onIconReady: _onMarkerIconsUpdated,
      );
    }
  }
}
