import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/homescreen/widgets/search_photographer.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreenWeb extends StatelessWidget {
  HomeScreenWeb({super.key});

  HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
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
                photographerTab(context),
              ]),
        ));
  }

  Widget photographerTab(context) => Expanded(
      child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(
            vertical: 10.0,
            horizontal: 60,
          ),
          child: UserCardLazyLoading.web(context)));
}
