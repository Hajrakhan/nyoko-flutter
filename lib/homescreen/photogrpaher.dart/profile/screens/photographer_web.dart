import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/widgets/loading-app.dart';
import 'package:shimmer/shimmer.dart';

class PhotographerScreenWeb extends StatelessWidget {
  final int id;

  const PhotographerScreenWeb({Key? key, required this.id}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.of(context).size.width > 600
        ? web(context)
        : app(context);
  }

  Widget web(context) {
    double width1 = MediaQuery.of(context).size.width * 0.38;
    double width2 = MediaQuery.of(context).size.width * 0.38;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        appBar: MyAppBar(),
        body: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AlignmentConstants.getHorizontalPaddingWeb(context),
          ),
          child: shimmerLoading(width1, width2, context),
        ));
  }

  Widget app(context) {
    double portfolioHeight = MediaQuery.of(context).size.height * 0.51;

    return shimmerEffect(context, portfolioHeight);
  }

  Widget shimmerLoading(double width1, double width2, context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.only(top: 80),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: width1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Shimmer.fromColors(
                        baseColor: ColorConsts.kCardsColor,
                        highlightColor:
                            ColorConsts.kBodyTextColor.withOpacity(0.3),
                        direction: ShimmerDirection.ltr,
                        child: Container(
                          color: ColorConsts.kCardsColor.withOpacity(0.5),
                          margin: EdgeInsets.only(right: 25),
                          height: 150,
                          width: 150,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 170)),
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 130)),
                          Shimmer.fromColors(
                              baseColor: ColorConsts.kCardsColor,
                              highlightColor:
                                  ColorConsts.kBodyTextColor.withOpacity(0.3),
                              child: Container(
                                  color: ColorConsts.kCardsColor,
                                  height: 25,
                                  width: 50)),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
