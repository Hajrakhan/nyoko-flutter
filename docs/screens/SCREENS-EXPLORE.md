# Explore module (`lib/screens/explore/`)

Explore / feed: tabbed screen (Feed, Map, List) that shares MapController with map-screens and shows feed and list views of locations.

---

## Folder structure

```
lib/screens/explore/
├── explore1.dart                    # Main ExploreScreen (StatefulWidget with tabs)
└── tabs/
    ├── feed-screen.dart            # Feed tab content
    └── list_view_locations.dart    # List tab content (locations list)
```

---

## ExploreScreen (`explore1.dart`)

**Role:** Container with TabController (length 3): tab 0 = Feed, tab 1 = Map, tab 2 = List. Puts MapController and syncs tab index with map/list visibility.

**State:**
- `_tabController` (TabController(length: 3, vsync: this))
- `mapController` – Get.put(MapController())

**Lifecycle:**
- **initState()** – TabController init; index 0; addListener(_onTabChanged). If !mapController.showMap then set showMap = true. mapController.getFilteredCatagories().
- **_onTabChanged()** – If index 1 (Map): showMap = true, selectedSegment = 0. If index 2 (List): showMap = true, selectedSegment = 1. Tab 0 (Feed) doesn’t change map state.

**Children (tabs):**
- Tab 0 – **FeedScreen** (tabs/feed-screen.dart): feed content (e.g. featured locations, posts).
- Tab 1 – **MapScreen** (map-screens/map_screen.dart): full map; uses same MapController.
- Tab 2 – **ListViewLocations** (tabs/list_view_locations.dart): list of locations (from mapController.mapLocations or mapSearchLocations).

**Dependencies:** MapController (map-screens), MapScreen, feed-screen, list_view_locations, AppBarWithNotification (common-widgets), color_consts, ScreenUtil.

---

## Tabs

- **feed-screen.dart** – Feed UI: can show featured locations, recent activity, or content from backend feed-service. May use MapController or separate data source.
- **list_view_locations.dart** – List of locations (e.g. mapController.mapLocations); each item can navigate to location detail (location/:slug). May show search results (mapSearchLocations) when user has searched.

---

## Backend used

- **backend/search.dart** – Used by MapController (getFilteredCatagories, fetchMapLocations, etc.); ExploreScreen only triggers getFilteredCatagories on init.
- **backend/feed-service.dart** – If feed tab loads its own data (e.g. feed API), it’s used from feed-screen or a dedicated controller.

---

## Routes

Explore is typically under shell at a path like AppRoutes.feedScreen ('feed'). Map and List are same screen with different segments; location detail is AppRouteList().locationDetailScreen (e.g. /location/:slug).
