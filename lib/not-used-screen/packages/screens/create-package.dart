import 'package:flutter/material.dart';

import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/reused-widgets/custom-dialogue.dart';

import 'package:nyoko/not-used-screen/packages/widgets/create-pkg-form.dart';

class CreatePackage extends StatelessWidget {
  CreatePackage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 20,
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: CreatePkgForm(isWeb: false),
            ),
            const SizedBox(
              height: AlignmentConstants.bottomPadding,
            ),
            AlignmentConstants().bottomPaddingConst(context)
          ],
        ),
      ),
    );
  }
}

createPkgWeb(context) {
  final yourScrollController = ScrollController();

  showDialog(
      context: context,
      builder: (BuildContext context) => CustomDialog(
          width: MediaQuery.of(context).size.width * 0.45,
          widget: Padding(
              padding: const EdgeInsets.only(top: 40.0),
              child: RawScrollbar(
                  thumbColor: ColorConsts.kCardsColor,
                  radius: const Radius.circular(20),
                  thumbVisibility: true,
                  controller: yourScrollController,
                  thickness: 10,
                  trackVisibility: true,
                  child: SingleChildScrollView(
                      controller: yourScrollController,
                      child: Padding(
                        padding: EdgeInsets.only(left: 15, right: 15),
                        child: CreatePkgForm(isWeb: true),
                      ))))));
}
