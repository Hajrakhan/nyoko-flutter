import 'package:flutter/material.dart';
import 'package:qap/screens/map-screens/map-map.dart';

class MapScreen extends StatefulWidget {
  MapScreen({super.key});

  @override
  State<MapScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<MapScreen> {
  @override
  Widget build(BuildContext context) {
    return HomeScreenMap();
  }
}
