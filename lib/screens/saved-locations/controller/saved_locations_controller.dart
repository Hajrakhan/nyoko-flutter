import 'package:get/get.dart';
import 'package:qpc/backend/location_collections.dart';
import 'package:qpc/models/location_collection.dart';
import 'package:qpc/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';
import 'package:qpc/splash/auth_controller.dart';

class SavedLocationsController extends GetxController {
  static const int fallbackDefaultCollectionId = -1;
  final LocationCollectionsApi _api = LocationCollectionsApi();
  final AuthController _authController = Get.find<AuthController>();

  final RxBool collectionsLoading = false.obs;
  final RxBool collectionMutationInProgress = false.obs;
  final RxMap<int, List<String>> collectionPreviews =
      <int, List<String>>{}.obs; // collection id -> preview image urls
  final RxList<LocationCollection> collections = <LocationCollection>[].obs;
  final RxMap<int, List<SavedLocationItem>> collectionItems =
      <int, List<SavedLocationItem>>{}.obs;
  final RxMap<int, bool> collectionLoading = <int, bool>{}.obs;
  final RxMap<int, bool> collectionHasNext = <int, bool>{}.obs;
  final RxMap<int, int> collectionPage = <int, int>{}.obs;
  final RxMap<String, Set<int>> locationMembership =
      <String, Set<int>>{}.obs; // location id -> collection ids
  final RxSet<String> inFlightSaves = <String>{}.obs;
  final RxString errorMessage = ''.obs;

  Worker? _authWorker;

  bool get isAuthenticated => _authController.isUserLoggedIn;

