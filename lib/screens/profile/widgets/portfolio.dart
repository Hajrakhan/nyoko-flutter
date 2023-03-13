import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/models/portfolio.dart';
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
                    return PortfolioButton(
                      context,
                      (() => {
                            //open the image picker
                            ImagePicker()
                                .pickImage(source: ImageSource.gallery)
                                .then((value) {
                              if (value != null) {
                                EasyLoading.show(status: 'Uploading...');
                                Provider.of<Portfolio_P>(context, listen: false)
                                    .addPortfolioBe(value)
                                    .then((value) => {
                                          setState(() {
                                            EasyLoading.showSuccess('Uploaded');
                                          }),
                                        });
                              }
                            }),
                          }),
                    );
                  }
                  return PortfolioElement(
                    url: value.getPortfolio[index - 1].file,
                    thumbnail: value.getPortfolio[index - 1].thumbnail ?? '',
                    id: value.getPortfolio[index - 1].id.toString(),
                  );
                },
              ),
            );
          },
        ));
  }
}
