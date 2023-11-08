import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/currency.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/common/widgets/buttons.dart';
import 'package:nyoko/screens/common/widgets/heading.dart';
import 'package:provider/provider.dart';

class ChangeCurrency extends StatefulWidget {
  static const routeName = 'change_currency';
  const ChangeCurrency({super.key});

  @override
  State<ChangeCurrency> createState() => _ChangeCurrencyState();
}

class _ChangeCurrencyState extends State<ChangeCurrency> {
  String? selectedValue = "USD";
  final _dropdownFormKey = GlobalKey<FormState>();
  final bool _isLoading = false;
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
      appBar: AppBar(
        title: const Text('Change Currency'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headingCommon('Change Currency'),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.all(AlignmentConstants.paddingInsideCards),
                decoration: BoxDecoration(
                  color: ColorConsts.kCommonContainerColor,
                  borderRadius:
                      BorderRadius.circular(AlignmentConstants.borderRadius),
                ),
                child: Column(
                  children: [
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
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: const BorderSide(
                                          color: Colors.black, width: 2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: const BorderSide(
                                          color: Colors.black, width: 2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    filled: true,
                                    fillColor: Colors.black38,
                                  ),
                                  validator: (value) => value == null
                                      ? "Select a Currency"
                                      : null,
                                  dropdownColor: Colors.black,
                                  value: selectedValue,
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      selectedValue = newValue!;
                                    });
                                  },
                                  items: dropdownItems);
                            }
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        cancelBtnCommon(
                            text: 'Cancel',
                            onPressed: () {
                              Navigator.of(context).pop();
                            }),
                        submitBtnCommon(
                            text: 'Update',
                            onPressed: () {
                              if (selectedValue != null) {
                                EasyLoading.show(status: 'loading...');

                                Provider.of<ProfileP>(context, listen: false)
                                    .updateCurrency(selectedValue!)
                                    .then((value) {
                                  if (value == 200) {
                                    Provider.of<PackageProvider>(context,
                                            listen: false)
                                        .setcurrentCurrency(selectedValue!);
                                    EasyLoading.showSuccess('Currency Updated');
                                  } else {
                                    EasyLoading.showError(
                                        'Something went wrong');
                                  }
                                  EasyLoading.dismiss();
                                });
                              }
                            }),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
