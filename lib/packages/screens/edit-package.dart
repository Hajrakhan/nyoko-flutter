import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/packages/widgets/edit-package-form.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';

class EditPkgApp extends StatelessWidget {
  final PackageModel? pkg;
  EditPkgApp({
    super.key,
    this.pkg,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: backButton(context, onPressed: () {
        Navigator.of(context).pop();
      })),
      body: SingleChildScrollView(
        child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 0,
                  minWidth: double.infinity,
                ),
                child: EditPackageForm(
                  isWeb: false,
                ))),
      ),
    );
  }
}

editPkgWeb(context) {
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
                        child: EditPackageForm(isWeb: true),
                      ))))));
}
