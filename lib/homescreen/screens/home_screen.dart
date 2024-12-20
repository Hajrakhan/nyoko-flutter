import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/backend/search.dart';
import 'package:nyoko/homescreen/models/searchedUser.dart';
import 'package:nyoko/homescreen/screens/home-screen-web.dart';
import 'package:nyoko/homescreen/screens/homescreen-app.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return HomeScreenWeb();
      } else {
        return HomeScreenApp();
      }
    });
  }
}
