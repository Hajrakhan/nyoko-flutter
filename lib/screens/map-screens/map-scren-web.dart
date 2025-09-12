import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/footer.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/not-used-screen/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/screens/map-screens/controller/map_controller.dart';
import 'package:nyoko/not-used-screen/homescreen/widgets/user-lazy-loading.dart';

class HomeScreenWeb extends StatelessWidget {
  HomeScreenWeb({super.key});

  MapController controller = Get.put(MapController());

  @override
  Widget build(BuildContext context) {
    return MediaQuery.of(context).size.width > 900
        ? web(context)
        : app(context);
  }

  Widget web(context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        appBar: MyAppBar(),
        body: Center(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.12,
                  alignment: Alignment.center,
                  width: MediaQuery.of(context).size.width * 0.5,
                  child: SearchPhotographer(
                    isWeb: true,
                  ),
                ),
                Expanded(
                    child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10.0,
                          horizontal: 60,
                        ),
                        child: UserCardLazyLoading.web(context))),
                FooterComponent()
              ]),
        ));
  }

  Widget app(context) {
    return Scaffold(
        backgroundColor: ColorConsts.kBackgroundColor,
        body: SingleChildScrollView(
            child: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding,
              top: AlignmentConstants.topPadding),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: SearchPhotographer(
                    isWeb: false,
                  ),
                ),
                UserCardLazyLoading.app()
              ]),
        )));
  }
}
