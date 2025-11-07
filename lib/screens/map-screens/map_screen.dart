import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/screens/map-screens/map-map.dart';
import 'package:nyoko/screens/map-screens/map-scren-web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  MapScreen({super.key});

  @override
  State<MapScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<MapScreen> {
  @override
  Widget build(BuildContext context) {
    // if (kIsWeb) {
    //   return HomeScreenWeb();
    return HomeScreenMap();
    // } else {
    // return HeatmapBody();
    // }
  }
}
