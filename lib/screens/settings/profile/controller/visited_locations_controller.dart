import 'package:get/get.dart';
import 'package:qpc/backend/search.dart';
import 'package:qpc/models/visited_location.dart';
import 'package:qpc/not-used-screen/homescreen/models/mapLocation.dart';

class VisitedLocationsController extends GetxController {
  final SearchData _searchData = SearchData();

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;

  final RxList<VisitedLocation> visitedLocations = <VisitedLocation>[].obs;
  final RxList<ExploreLocation> visitedLocationsLocations =
      <ExploreLocation>[].obs;

  Future<void> loadVisitedLocations() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final result = await _searchData.getVisitedLocations();
      if (result != null) {
        visitedLocations.assignAll(result);
        visitedLocationsLocations
            .assignAll(result.map((visited) => visited.location));
      } else {
        visitedLocations.clear();
        visitedLocationsLocations.clear();
      }
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refreshVisitedLocations() async {
    isRefreshing.value = true;
    await loadVisitedLocations();
  }
}
