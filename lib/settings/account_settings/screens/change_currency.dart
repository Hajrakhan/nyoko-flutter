import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/auth/widgets/web-resued-widget.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/settings/account_settings/account_setting_controller.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';

import 'package:shimmer/shimmer.dart';

import 'package:nyoko/settings/profile/controller/profile-controller.dart';

class ChangeCurrency extends StatelessWidget {
  AccountController accountController = Get.put(AccountController());

  @override
  Widget build(BuildContext context) {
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
              changeCurrencyWidget(context, false)
            ],
          ),
        ),
      ),
    );
  }
}

Widget changeCurrencyWidget(context, isWeb) {
  AccountController accountController = Get.find();
  ProfileController profileController = Get.put(ProfileController());
  profileController.getMyCurrency();
  return Obx(() => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isWeb
              ? WebReusedWidgets.headingWidget('Change Currency')
              : ReusedWidgets.headingWidget('Change Currency'),
          const SizedBox(height: 20),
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
          const SizedBox(height: 20),
          FutureBuilder(
            future: profileController.getCurrency(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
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
                        width: MediaQuery.of(context).size.width * 0.8));
              }

              List<DropdownMenuItem<String>>? dropdownItems = [];
              // if (snapshot.hasData) {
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
              // }
              return DropdownButtonFormField(
                isExpanded: true,
                dropdownColor: ColorConsts.kCardsColor,
                value: profileController.selectedCurrency.value,
                menuMaxHeight: 300,
                alignment: Alignment.centerLeft,
                decoration: InputDecoration(
                  label: const Text(
                    "Currency",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: ColorConsts.kBodyTextColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                    borderSide: const BorderSide(
                      color: ColorConsts.kInputFieldColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: ColorConsts.kCardsColor, width: 2),
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AlignmentConstants.borderRadius),
                  ),
                  filled: true,
                  fillColor: ColorConsts.kCardsColor,
                ),
                borderRadius: BorderRadius.circular(6),
                iconSize: 30,
                iconEnabledColor: ColorConsts.kBodyTextColor,
                hint: const Text(
                  "Select a Currency",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: ColorConsts.kBodyTextColor,
                  ),
                ),
                items: currencies
                    .map((e) => DropdownMenuItem<String>(
                          value: e.code,
                          child: Text(
                            e.code,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ))
                    .toList(),
                onChanged: (String? newValue) {
                  profileController.currency.value = newValue!;
                },
              );
              // return DropdownButtonFormField(
              //     menuMaxHeight: 300,
              //     icon: const Icon(
              //       Icons.arrow_drop_down,
              //       color: Colors.white,
              //     ),
              //     decoration: InputDecoration(
              //       focusedBorder: OutlineInputBorder(
              //         borderRadius: BorderRadius.circular(
              //             AlignmentConstants.borderRadius),
              //         borderSide: const BorderSide(
              //           color: ColorConsts.kInputFieldColor,
              //         ),
              //       ),
              //       enabledBorder: OutlineInputBorder(
              //         borderSide: const BorderSide(
              //             color: ColorConsts.kCardsColor, width: 2),
              //         borderRadius: BorderRadius.circular(
              //             AlignmentConstants.borderRadius),
              //       ),
              //       contentPadding: const EdgeInsets.symmetric(
              //           vertical: 10, horizontal: 20),
              //       border: OutlineInputBorder(
              //         borderRadius: BorderRadius.circular(
              //             AlignmentConstants.borderRadius),
              //       ),
              //       filled: true,
              //       fillColor: ColorConsts.kCardsColor,
              //     ),
              //     validator: (value) =>
              //         value == null ? "Select a Currency" : null,
              //     dropdownColor: Colors.black,
              //     value: profileController.selectedCurrency.value,
              //     onChanged: (String? newValue) {
              //       profileController.currency.value = newValue!;
              //     },
              //     items: dropdownItems);
            },
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SettingButtons.cancelBtnCommon(
                    isWeb: isWeb,
                    text: AppString.accountSettingCancelButton,
                    onPressed: () =>
                        accountController.onCancel(context, isWeb)),
              ),
              SizedBox(
                width: isWeb ? 30 : 20,
              ),
              Expanded(
                child: SettingButtons.submitBtnCommon(
                    isWeb: isWeb,
                    text: 'Update',
                    onPressed: () => profileController.updateCurrency(context)),
              ),
            ],
          ),
        ],
      ));
}
