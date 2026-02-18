# Map screens module (`lib/screens/map-screens/`)

Map view of locations: search, filters (category, mood, demographic, type, budget, time), markers, carousel, heatmap, and “near me” search. Shares data with Explore (tabs: Feed, Map, List).

---

## Folder structure

```
lib/screens/map-screens/
├── controller/
│   └── map_controller.dart          # MapController
├── map_screen.dart                   # Main map screen
├── parts/
│   ├── map_map_search.dart           # Search bar / input
│   ├── map_map_markers.dart          # Map markers
│   └── map_map_carousel.dart         # Bottom carousel of locations
├── widgets/
│   ├── map_filter_modal.dart         # Filter modal
│   └── location_card.dart            # Location card in list/carousel
└── utils/
    └── map_marker_icon_factory.dart  # Marker icon helper
```

---

## MapController (`controller/map_controller.dart`)

**Role:** Hold map state, search, filters, locations list, recommended/liked, zoom/heatmap, and current location; fetch locations from API and run “near me” search.

**State:**
- **UI / segment:** `showMap` (RxBool), `selectedSegment` (int: 0 Map, 1 List), `searchController` (Rx<TextEditingController>)
- **Selection:** `selectedLocation` (ExploreLocation?), `selectedCategory` (Rx<BookingCatagory?>), `selectedCategoryId`, `selectedMood`, `selectedDemographic`, `selectedType`, `selectedBudget`, `selectedTime`, `selectedTimeOfTheDay` (RxString)
- **Data:** `mapLocations` (RxList<ExploreLocation>), `recomendedLocations` (Rx<RecommendedLocation>), `likedLocations` (RxList), `mapLocationCategories` (RxList<MapLocationCategory>), `mapSearchLocations` (RxList)
- **Loading:** `mapLocationsLoading`, `mapSavedLoading`, `mapRecomendedLoading`, `mapSearchLocationsLoading`, `isGettingCurrentLocation` (RxBool)
- **Map:** `currentZoom`, `showHeatmap`, `clusteredMarkers` (RxList<ClusterItem>), `heatmapPoints` (RxList<HeatmapPoint>), `heatmapZoomThreshold` (14.0), `placeNameZoomThreshold` (16.0)
- **Center:** `currentLatitude`, `currentLongitude` (default Doha)
- **Internal:** `_searchRequestId`, `_latestSearchTerm`

**Methods:**
- **getNearByLocationsToMyLocation()** – Gets current position (getCurrentLocation()); clears search and selected; calls fetchMapLocations with lat/long and radius 5. Returns LatLng.
- **getFilteredCatagories()** – SearchData().getAllLocationCategories() → mapLocationCategories.
- **fetchMapLocations(search, {categoryId, mood, demographic, type, budget, time, timeOfTheDay, latitude, longitude, radius})** – Sets mapLocationsLoading = true; calls SearchData() with filters; assigns result to mapLocations; handles clustering/heatmap if applicable; finally mapLocationsLoading = false.
- **fetchMapSearchLocations** – Search by text; updates mapSearchLocations; uses _searchRequestId to cancel stale requests.
- **getCurrentLocation()** – Geolocator; returns Position or null.
- **setSelectedLocation** / **clearSelectedLocation** – Update selectedLocation.
- **updateFilters(...)** – Update selected* filter observables and refetch if needed.
- **toggleHeatmap()** – showHeatmap.toggle().
- **loadSavedLocations** – If SavedLocationsController exists, load user’s saved locations into likedLocations (or similar); mapSavedLoading.
- **loadRecommendedLocations** – Fetch recommended; mapRecomendedLoading.

**Dependencies:** backend/search (SearchData – getLocationBySlug, getNearbyLocations, getAllLocationCategories, etc.), not-used-screen/homescreen/models (mapLocation.dart – ExploreLocation, etc.; map-location-category.dart – MapLocationCategory), not-used-screen/bookings/models (bookings.dart – BookingCatagory), google_maps_flutter (LatLng), geolocator (getCurrentPosition).

---

## Screens / parts

- **map_screen.dart** – Builds map (GoogleMap), uses MapController for markers, zoom, heatmap; embeds or opens search and carousel/list.
- **map_map_search.dart** – Search field; calls controller fetchMapSearchLocations or similar; clears on “near me”.
- **map_map_markers.dart** – Renders markers from mapLocations / mapSearchLocations / clusteredMarkers; onTap sets selectedLocation and may move camera.
- **map_map_carousel.dart** – Horizontal list of location cards (selected + list); uses location_card; onTap sets selectedLocation.
- **map_filter_modal.dart** – Modal with category, mood, demographic, type, budget, time, timeOfTheDay; applies to controller and triggers fetchMapLocations.

---

## Widgets

- **location_card.dart** – Single location card (image, title, subtitle, save icon). Can use SavedLocationsController to show saved state and open save_to_collection_sheet.
- **map_marker_icon_factory.dart** – Builds BitmapDescriptor or Widget for marker icons (e.g. category-based).

---

## Backend used

- **backend/search.dart** – getAllLocationCategories(), getNearbyLocations(id / latitude+longitude), search locations with filters (category, mood, demographic, type, budget, time, radius). Exact method names in search.dart.
- **SavedLocationsController** (screens/saved-locations) – Optional: isLocationSaved, toggleCollectionSave, save_to_collection_sheet for “save” on map.

---

## Integration with Explore

ExploreScreen (screens/explore/explore1.dart) uses TabController (Feed, Map, List). It Get.put(MapController()), and on tab change sets mapController.showMap and selectedSegment (0 = map, 1 = list). Map tab shows MapScreen; list tab shows list of locations. getFilteredCatagories() is called from ExploreScreen initState.
