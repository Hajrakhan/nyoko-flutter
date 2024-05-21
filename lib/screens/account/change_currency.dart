import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ChangeCurrency extends StatefulWidget {
  const ChangeCurrency({super.key});

  @override
  State<ChangeCurrency> createState() => _ChangeCurrencyState();
}

class _ChangeCurrencyState extends State<ChangeCurrency> {
  String? selectedValue = "USD";
  final _dropdownFormKey = GlobalKey<FormState>();
  final bool _isLoading = false;
  String? error;
  bool? isError;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Provider.of<UserP>(context, listen: false).getCurrency().then((value) => {
          setState(() {
            selectedValue = value;
          })
        });
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();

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
              Column(
                children: [
                  const SizedBox(height: 40),
                  error != null
                      ? Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoWidget(
                            content: error!,
                            type: isError == true
                                ? AppString.error
                                : AppString.success,
                          ),
                        )
                      : const SizedBox.shrink(),
                  Consumer<ProfileP>(
                    builder: (context, ProfileP profileP, child) {
                      return FutureBuilder(
                        future: profileP.getCurrency(),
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
                                value: selectedValue,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    selectedValue = newValue!;
                                  });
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
                      );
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
                          onPressed: () {
                            if (selectedValue != null) {
                              EasyLoading.show(status: 'loading...');

                              Provider.of<ProfileP>(context, listen: false)
                                  .updateCurrency(selectedValue!)
                                  .then((value) {
                                EasyLoading.dismiss();
                                Provider.of<PackageProvider>(context,
                                        listen: false)
                                    .getPackages();

                                if (value == 200) {
                                  Provider.of<PackageProvider>(context,
                                          listen: false)
                                      .setcurrentCurrency(selectedValue!);
                                  Provider.of<PackageProvider>(context,
                                          listen: false)
                                      .getPackages();
                                  setState(() {
                                    isError = false;
                                    error = 'Currency Updated Successfully';
                                  });
                                } else {
                                  setState(() {
                                    isError = false;
                                    error = 'Something went wrong';
                                  });
                                }
                              });
                            }
                          }),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
