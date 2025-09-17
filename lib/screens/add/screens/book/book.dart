import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/not-used-screen/packages/packages-controller.dart';
import 'package:nyoko/screens/add/screens/book/book-now.dart';
import 'package:nyoko/screens/add/screens/book/book-web.dart';
import 'package:nyoko/not-used-screen/packages/screens/package-detail/view-web.dart';
import 'package:nyoko/not-used-screen/packages/screens/package-detail/view-mobile.dart';

class BookNowScreen extends StatelessWidget {
  final int? locationId;
  const BookNowScreen({super.key, this.locationId});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 600) {
        return BooknowScreenWeb(
          locationId: locationId,
        );
      } else {
        // return RequestQuoteScreen(locationId: locationId);
        return BooknowScreenMobile(locationId: locationId);
      }
    });
  }
}
