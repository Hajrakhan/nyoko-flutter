import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/screens/profile/widgets/edit.dart';
import 'package:nyoko/screens/profile/widgets/p_add_btn.dart';
import 'package:nyoko/screens/profile/widgets/portfolio_element.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class PotfolioWidget extends StatefulWidget {
  const PotfolioWidget({super.key});

  @override
  State<PotfolioWidget> createState() => _PotfolioWidgetState();
}

class _PotfolioWidgetState extends State<PotfolioWidget> {
  String? error;
  bool? isError;
  @override
  Widget build(BuildContext context) {
    return Consumer<Portfolio_P>(
      builder: (context, Portfolio_P value, child) {
        return SingleChildScrollView(
          child: Column(
            children: [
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: value.getPortfolio.length + 1,
                padding: EdgeInsets.only(top: 10),
                gridDelegate: //auto increase the main axis count
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 300,
                  childAspectRatio: 1 / 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    //if the porttfolio is more then 10 do not show the add button
                    if (value.getPortfolio.length >= 10) {
                      return Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: ColorConsts.kCardsColor,
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                          //dash border
                          border: Border.all(
                              color: ColorConsts.kCardsColor,
                              width: 2,
                              style: BorderStyle.solid),
                        ),
                        child: const Center(
                          child: Text(
                            'You can upload only 10 photos on your portfolio.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ColorConsts.kBodyTextColor,
                              fontSize: 12,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                      );
                    }
                    return PortfolioButton(
                      'Add Portfolio',
                      context,
                      () async {
                        bool? temp = await checkForPermissions(context);
                        if (temp == true) {
                          ImagePicker()
                              .pickMultiImage(
                                  maxHeight: 1000,
                                  maxWidth: 1000,
                                  imageQuality: 100)
                              .then((value) {
                            if (value.isNotEmpty) {
                              EasyLoading.show(status: 'Uploading...');
                              for (var i = 0; i < value.length; i++) {
                                Provider.of<Portfolio_P>(context, listen: false)
                                    .addPortfolioBe(value[i])
                                    .then((value) => {
                                          EasyLoading.dismiss(),
                                          setState(() {
                                            isError = false;
                                            error =
                                                'Photos updated successfully';
                                          }),
                                        });
                              }
                            }
                          });
                        }
                      },
                    );
                  }
                  return GestureDetector(
                    onTap: () {
                      showDialog(
                          barrierColor: Colors.black.withOpacity(0.6),
                          context: context,
                          builder: (context) {
                            int? _currentIndex = value.getPortfolio.indexWhere(
                                (element) =>
                                    element.id ==
                                    value.getPortfolio[index - 1].id);

                            return StatefulBuilder(
                                builder: (context, setState) {
                              return Stack(
                                children: [
                                  BackdropFilter(
                                    filter: ImageFilter.blur(
                                        sigmaX: 5.0, sigmaY: 5.0),
                                    child: AlertDialog(
                                      insetPadding: const EdgeInsets.only(
                                          left: 21,
                                          right: 21,
                                          bottom: 120,
                                          top: 10),
                                      contentPadding: const EdgeInsets.all(0),
                                      content: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Positioned(
                                            child: Container(
                                              width: 300,
                                              height: 350,
                                              color:
                                                  ColorConsts.kBackgroundColor,
                                              child: CachedNetworkImage(
                                                imageUrl: value
                                                    .getPortfolio![
                                                        _currentIndex!]
                                                    .file,
                                                fit: BoxFit
                                                    .contain, // Use BoxFit.contain to center and prevent stretching
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.95,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 0,
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.arrow_back_ios,
                                                size: 20,
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _currentIndex =
                                                      ((_currentIndex! - 1) %
                                                          value.getPortfolio
                                                              .length);
                                                });
                                              },
                                            ),
                                          ),
                                          Positioned(
                                            right: 0,
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.arrow_forward_ios,
                                                size: 20,
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _currentIndex =
                                                      ((_currentIndex! + 1) %
                                                          value.getPortfolio
                                                              .length);
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            });
                          });
                    },
                    child: PortfolioElement(
                      url: value.getPortfolio[index - 1].file,
                      thumbnail: value.getPortfolio[index - 1].thumbnail ?? '',
                      id: value.getPortfolio[index - 1].id.toString(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
