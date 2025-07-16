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
            ))
        .toSet();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.mapLocationsLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final locations = controller.mapLocations;
        return Stack(
          children: [
            Positioned.fill(
              child: _selectedSegment == 0
                  ? GoogleMap(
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
                                      .go('location/${location.slug}');
                                },
                              );
                            },
                          ),
                        ),
            ),
            Positioned(
              left: 40,
              right: 40,
              bottom: 32,
              child: _SegmentedControl(
                selectedSegment: _selectedSegment,
                onChanged: (int value) {
                  setState(() {
                    _selectedSegment = value;
                    if (_selectedSegment == 0) {
                      _mapKey = UniqueKey();
                      _mapController = null;
                      _controller = Completer<GoogleMapController>();
                    } else {
                      _mapController = null;
                    }
                  });
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  final int selectedSegment;
  final ValueChanged<int> onChanged;

  const _SegmentedControl({
    Key? key,
    required this.selectedSegment,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: ColorConsts.kBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CupertinoSlidingSegmentedControl<int>(
          backgroundColor: ColorConsts.kBackgroundColor,
          thumbColor: ColorConsts.kHighlightColor,
          groupValue: selectedSegment,
          children: {
            0: _SegmentButton(
              icon: Icons.map,
              label: 'Map',
              selected: selectedSegment == 0,
            ),
            1: _SegmentButton(
              icon: Icons.list,
              label: 'List',
              selected: selectedSegment == 1,
            ),
          },
          onValueChanged: (int? value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _SegmentButton({
    Key? key,
    required this.icon,
    required this.label,
    required this.selected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        selected ? ColorConsts.kTextColor : ColorConsts.kBodyTextColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
