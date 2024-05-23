import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import 'package:nyoko/settings/profile/profile-controller.dart';

class ChangeCurrency extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.find();
    profileController.getMyCurrency();
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              const Text(
                'Add new currency',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              Obx(() => Column(
                    children: [
                      const SizedBox(height: 40),
                      profileController.error.value != ""
                          ? Container(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InfoWidget(
                                content: profileController.error.value!,
                                type: profileController.isError.value == true
                                    ? AppString.error
                                    : AppString.success,
                              ),
                            )
                          : const SizedBox.shrink(),
                      FutureBuilder(
                        future: profileController.getCurrency(),
                        builder: (context, snapshot) {
                          List<DropdownMenuItem<String>>? dropdownItems = [];
                          if (snapshot.hasData) {
                            List<CurrencyModel> currencies =
                                snapshot.data as List<CurrencyModel>;
                            for (var element in currencies) {
                              dropdownItems.add(
                                DropdownMenuItem(
                                  value: element.code,
                                  child: Text(element.code),
                                ),
                              );
                            }
                          }
                          if (snapshot.hasData) {
                            return DropdownButtonFormField(
                                icon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.white,
                                ),
                                decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                    borderSide: const BorderSide(
                                      color: ColorConsts.kInputFieldColor,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                        color: ColorConsts.kCardsColor,
                                        width: 2),
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 20),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AlignmentConstants.borderRadius),
                                  ),
                                  filled: true,
                                  fillColor: ColorConsts.kCardsColor,
                                ),
                                validator: (value) =>
                                    value == null ? "Select a Currency" : null,
                                dropdownColor: Colors.black,
                                value: profileController.myCurrency.value,
                                onChanged: (String? newValue) {
                                  profileController.myCurrency.value =
                                      newValue!;
                                },
                                items: dropdownItems);
                          }
                          return Shimmer.fromColors(
                              direction: ShimmerDirection.ltr,
                              baseColor: Colors.black38,
                              highlightColor: Colors.white38,
                              child: Container(
                                  decoration: BoxDecoration(
                                    color: ColorConsts.kCardsColor,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(6),
                                    ),
                                    border: Border.all(
                                      color: ColorConsts.kCardsColor,
                                      width: 0,
                                    ),
                                  ),
                                  height: 50,
                                  width:
                                      MediaQuery.of(context).size.width * 0.8));
                        },
                      ),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SettingButtons.cancelBtnCommon(
                              text: AppString.accountSettingCancelButton,
                              onPressed: () {
                                Navigator.of(context).pop();
                              }),
                          SettingButtons.submitBtnCommon(
                              text: 'Update',
                              onPressed: () =>
                                  profileController.updateCurrency(context)),
                        ],
                      ),
                    ],
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
