import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/packages/packages-controller.dart';
import 'package:shimmer/shimmer.dart';

class PackagePortfolio extends StatelessWidget {
  PackagePortfolio({
    super.key,
  });
  PackagesController packagesController = Get.find();
  @override
  Widget build(BuildContext context) {
    final yourScrollController = ScrollController();
    return Scaffold(
        appBar: MyAppBar(),
        body: RawScrollbar(
            thumbColor: ColorConsts.kCardsColor,
            radius: const Radius.circular(20),
            thumbVisibility: true,
            controller: yourScrollController,
            thickness: 10,
            trackVisibility: true,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 30,
                  bottom: 30,
                  left: AlignmentConstants.getHorizontalPaddingWeb(context),
                  right: AlignmentConstants.getHorizontalPaddingWeb(context)),
              child: MasonryGridView.builder(
                controller: yourScrollController,
                gridDelegate:
                    const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of columns
                ),
                itemCount: packagesController
                    .selectedPackage.value.bookingItem!.portfolioImages!.length,
                mainAxisSpacing: 8, // Vertical spacing
                crossAxisSpacing: 8, // Horizontal spacing
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      packagesController.selectedPackage.value.bookingItem!
                          .portfolioImages![index].file,
                      fit: BoxFit.contain, // Maintain original dimensions
                    ),
                  );
                },
              ),
            )));
  }
}
