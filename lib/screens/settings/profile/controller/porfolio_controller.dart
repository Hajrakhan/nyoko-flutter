import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/functions/image_picker.dart';
import 'package:nyoko/Utils/text_consts/message_texts.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/screens/settings/profile/tabs/edit-profile-tab.dart';

class PortfolioController extends GetxController {
  RxList<PortfolioImage> portfolio = <PortfolioImage>[].obs;
  RxInt currentPage = 0.obs;
  RxString error = "".obs;
  RxBool isError = false.obs;
  int imagesLimit = 30;

  getPortfolioBe() async {
    portfolio.value = await Portfolio.getPortfolio();

    portfolio.refresh();
    // ignore: invalid_use_of_protected_member
    return portfolio.value;
  }

  uploadPortfolio(
    context,
  ) async {
    bool? temp = kIsWeb ? true : await checkForPermissions(context);
    if (temp == true) {
      pickImages(
        //landscape
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 80,
      ).then((value) {
        if (value != null) {
          if (value.isNotEmpty) {
            int allowedNo = imagesLimit - portfolio.length;
            if (value.length > allowedNo) {
              value = value.take(allowedNo).toList();
            }
            EasyLoading.show(status: 'Uploading...');
            for (var i = 0; i < value.length; i++) {
              addPortfolioBe(value[i]).then((value) => {
                    EasyLoading.dismiss(),
                    isError.value = false,
                    error.value = SuccessMessage.portfolioUploaded
                  });
            }
          }
        }
      });
    }
  }

  removePortfolio(
    id,
  ) {
    portfolio.removeWhere((element) => element.id.toString() == id);
  }

  Future<void> deletePortfolio(int id, context) async {
    error.value = "";
    isError.value = false;
    await Portfolio.deletePortfolio(id).then((value) => {
          if (value == 200)
            {
              showSnackBar(SuccessMessage.imageDeleted, true, context),
              removePortfolio(id.toString())
            }
        });
  }

  Future<int> addPortfolioBe(XFile pf) async {
    var response;
    if (kIsWeb) {
      Uint8List imageBytes = await pf.readAsBytes();
      response = await Portfolio.addPortfolioWeb(imageBytes);
    } else {
      response = await Portfolio.addPortfolio(pf.path);
    }
    if (response.statusCode == 201) {
      getPortfolioBe();
    }
    return response.statusCode;
  }
}
