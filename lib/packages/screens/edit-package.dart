import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/packages/screens/create-package.dart';
import 'package:nyoko/packages/widgets/create-pkg-form.dart';
import 'package:nyoko/packages/widgets/edit-package-form.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';

class EditPkgApp extends StatelessWidget {
  final PackageModel? pkg;
  final int index;
  EditPkgApp({super.key, this.pkg, required this.index});
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: backButton(context, onPressed: () {
        Navigator.of(context).pop();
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
                  index: index,
                  isWeb: false,
                ))),
      ),
    );
  }
}

editPkgWeb(context, index) {
  showDialog(
      context: context,
      builder: (BuildContext context) => CustomDialog(
            height: MediaQuery.of(context).size.height * 0.7,
            width: MediaQuery.of(context).size.width * 0.45,
            widget: EditPackageForm(index: index, isWeb: true),
          ));
}
