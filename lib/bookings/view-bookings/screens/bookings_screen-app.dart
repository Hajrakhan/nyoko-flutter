import 'package:flutter/material.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/bookings/view-bookings/screens/bookings-screen.dart';

class PhotoshootScreen extends StatelessWidget {
  const PhotoshootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotoshootScreenWeb();
      } else {
        return PhotoshootScreenApp();
      }
    });
  }
}
