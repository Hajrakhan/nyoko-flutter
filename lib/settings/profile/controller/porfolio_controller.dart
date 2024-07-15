import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/models/portfolio.dart';
import 'package:nyoko/models/updateemail.dart';
import 'package:nyoko/settings/account_settings/screens/delete_account.dart';
import 'package:nyoko/settings/profile/tabs/edit-profile-tab.dart';

class PortfolioController extends GetxController {
  RxList<PortfolioModel> portfolio = <PortfolioModel>[].obs;
  RxInt currentPage = 0.obs;
  RxString error = "".obs;
  RxBool isError = false.obs;

  getPortfolioBe() async {
    portfolio.value = await Portfolio.getPortfolio();

    portfolio.refresh();
  }

  uploadPortfolio(context) async {
    bool? temp = await checkForPermissions(context);
    if (temp == true) {
      ImagePicker()
          .pickMultiImage(
              maxHeight: 1000,
              maxWidth: 1000,
              imageQuality: 100,
              requestFullMetadata: false)
          .then((value) {
        if (value.isNotEmpty) {
          int allowedNo = 10 - portfolio.length;
          if (value.length > allowedNo) {
            value = value.take(allowedNo).toList();
          }
          EasyLoading.show(status: 'Uploading...');
          for (var i = 0; i < value.length; i++) {
            addPortfolioBe(value[i]).then((value) => {
                  EasyLoading.dismiss(),
                  isError.value = false,
                  error.value = 'Photos updated successfully'
                });
          }
        }
      });
    }
  }

  removePortfolio(id) {
    portfolio.removeWhere((element) => element.id.toString() == id);
  }

  Future<void> deletePortfolio(int id) async {
    await Portfolio.deletePortfolio(id).then((value) => {
          if (value == 200) {removePortfolio(id.toString())}
        });
  }

  Future<int> addPortfolioBe(XFile pf) async {
    var response = await Portfolio.addPortfolio(pf.path);
    //if the portfolio is added successfully
    if (response.statusCode == 201) {
      getPortfolioBe();
    }
    return response.statusCode;
  }
}
