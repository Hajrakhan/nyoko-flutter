import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class CustomDialog extends StatelessWidget {
  CustomDialog(
      {this.widget,
      this.width,
      this.padding = 15,
      this.showCrossButton = true,
      this.color = ColorConsts.popupColor,
      this.leftIcon});
  double? width;
  Widget? widget;
  bool showCrossButton;
  double padding;

  Color color;
  Widget? leftIcon;
  @override
  Widget build(BuildContext context) {
    final yourScrollController = ScrollController();

    return AlertDialog(
        backgroundColor: color,
        content: StatefulBuilder(builder: (context, setState) {
          return SizedBox(
            width: width,
            child: Stack(
              children: <Widget>[
                if (showCrossButton)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkResponse(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: const Icon(
                            Icons.close,
                            color: ColorConsts.kBodyTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                        padding: EdgeInsets.only(left: padding),
                        child: leftIcon ?? SizedBox())),
                Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: RawScrollbar(
                      thumbColor: ColorConsts.kCardsColor,
                      radius: const Radius.circular(20),
                      thumbVisibility: true,
                      controller: yourScrollController,
                      thickness: 10,
                      trackVisibility: true,
                      child: SingleChildScrollView(
                        controller: yourScrollController,
                        child: Padding(
                            padding:
                                EdgeInsets.only(left: padding, right: padding),
                            child: widget),
                      )),
                ),
              ],
            ),
          );
        }));
  }
}
