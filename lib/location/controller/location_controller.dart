import 'package:get/get.dart';
import '../../homescreen/models/mapLocation.dart';
import '../../backend/search.dart';

class LocationController extends GetxController {
  Rx<ExploreLocation?> location = Rx<ExploreLocation?>(null);
  RxBool isLoading = false.obs;

  Future<void> fetchLocationBySlug(String slug) async {
    isLoading.value = true;
    try {
      final result = await SearchData().getLocationBySlug(slug);
      location.value = result;
    } finally {
      isLoading.value = false;
    }
  }
}
