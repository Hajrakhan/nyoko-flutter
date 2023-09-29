import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:nyoko/screens/profile/widgets/p_add_btn.dart';
import 'package:nyoko/screens/profile/widgets/portfolio_element.dart';
import 'package:provider/provider.dart';

class PotfolioWidget extends StatefulWidget {
  const PotfolioWidget({super.key});

  @override
  State<PotfolioWidget> createState() => _PotfolioWidgetState();
}

class _PotfolioWidgetState extends State<PotfolioWidget> {
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Consumer<Portfolio_P>(
          builder: (context, Portfolio_P value, child) {
            return SingleChildScrollView(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: value.getPortfolio.length + 1,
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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: kPortfolioButtonColor,
                          borderRadius: BorderRadius.circular(20),
                          //dash border
                          border: Border.all(
                              color: kPortfolioButtonColor,
                              width: 2,
                              style: BorderStyle.solid),
                        ),
                        child: const Center(
                          child: Text(
                            'You can upload only 10 photos on your portfolio.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: kPortfolioButtonIconColor,
                              fontSize: 12,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ),
                      );
                    }
                    return PortfolioButton(
                      context,
                      (() => {
                            //open the image picker
                            // ImagePicker()
                            //     .pickImage(source: ImageSource.gallery)
                            //     .then((value) {
                            //   if (value != null) {
                            //     EasyLoading.show(status: 'Uploading...');
                            //     Provider.of<Portfolio_P>(context, listen: false)
                            //         .addPortfolioBe(value)
                            //         .then((value) => {
                            //               setState(() {
                            //                 EasyLoading.showSuccess('Uploaded');
                            //               }),
                            //             });
                            //   }
                            // }),
                            ImagePicker()
                                .pickMultiImage(
                                    maxHeight: 1000,
                                    maxWidth: 1000,
                                    imageQuality: 100)
                                .then((value) {
                              if (value.isNotEmpty) {
                                EasyLoading.show(status: 'Uploading...');
                                for (var i = 0; i < value.length; i++) {
                                  Provider.of<Portfolio_P>(context,
                                          listen: false)
                                      .addPortfolioBe(value[i])
                                      .then((value) => {
                                            setState(() {
                                              EasyLoading.showSuccess(
                                                  'Uploaded');
                                            }),
                                          });
                                }
                              }
                            })
                          }),
                    );
                  }
                  return GestureDetector(
                    onTap: () {
                      //show image in full screen using hero animation in a dialog
                      showDialog(
                          context: context,
                          barrierColor: Colors.black54,
                          builder: (BuildContext context) {
                            return Dialog(
                              elevation: 50,
                              backgroundColor: Colors.transparent,
                              child: Stack(
                                children: [
                                  CarouselSlider(
                                    options: CarouselOptions(
                                      animateToClosest: false,
                                      viewportFraction: 1.0,
                                      autoPlay: false,
                                      enlargeCenterPage: true,
                                      scrollDirection: Axis.horizontal,
                                    ),
                                    items: value.getPortfolio
                                        .map((e) => Hero(
                                              tag: e.id.toString(),
                                              child: Image.network(
                                                e.file,
                                                fit: BoxFit.cover,
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: IconButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: const Icon(
                                        Icons.close,
                                        color: kTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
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
            );
          },
        ));
  }
}
