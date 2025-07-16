import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/homescreen/screens/home-screen-map.dart';
import 'package:nyoko/homescreen/screens/home-screen-web.dart';
import 'package:nyoko/homescreen/screens/homescreen-new-app.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    // if (kIsWeb) {
    // return HomeScreenWeb();
    // } else {
    return HomeScreenMap();
    // }
  }
}
