# Saved locations module (`lib/screens/saved-locations/`)

Saved location collections: list collections, view collection detail with locations, add/update/delete collections, add/remove locations to/from collections. Requires login; state resets on logout.

---

## Folder structure

```
lib/screens/saved-locations/
├── controller/
│   └── saved_locations_controller.dart   # SavedLocationsController
├── saved-locations.dart                  # Main list screen
├── collection_detail_screen.dart         # Single collection + locations
└── widgets/
    └── save_to_collection_sheet.dart    # Bottom sheet to save to collection
```

---

## SavedLocationsController (`controller/saved_locations_controller.dart`)

**Role:** Load and manage location collections and their items; track which locations are in which collections; add/remove locations; react to auth changes.

**State:**
- `collections` (RxList<LocationCollection>)
- `collectionItems` (RxMap<int, List<SavedLocationItem>>) – collection id → list of saved location items
- `collectionPreviews` (RxMap<int, List<String>>) – collection id → list of preview image URLs
- `collectionLoading` (RxMap<int, bool>) – per-collection loading
- `collectionHasNext` (RxMap<int, bool>) – pagination
- `collectionPage` (RxMap<int, int>) – current page per collection
- `locationMembership` (RxMap<String, Set<int>>) – location id → set of collection ids containing it
- `inFlightSaves` (RxSet<String>) – location ids currently being saved/unsaved
- `errorMessage` (RxString)
- `collectionsLoading` (RxBool), `collectionMutationInProgress` (RxBool)
- `_api` – LocationCollectionsApi() (backend/location_collections)
- `_authController` – Get.find<AuthController>()
- **fallbackDefaultCollectionId** = -1 (static const)

**Computed:**
- **isAuthenticated** – _authController.isUserLoggedIn
- **defaultCollection** – First collection where isDefault == true

**Lifecycle:**
- **onInit()** – ever(_authController.isLoggedIn): if logged in → loadCollections(force: true); else _resetState(). If isAuthenticated, loadCollections().
- **onClose()** – _authWorker?.dispose().

**Methods:**
- **loadCollections({force})** – If not authenticated, _resetState and return. Sets collectionsLoading = true; fetches _api.getCollections(); sorts (default first, then by date); assignAll to collections; prefetches previews for first 6; on error sets errorMessage. finally collectionsLoading = false.
- **refreshCollections()** – loadCollections(force: true).
- **_prefetchPreview(collectionId)** – getCollectionLocations(collectionId, pageSize: 4); builds preview URLs from first image of each item; sets collectionPreviews[collectionId]; _syncMembership.
- **loadCollectionLocations(collectionId, {refresh})** – Paginated load. nextPage = refresh ? 1 : (collectionPage[collectionId] ?? 0) + 1. Calls _api.getCollectionLocations(collectionId, page: nextPage). Appends or replaces results in collectionItems[collectionId]; updates collectionPage, collectionHasNext; _syncMembership.
- **canLoadMore(collectionId)** – collectionHasNext[collectionId] ?? false.
- **hasLoadedCollection(collectionId)** – collectionItems.containsKey(collectionId).
- **isLocationSaved(locationId, {collectionId})** – Checks locationMembership[locationId]. If collectionId given, returns membership.contains(collectionId); else returns not empty.
- **isSavingLocation(locationId)** – inFlightSaves.contains(locationId).
- **toggleCollectionSave({required ExploreLocation location, required LocationCollection collection, required context})** – If not authenticated, snackbar and return false. Handles fallbackDefaultCollectionId; alreadySaved from isLocationSaved; calls _mutateSaveState(save: !alreadySaved).
- **_mutateSaveState({locationId, collectionId, membershipCollectionId, save, context})** – Adds locationId to inFlightSaves; _api.saveLocation(locationId: int.parse(locationId), collectionId, save: save). On success updates locationMembership and collectionItems/collectionPreviews as needed. Removes from inFlightSaves; returns success.
- **addCollection(name)** – _api create collection; reload loadCollections (or append).
- **updateCollection(id, name)** – _api update; reload.
- **deleteCollection(id)** – _api delete; reload; clear related collectionItems/collectionPage/collectionHasNext/collectionPreviews.
- **_syncMembership(collectionId, results)** – For each result, add location id to locationMembership[locationId] → collectionId (or remove if unsaved).
- **_resetState()** – Clears collections, collectionItems, collectionPreviews, collectionPage, collectionHasNext, locationMembership, errorMessage.

**Dependencies:** backend/location_collections (LocationCollectionsApi), models/location_collection (LocationCollection), not-used-screen/homescreen/models/mapLocation (SavedLocationItem, ExploreLocation), AuthController.

---

## Screens

- **saved-locations.dart** – List of collections (cards with previews). Uses SavedLocationsController; navigates to collection_detail_screen for a collection. Can create/edit/delete collections.
- **collection_detail_screen.dart** – Single collection: name, list of saved locations (loadCollectionLocations, canLoadMore). Can remove location from collection; uses save_to_collection_sheet or controller.toggleCollectionSave from elsewhere (e.g. map/location detail).

---

## Widgets

- **save_to_collection_sheet.dart** – Bottom sheet to choose a collection and save current location (or remove). Uses SavedLocationsController.toggleCollectionSave / isLocationSaved / isSavingLocation.

---

## Backend used

- **backend/location_collections.dart** – getCollections(), getCollectionLocations(collectionId, page, pageSize), saveLocation(locationId, collectionId, save), create/update/delete collection (exact method names in that file).

---

## Routes

Path typically under shell; e.g. AppRoutes.savedLocationScreen ('saved-locations'). Collection detail may be a route with collection id.
