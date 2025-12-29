part of 'package:qap/screens/map-screens/map-map.dart';

extension _HomeScreenMapSearch on _HomeScreenMapState {
  void _showSearchOverlay() {
    if (!_showSearchResults) {
      _safeSetState(() {
        _showSearchResults = true;
      });
    }
    if (controller.showMap.value) {
      controller.showMap.value = false;
    }
  }

  void _hideSearchOverlay() {
    if (!mounted) return;
    if (_showSearchResults || !controller.showMap.value) {
      _safeSetState(() {
        _showSearchResults = false;
      });
    }
    if (!controller.showMap.value) {
      controller.showMap.value = true;
    }
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
  }

  void _goToMyLocation() async {
    final LatLng? resolvedLocation =
        await controller.getNearByLocationsToMyLocation();
    if (resolvedLocation == null) {
      return;
    }

    if (!mounted) return;

    _safeSetState(() {
      currentLocation = resolvedLocation;
    });
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(resolvedLocation, 12),
      );
      controller.updateZoomLevel(12);
      _loadCustomMarker();

      controller.showMap.value = false;

      _hideSearchOverlay();
    }
  }

  Widget autoCompleteTextField() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final fontSize = isTablet ? 20.0 : 16.0;
    final padding = isTablet ? 24.0 : 16.0;
    final verticalPadding = isTablet ? 20.0 : 12.0;

    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              focusNode: _searchFocusNode,
              controller: controller.searchController.value,
              onChanged: (value) async {
                _showSearchOverlay();
                if (value.isNotEmpty) {
                  controller.showMap.value = false;
                  await controller.searchLocation(
                    value,
                  );
                } else {
                  controller.mapLocations.clear();
                }
              },
              onTap: _showSearchOverlay,
              onSubmitted: (value) {
                controller.searchLocation(
                  value,
                );
                FocusManager.instance.primaryFocus?.unfocus();
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: padding,
                  vertical: verticalPadding,
                ),
                fillColor: ColorConsts.kInputFieldColor,
                filled: true,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: ColorConsts.kInputFieldColor,
                  ),
                ),
                hintText: 'Search Location',
                hintStyle: isTablet
                    ? TextStyle(
                        color: Colors.white,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                      )
                    : AppStyles.smallBodySemiBold(
                        ColorConsts.kHeadingsAndLogosColor,
                      ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: ColorConsts.kHeadingsAndLogosColor,
                ),
                suffixIcon: Obx(() => !controller.showMap.value ||
                        controller.searchController.value.text.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          controller.searchController.value.clear();
                          controller.fetchMapLocations(
                            "",
                            categoryId: "",
                            mood: controller.selectedMood.value,
                          );

                          controller.mapSearchLocations.clear();
                          controller.selectedLocation = null;
                          _hideSearchOverlay();
                        },
                        child: const Icon(
                          Icons.close,
                          color: ColorConsts.kBodyTextColor,
                        ),
                      )
                    : const SizedBox()),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: ColorConsts.kInputFieldColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Obx(() {
              if (controller.mapSearchLocationsLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                      color: ColorConsts.blueColor,
                      strokeWidth: 2,
                    ),
                  ),
                );
              }

              final hasSearchText =
                  controller.searchController.value.text.isNotEmpty;
              final hasResults = controller.mapSearchLocations.isNotEmpty;
              final shouldShowPanel =
                  _showSearchResults || !controller.showMap.value;

              if (!shouldShowPanel) {
                return const SizedBox();
              }

              final children = <Widget>[];

              children.add(
                InkWell(
                  onTap: () async {
                    final currentLocation1 =
                        await controller.getCurrentLocation();
                    if (currentLocation1 == null) {
                      return;
                    }
                    _safeSetState(() {
                      currentLocation = currentLocation1;
                    });
                    controller.searchController.value.clear();
                    controller.mapSearchLocations.clear();
                    controller.selectedLocation = null;
                    FocusManager.instance.primaryFocus?.unfocus();

                    await controller.fetchMapLocations(
                      "",
                      categoryId: controller.selectedCategoryId.value,
                      mood: controller.selectedMood.value,
                      latitude: currentLocation1.latitude,
                      longitude: currentLocation1.longitude,
                      demographic: controller.selectedDemographic.value,
                      type: controller.selectedType.value,
                      budget: controller.selectedBudget.value,
                      radius: 5,
                      time: controller.selectedTime.value,
                      timeOfTheDay: controller.selectedTimeOfTheDay.value,
                    );

                    _loadCustomMarker();

                    // if (!mounted) return;

                    controller.showMap.value = true;

                    if (_mapController != null) {
                      await _mapController!.animateCamera(
                        CameraUpdate.newLatLngZoom(currentLocation1, 12),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorConsts.kBackgroundColor,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              ColorConsts.kBodyTextColor.withValues(alpha: 0.1),
                          width: 1,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.my_location,
                          color: ColorConsts.blueColor,
                          size: 18,
                        ),
                        const SizedBox(width: 7),
                        Obx(() => controller.isGettingCurrentLocation.value
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ColorConsts.blueColor,
                                ),
                              )
                            : SizedBox(
                                width: MediaQuery.of(context).size.width * 0.8,
                                child: const Text(
                                  'Use my current location',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ),
                ),
              );

              if (hasResults) {
                children.add(
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                    itemCount: controller.mapSearchLocations.length > 6
                        ? 6
                        : controller.mapSearchLocations.length,
                    itemBuilder: (context, index) {
                      final location = controller.mapSearchLocations[index];

                      return InkWell(
                        onTap: () {
                          controller.searchController.value.text =
                              location.name;
                          controller.mapLocations.value = [location];

                          controller.mapLocationsLoading.value = false;
                          controller.mapSearchLocations.clear();
                          controller.mapSearchLocationsLoading.value = false;
                          _loadCustomMarker();

                          if (mounted) {
                            _safeSetState(() {
                              controller.selectedLocation = location;
                            });
                            _centerLocationInCarousel(location.id);
                          }
                          FocusManager.instance.primaryFocus?.unfocus();
                          _hideSearchOverlay();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: ColorConsts.kBackgroundColor,
                            border: Border(
                              bottom: BorderSide(
                                color: ColorConsts.kBodyTextColor
                                    .withValues(alpha: 0.1),
                                width: 1,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                color: ColorConsts.kBodyTextColor,
                                size: 18,
                              ),
                              const SizedBox(width: 7),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.8,
                                child: Text(
                                  location.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              } else if (hasSearchText) {
                children.add(
                  SizedBox(
                    height: 100,
                    child: const Center(
                      child: Text('No locations found'),
                    ),
                  ),
                );
              }

              return Column(children: children);
            }),
          ],
        ));
  }
}
