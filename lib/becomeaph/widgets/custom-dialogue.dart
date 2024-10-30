import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class CustomDialog extends StatelessWidget {
  CustomDialog(
      {this.widget,
      this.width,
      this.showCrossButton = true,
      required this.height});
  double? width;
  Widget? widget;
  double height;
  bool showCrossButton;

  @override
  Widget build(BuildContext context) {
    final yourScrollController = ScrollController();

    return AlertDialog(
        backgroundColor: ColorConsts.popupColor,
        content: StatefulBuilder(builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showCrossButton)
                Row(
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
              const SizedBox(height: 10),
              SizedBox(
                height: height,
                width: width,
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thumbColor:
                        WidgetStateProperty.all(ColorConsts.kBackgroundColor),
                    radius: const Radius.circular(20),
                  ),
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
                            padding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 15,
                            ),
                            child: widget),
                      )),
                ),
              ),
            ],
          );
        }));
  }
}