  LocationCollection? get defaultCollection {
    for (final collection in collections) {
      if (collection.isDefault) return collection;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    _authWorker = ever<bool>(_authController.isLoggedIn, (loggedIn) {
      if (loggedIn) {
        loadCollections(force: true);
      } else {
        _resetState();
      }
    });
    if (isAuthenticated) {
      loadCollections();
    }
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    super.onClose();
  }

  Future<void> loadCollections({bool force = false}) async {
    if (!isAuthenticated) {
      _resetState();
      return;
    }
    if (collectionsLoading.value && !force) return;

    collectionsLoading.value = true;
    errorMessage.value = '';
    try {
      final fetched = await _api.getCollections();
      fetched.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        final aDate = a.dateUpdated ??
            a.dateCreated ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.dateUpdated ??
            b.dateCreated ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      collections.assignAll(fetched);
      for (final collection in fetched.take(6)) {
        _prefetchPreview(collection.id);
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      collectionsLoading.value = false;
    }
  }

  Future<void> refreshCollections() async {
    await loadCollections(force: true);
  }

  Future<void> _prefetchPreview(int collectionId) async {
    try {
      final response =
          await _api.getCollectionLocations(collectionId, pageSize: 4);
      final preview = response.results
          .map((item) => item.location.images.isNotEmpty
              ? item.location.images.first.file
              : null)
          .whereType<String>()
          .where((url) => url.isNotEmpty)
          .toList();
      collectionPreviews[collectionId] = preview;
      collectionPreviews.refresh();
      _syncMembership(collectionId, response.results);
    } catch (_) {
      // silently ignore preview fetch errors
    }
  }

  Future<void> loadCollectionLocations(int collectionId,
      {bool refresh = false}) async {
    if (!isAuthenticated) return;
    final isLoading = collectionLoading[collectionId] ?? false;
    if (isLoading) return;

    final nextPage = refresh ? 1 : (collectionPage[collectionId] ?? 0) + 1;
    collectionLoading[collectionId] = true;
    collectionLoading.refresh();
    try {
      final response = await _api.getCollectionLocations(
        collectionId,
        page: nextPage,
      );
      final current = refresh
          ? <SavedLocationItem>[]
          : (collectionItems[collectionId] ?? []);
      final updated = [...current, ...response.results];
      collectionItems[collectionId] = updated;
      collectionItems.refresh();
      collectionPage[collectionId] = response.page;
      collectionHasNext[collectionId] = response.hasNext;
      _syncMembership(collectionId, response.results);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      collectionLoading[collectionId] = false;
      collectionLoading.refresh();
    }
  }

  bool canLoadMore(int collectionId) {
    return collectionHasNext[collectionId] ?? false;
  }

  bool hasLoadedCollection(int collectionId) {
    return collectionItems.containsKey(collectionId);
  }

  bool isLocationSaved(String locationId, {int? collectionId}) {
    final membership = locationMembership[locationId];
    if (membership == null || membership.isEmpty) return false;
    if (collectionId != null) {
      return membership.contains(collectionId);
    }
    return membership.isNotEmpty;
  }

  bool isSavingLocation(String locationId) =>
      inFlightSaves.contains(locationId);

  // Future<bool> toggleQuickSave(ExploreLocation location, context) async {
  //   if (!isAuthenticated) {
  //     showSnackBar('Login required', true, context);
  //     return false;
  //   }

  //   final alreadySaved = isLocationSaved(
  //     location.id,
  //   );
  //   return _mutateSaveState(
  //     locationId: location.id,
  //     save: !alreadySaved,
  //     context: context,
  //   );
  // }

  Future<bool> toggleCollectionSave({
    required ExploreLocation location,
    required LocationCollection collection,
    required context,
  }) async {
    if (!isAuthenticated) {
      Get.snackbar('Login required', 'Please login to manage collections.');
      return false;
    }
    final bool isFallbackDefault =
        collection.id == SavedLocationsController.fallbackDefaultCollectionId;
    final int membershipCollectionId = isFallbackDefault
        ? SavedLocationsController.fallbackDefaultCollectionId
        : collection.id;
    final alreadySaved = isLocationSaved(
      location.id,
      collectionId: membershipCollectionId,
    );
    return _mutateSaveState(
      locationId: location.id,
      collectionId: isFallbackDefault ? null : collection.id,
      membershipCollectionId: membershipCollectionId,
      save: !alreadySaved,
      context: context,
    );
  }

  Future<bool> _mutateSaveState(
      {required String locationId,
      int? collectionId,
      int? membershipCollectionId,
      required bool save,
      context}) async {
    if (isSavingLocation(locationId)) return false;

    inFlightSaves.add(locationId);
    inFlightSaves.refresh();
    try {
      final success = await _api.saveLocation(
        locationId: int.parse(locationId),
        collectionId: collectionId,
        save: save,
      );
      if (success) {
        if (save == true) {
          showSnackBar("Saved to collection", true, context);
        } else {
          showSnackBar("Location removed from collection", true, context);
        }
        if (membershipCollectionId != null) {
          _updateMembership(locationId, membershipCollectionId, save);
        }
        if (collectionId != null) {
          _updateCollectionCount(collectionId, increment: save);
          if (!save) {
            final existing = collectionItems[collectionId];
            if (existing != null) {
              final updated = existing
                  .where((item) => item.location.id != locationId)
                  .toList();
              collectionItems[collectionId] = updated;
              collectionItems.refresh();
            }
          } else {
            // refresh preview for newly saved items
            _prefetchPreview(collectionId);
          }
        }
      }
      return success;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      inFlightSaves.remove(locationId);
      inFlightSaves.refresh();
    }
  }

  Future<LocationCollection?> createCollection(String name) async {
    if (!isAuthenticated) {
      Get.snackbar('Login required', 'Please login to create a collection.');
      return null;
    }
    collectionMutationInProgress.value = true;
    try {
      final created = await _api.createCollection(name.trim());
      final items = [...collections];
      final defaultIndex = items.indexWhere((element) => element.isDefault);
      if (defaultIndex != -1 && defaultIndex + 1 <= items.length) {
        items.insert(defaultIndex + 1, created);
      } else {
        items.add(created);
      }
      collections.assignAll(items);
      _prefetchPreview(created.id);
      return created;
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    } finally {
      collectionMutationInProgress.value = false;
    }
  }

  Future<LocationCollection?> renameCollection(int id, String name) async {
    collectionMutationInProgress.value = true;
    try {
      final updated = await _api.updateCollection(id, name.trim());
      final idx = collections.indexWhere((element) => element.id == id);
      if (idx != -1) {
        collections[idx] = updated;
        collections.refresh();
      }
      return updated;
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    } finally {
      collectionMutationInProgress.value = false;
    }
  }

  Future<void> deleteCollection(int id) async {
    collectionMutationInProgress.value = true;
    try {
      await _api.deleteCollection(id);
      collections.removeWhere((element) => element.id == id);
      collectionItems.remove(id);
      collectionPreviews.remove(id);
      collectionPage.remove(id);
      collectionHasNext.remove(id);
      collectionLoading.remove(id);
      _removeCollectionFromMembership(id);
      collections.refresh();
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    } finally {
      collectionMutationInProgress.value = false;
    }
  }

  void _syncMembership(int collectionId, List<SavedLocationItem> items) {
    for (final item in items) {
      final id = item.location.id;
      if (id.isEmpty) continue;
      final membership = locationMembership[id] ?? <int>{};
      if (!membership.contains(collectionId)) {
        final updated = Set<int>.from(membership)..add(collectionId);
        locationMembership[id] = updated;
      }
    }
    locationMembership.refresh();
  }

  void _updateMembership(String locationId, int collectionId, bool save) {
    final current = locationMembership[locationId] ?? <int>{};
    final updated = Set<int>.from(current);
    if (save) {
      updated.add(collectionId);
    } else {
      updated.remove(collectionId);
    }
    if (updated.isEmpty) {
      locationMembership.remove(locationId);
    } else {
      locationMembership[locationId] = updated;
    }
    locationMembership.refresh();
  }

  void _updateCollectionCount(int collectionId, {required bool increment}) {
    final idx = collections.indexWhere((element) => element.id == collectionId);
    if (idx == -1) return;
    final collection = collections[idx];
    final delta = increment ? 1 : -1;
    final nextCount = collection.savedLocationsCount + delta;
    final safeCount = nextCount < 0 ? 0 : nextCount;
    collections[idx] = collection.copyWith(
      savedLocationsCount: safeCount,
      dateUpdated: DateTime.now(),
    );
    collections.refresh();
  }

  void _removeCollectionFromMembership(int collectionId) {
    final keysToRemove = <String>[];
    locationMembership.forEach((key, value) {
      if (value.contains(collectionId)) {
        final updated = Set<int>.from(value)..remove(collectionId);
        if (updated.isEmpty) {
          keysToRemove.add(key);
        } else {
          locationMembership[key] = updated;
        }
      }
    });
    for (final key in keysToRemove) {
      locationMembership.remove(key);
    }
    locationMembership.refresh();
  }

  void _resetState() {
    collections.clear();
    collectionItems.clear();
    collectionPreviews.clear();
    collectionLoading.clear();
    collectionHasNext.clear();
    collectionPage.clear();
    locationMembership.clear();
    inFlightSaves.clear();
  }
}
