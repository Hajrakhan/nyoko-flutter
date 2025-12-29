part of 'package:qap/screens/map-screens/map-map.dart';

extension _HomeScreenMapCarousel on _HomeScreenMapState {
  void _onLocationSelected(ExploreLocation location) {
    if (!mounted) return;
    _safeSetState(() {
      controller.selectedLocation = location;
    });
    _centerLocationInCarousel(location.id);
  }

  List<ExploreLocation> _getLocationsForCarousel() {
    final visibleLocations = _getVisibleLocations(controller.mapLocations);
    final selectedLocation = controller.selectedLocation;

    if (selectedLocation == null) {
      return visibleLocations;
    }

    final alreadyVisible =
        visibleLocations.any((location) => location.id == selectedLocation.id);

    if (alreadyVisible) {
      return visibleLocations;
    }

    return [...visibleLocations, selectedLocation];
  }

  void _centerLocationInCarousel(String locationId) {
    final carouselLocations = _getLocationsForCarousel();
    final targetIndex =
        carouselLocations.indexWhere((location) => location.id == locationId);

    if (targetIndex == -1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_locationCardController.hasClients) return;

      final currentPage = _locationCardController.page?.round();
      if (currentPage == targetIndex) return;

      _locationCardController.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildLocationCarouselOverlay(
      BuildContext context, List<ExploreLocation> locations) {
    final selectedLocation = controller.selectedLocation;
    if (selectedLocation == null || locations.isEmpty) {
      return const SizedBox.shrink();
    }

    final double maxCardWidth =
        min(420.w, MediaQuery.of(context).size.width - 24.w);

    return Positioned(
        left: 0,
        right: 0,
        bottom: 1.h,
        child: Dismissible(
          key: const ValueKey('visited_locations_carousel'),
          direction: DismissDirection.down,
          onDismissed: (_) => _dismissLocationCard(),
          child: SizedBox(
            height: 230,
            child: PageView.builder(
              controller: _locationCardController,
              itemCount: locations.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (index) {
                final location = locations[index];
                if (controller.selectedLocation?.id == location.id) return;
                if (!mounted) return;
                _safeSetState(() {
                  controller.selectedLocation = location;
                });
              },
              itemBuilder: (context, index) {
                final location = locations[index];
                final isSelected = location.id == selectedLocation.id;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(horizontal: 0.w),
                  margin: EdgeInsets.only(
                    top: isSelected ? 0 : 10.h,
                    bottom: isSelected ? 0 : 10.h,
                  ),
                  child: Stack(
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: maxCardWidth,
                          minWidth: 240.w,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 24,
                              spreadRadius: 2,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: LocationCard(
                          location: location,
                          onTap: () async {
                            GoRouter.of(context).go(
                                '/home/location/${location.slug}?place_id=${location.googlePlacesId}');
                          },
                          smallCard: true,
                          animateOnBuild: false,
                        ),
                      ),
                      Positioned(
                        top: 10.h,
                        right: 10.w,
                        child: GestureDetector(
                          onTap: _dismissLocationCard,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(4.w),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: ColorConsts.kTextColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ));
  }

  void _dismissLocationCard() {
    _safeSetState(() {
      controller.selectedLocation = null;
    });
  }
}
