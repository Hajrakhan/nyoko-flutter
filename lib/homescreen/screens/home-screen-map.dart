import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../Utils/consts/color_consts.dart';
import '../controller/home_controller.dart';
import '../models/mapLocation.dart';
import '../widgets/location_card.dart';
import 'package:get/get.dart';
import '../../location/screen/location.dart';
import '../widgets/explore_app_bar.dart';

class HomeScreenMap extends StatefulWidget {
  const HomeScreenMap({super.key});

  @override
  State<HomeScreenMap> createState() => _HomeScreenMapState();
}

class _HomeScreenMapState extends State<HomeScreenMap> {
  GoogleMapController? _mapController;
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  Key _mapKey = UniqueKey();
  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(25.2854, 51.5310), // Doha, Qatar
    zoom: 13, // or 14
  );

  final String _darkMapStyle = '''
  [
    {"elementType": "geometry","stylers": [{"color": "#212121"}]},
    {"elementType": "labels.icon","stylers": [{"visibility": "off"}]},
    {"elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"elementType": "labels.text.stroke","stylers": [{"color": "#212121"}]},
    {"featureType": "administrative","elementType": "geometry","stylers": [{"color": "#757575"}]},
    {"featureType": "administrative.country","elementType": "labels.text.fill","stylers": [{"color": "#9e9e9e"}]},
    {"featureType": "administrative.land_parcel","stylers": [{"visibility": "off"}]},
    {"featureType": "administrative.locality","elementType": "labels.text.fill","stylers": [{"color": "#bdbdbd"}]},
    {"featureType": "poi","elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"featureType": "poi.park","elementType": "geometry","stylers": [{"color": "#181818"}]},
    {"featureType": "poi.park","elementType": "labels.text.fill","stylers": [{"color": "#616161"}]},
    {"featureType": "poi.park","elementType": "labels.text.stroke","stylers": [{"color": "#1b1b1b"}]},
    {"featureType": "road","elementType": "geometry.fill","stylers": [{"color": "#2c2c2c"}]},
    {"featureType": "road","elementType": "labels.text.fill","stylers": [{"color": "#8a8a8a"}]},
    {"featureType": "road.arterial","elementType": "geometry","stylers": [{"color": "#373737"}]},
    {"featureType": "road.highway","elementType": "geometry","stylers": [{"color": "#3c3c3c"}]},
    {"featureType": "road.highway.controlled_access","elementType": "geometry","stylers": [{"color": "#4e4e4e"}]},
    {"featureType": "road.local","elementType": "labels.text.fill","stylers": [{"color": "#616161"}]},
    {"featureType": "transit","elementType": "labels.text.fill","stylers": [{"color": "#757575"}]},
    {"featureType": "water","elementType": "geometry","stylers": [{"color": "#000000"}]},
    {"featureType": "water","elementType": "labels.text.fill","stylers": [{"color": "#3d3d3d"}]}
  ]
  ''';

  BitmapDescriptor? _cameraIcon;
  int _selectedSegment = 0; // 0: Map, 1: List

  final HomeController controller = Get.put(HomeController());

  // --- New state for selected location ---
  ExploreLocation? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _loadCustomMarker();
  }

  Future<void> _loadCustomMarker() async {
    final icon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/camera_marker.png',
    );
    setState(() {
      _cameraIcon = icon;
    });
  }

  Set<Marker> _buildMarkers(List<ExploreLocation> locations) {
    if (_cameraIcon == null) return {};
    return locations
        .asMap()
        .entries
        .map((entry) => Marker(
              markerId: MarkerId('marker_${entry.key}_${entry.value.id}'),
              position: LatLng(entry.value.latitude, entry.value.longitude),
              icon: _cameraIcon!,
              infoWindow: InfoWindow(
                  title: entry.value.name, snippet: entry.value.address),
              onTap: () {
                setState(() {
                  _selectedLocation = entry.value;
                });
              },
            ))
        .toSet();
  }

  void _dismissLocationCard() {
    setState(() {
      _selectedLocation = null;
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Obx(() {
          final locations = controller.mapLocations;
          final String? eid =
              locations.isNotEmpty ? locations.first.id.toString() : null;
          if (eid != null) {
            // ignore: avoid_print
            print('First ExploreLocation eid: $eid');
          }
          return ExploreAppBar(
            selectedSegment: _selectedSegment,
            onSwitch: () {
              setState(() {
                _selectedSegment = _selectedSegment == 0 ? 1 : 0;
                if (_selectedSegment == 0) {
                  _mapKey = UniqueKey();
                  _mapController = null;
                  _controller = Completer<GoogleMapController>();
                } else {
                  _mapController = null;
                }
                // Dismiss card when switching
                _selectedLocation = null;
              });
            },
            totalLocations: locations.length,
            city: 'Doha',
          );
        }),
      ),
      body: Obx(() {
        if (controller.mapLocationsLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final locations = controller.mapLocations;
        return Stack(
          children: [
            Positioned.fill(
              child: _selectedSegment == 0
                  ? GestureDetector(
                      onTap: _dismissLocationCard,
                      behavior: HitTestBehavior.translucent,
                      child: GoogleMap(
                        key: _mapKey,
                        mapType: MapType.normal,
                        initialCameraPosition: locations.isNotEmpty
                            ? CameraPosition(
                                target: LatLng(locations.first.latitude,
                                    locations.first.longitude),
                                zoom: 14)
                            : _initialCameraPosition,
                        markers: _buildMarkers(locations),
                        onMapCreated: (controllerMap) async {
                          _mapController = controllerMap;
                          _controller.complete(controllerMap);
                          await controllerMap.setMapStyle(_darkMapStyle);
                        },
                        myLocationEnabled: false,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        buildingsEnabled: false,
                        mapToolbarEnabled: false,
                        scrollGesturesEnabled: true,
                        zoomGesturesEnabled: true,
                      ),
                    )
                  : locations.isEmpty
                      ? const Center(child: Text('No locations found'))
                      : SafeArea(
                          child: ListView.builder(
                            padding:
                                const EdgeInsets.only(bottom: 100, top: 16),
                            itemCount: locations.length,
                            itemBuilder: (context, index) {
                              final location = locations[index];
                              return LocationCard(
                                location: location,
                                onTap: () async {
                                  GoRouter.of(context)
                                      .go('/home/location/${location.slug}');
                                },
                              );
                            },
                          ),
                        ),
            ),
            if (_selectedSegment == 0 && _selectedLocation != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 32,
                child: Center(
                  child: GestureDetector(
                    onTap: () {}, // Optionally handle tap on card
                    child: Dismissible(
                      key: ValueKey(_selectedLocation!.id),
                      direction: DismissDirection.down,
                      onDismissed: (_) => _dismissLocationCard(),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 400),
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        child: Material(
                          color: Colors.transparent,
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.25),
                                      blurRadius: 24,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: LocationCard(
                                  location: _selectedLocation!,
                                  onTap: () async {
                                    GoRouter.of(context).go(
                                        '/home/location/${_selectedLocation!.slug}');
                                  },
                                ),
                              ),
                              Positioned(
                                top: 20, // moved further down
                                right: 30, // moved further left
                                child: GestureDetector(
                                  onTap: _dismissLocationCard,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: ColorConsts.kBackgroundColor
                                          .withOpacity(0.8),
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(Icons.close,
                                        size: 18,
                                        color: ColorConsts.kTextColor),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _ExploreAppBar extends StatelessWidget {
  final int selectedSegment; // 0: Map, 1: List
  final VoidCallback onSwitch;
  final int totalLocations;
  final String city;

  const _ExploreAppBar({
    Key? key,
    required this.selectedSegment,
    required this.onSwitch,
    required this.totalLocations,
    required this.city,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isMap = selectedSegment == 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            // color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: ColorConsts.kCardsColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ColorConsts.kBackgroundColor.withOpacity(0.8),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              IconButton.outlined(
                style: TextButton.styleFrom(
                  foregroundColor: ColorConsts.kTextColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onSwitch,
                icon: Icon(
                  isMap ? Icons.list : Icons.map_rounded,
                  size: 22,
                  color: ColorConsts.kTextColor,
                ),
              ),
              const Spacer(),
              Text(
                city,
                style: const TextStyle(
                  color: ColorConsts.kTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  '$totalLocations locations',
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
