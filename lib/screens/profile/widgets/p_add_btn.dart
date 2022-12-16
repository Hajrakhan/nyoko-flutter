import 'package:flutter/material.dart';
import 'package:nyoko/backend/portfolio.dart';
import 'package:nyoko/consts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/providers/portfolio_p.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

Widget PortfolioButton(BuildContext context) {
  return TextButton(
    onPressed: () => {
      //open the image picker
      ImagePicker().pickImage(source: ImageSource.gallery).then((value) {
        if (value != null) {
          Portfolio.addPortfolio(value);
        }
      }),
    },
    child: Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPortfolioButtonColor,
        borderRadius: BorderRadius.circular(20),
        //dash border
        border: Border.all(
            color: kPortfolioButtonColor, width: 2, style: BorderStyle.solid),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Icon(
            Icons.add_box_outlined,
            color: kPortfolioButtonColor,
            size: 50,
          ),
          Text(
            'Add Portfolio',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 16,
              fontFamily: kFontFamily,
            ),
          ),
          Text(
            'Add a new photo by clicking here ',
            style: TextStyle(
              color: kPortfolioButtonIconColor,
              fontSize: 12,
              fontFamily: kFontFamily,
            ),
          ),
        ],
      ),
    ),
  );
}
