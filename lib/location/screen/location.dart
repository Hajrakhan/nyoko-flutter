import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../homescreen/models/mapLocation.dart';
import '../controller/location_controller.dart';
import '../../Utils/consts/color_consts.dart';

class LocationDetailScreen extends StatelessWidget {
  final String slug;
  const LocationDetailScreen({Key? key, required this.slug}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final LocationController controller = Get.put(LocationController());
    // Fetch location on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchLocationBySlug(slug);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Details'),
        backgroundColor: ColorConsts.kBackgroundColor,
      ),
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final location = controller.location.value;
        if (location == null) {
          return const Center(
              child: Text('Location not found',
                  style: TextStyle(color: Colors.white)));
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (location.images.isNotEmpty)
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: location.images.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final img = location.images[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: img.file != null && img.file!.isNotEmpty
                            ? Image.network(
                                img.file!,
                                width: 320,
                                height: 220,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 320,
                                  height: 220,
                                  color: ColorConsts.darkGrey,
                                  child: const Icon(Icons.image_not_supported,
                                      size: 48, color: Colors.white),
                                ),
                              )
                            : Container(
                                width: 320,
                                height: 220,
                                color: ColorConsts.darkGrey,
                                child: const Icon(Icons.image_not_supported,
                                    size: 48, color: Colors.white),
                              ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            color: Colors.white.withOpacity(0.7), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            location.address,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (location.description.isNotEmpty)
                      Text(
                        location.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
