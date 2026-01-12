import 'package:get/get.dart';
import '../../../not-used-screen/homescreen/models/mapLocation.dart';
import '../../../backend/search.dart';

class LocationController extends GetxController {
  Rx<ExploreLocation?> location = Rx<ExploreLocation?>(null);
  RxBool isLoading = false.obs;
  RxList<ExploreLocation> nearbyLocations = <ExploreLocation>[].obs;
  RxBool isNearbyLoading = false.obs;

  Future<void> fetchLocationBySlug(String slug, String google_places_id) async {
    isLoading.value = true;
    try {
      final result =
          await SearchData().getLocationBySlug(slug, google_places_id);
      location.value = result;
      if (result != null) {
        if (result.id.contains("google_places")) {
          fetchNearbyLocations(
            latitude: result.latitude,
            longitude: result.longitude,
          );
        } else {
          fetchNearbyLocations(
            id: result.id,
          );
        }
      } else {
        nearbyLocations.clear();
      }
    } finally {
      isLoading.value = false;
    }
  }

  getRating() {
    final int totalGoogleReviews =
        location.value?.googleRating == "0.0" ? 0 : 5;

    final double googleStars =
        double.parse(location.value?.googleRating ?? "0.0") *
            totalGoogleReviews;

    final double appStars = (location.value?.averageRating ?? 0.0) *
        (location.value?.totalReview ?? 0);

    final double combinedAverage =
        totalReviews() == 0 ? 0.0 : (appStars + googleStars) / totalReviews();
    return "${combinedAverage.toStringAsFixed(1)}";
  }

  int totalReviews() {
    final int totalGoogleReviews =
        location.value?.googleRating == "0.0" ? 0 : 5;
    print((location.value?.totalReview ?? 0) + totalGoogleReviews);
    return (location.value?.totalReview ?? 0) + totalGoogleReviews;
  }

  Future<void> fetchNearbyLocations(
      {String? id, double? latitude, double? longitude}) async {
    isNearbyLoading.value = true;
    try {
      final result = await SearchData()
          .getNearbyLocations(id: id, latitude: latitude, longitude: longitude);
      nearbyLocations.assignAll(result);
    } finally {
      isNearbyLoading.value = false;
    }
  }
}
