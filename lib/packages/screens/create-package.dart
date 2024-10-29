import 'dart:io';

import 'package:flutter/material.dart';

import 'package:nyoko/Utils/consts/alignment_consts.dart';

import 'package:nyoko/becomeaph/become-photographer-web.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';

import 'package:nyoko/packages/widgets/create-pkg-form.dart';

class CreatePackage extends StatelessWidget {
  CreatePackage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
            child: Container(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Column(children: [
                  Column(
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 20),
                        child: CreatePkgForm(isWeb: false),
                      ),
                      const SizedBox(
                        height: AlignmentConstants.bottomPadding,
                      )
                    ],
                  )
                ]))));
  }
}

createPkgWeb(context) {
  showDialog(
      context: context,
      builder: (BuildContext context) => CustomDialog(
            height: MediaQuery.of(context).size.height * 0.7,
            width: MediaQuery.of(context).size.width * 0.45,
            widget: CreatePkgForm(isWeb: true),
          ));
}
