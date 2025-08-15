import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/screens/map-screens/map-map.dart';
import 'package:nyoko/screens/map-screens/map-scren-web.dart';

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
    // } else {
    return HomeScreenMap();
    // }
  }
}
