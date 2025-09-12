import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/screens/bookings-screen-web.dart';
import 'package:nyoko/not-used-screen/bookings/view-bookings/screens/bookings-screen.dart';

class PhotoshootScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return kIsWeb ? PhotoshootScreenWeb() : PhotoshootScreenApp();
      } else {
        return PhotoshootScreenApp();
      }
    });
  }
}
