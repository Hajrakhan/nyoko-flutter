import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/not-used-screen/packages/packages-controller.dart';
import 'package:nyoko/not-used-screen/packages/screens/package-detail/view-web.dart';
import 'package:nyoko/not-used-screen/packages/screens/package-detail/view-mobile.dart';

class PackageDetailScreen extends StatelessWidget {
  int packageId;
  PackageDetailScreen({
    super.key,
    required this.packageId,
  });
  PackagesController packagesController = Get.put(PackagesController());
  final places = FlutterGooglePlacesSdk(envConsts().GOOGLE_MAP_API_KEY);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return PackageDetailWeb(
          packageId: packageId,
        );
      } else {
        return PackageDetailMobile(
          packageId: packageId,
        );
      }
    });
  }
}
