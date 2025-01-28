import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/message.dart';
import 'package:nyoko/becomeaph/widgets/custom-dialogue.dart';

class WebReusedWidgets {
  static Widget headingWidget(String title) => Text(title,
      style: const TextStyle(
          color: ColorConsts.kHeadingsAndLogosColor,
          letterSpacing: 0.1,
          fontSize: 32,
          fontWeight: FontWeight.w500,
          fontFamily: kFontFamily));

  static Widget bodyWidget(
      {required String title,
      int? maxLines,
      double? fontSize,
      Color color = ColorConsts.kBodyTextColor}) {
    return Text(title,
        maxLines: maxLines ?? 1,
        overflow: TextOverflow.ellipsis,
        style: WebStyles.h8(color, letterspacing: 0.3));
  }

  Widget backButton(context) {
    return Positioned(
      right: 0,
      child: InkResponse(
        onTap: () {
          Navigator.of(context).pop();
        },
        child: const Icon(
          Icons.close,
          color: ColorConsts.kBodyTextColor,
        ),
      ),
    );
  }

  successMessageBox(context, ScreenArguments args) {
    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            backgroundColor: ColorConsts.popupColor,
            content: StatefulBuilder(builder: (context, setState) {
              return SizedBox(
                  width: MediaQuery.of(context).size.width * 0.3,
                  child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: 1,
                      itemBuilder: (context1, index) {
                        return Container(
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.only(
                            left: 30,
                            right: 30,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                headingWidget(args.title),
                                const SizedBox(
                                  height: 20,
                                ),
                                Text(args.message,
                                    maxLines: 8,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: WebStyles.h8(
                                        ColorConsts.kBodyTextColor,
                                        letterspacing: 0.3)),
                                const SizedBox(
                                  height: 20,
                                ),
                                args.message2 != null
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 20,
                                        ),
                                        child: Text(args.message2!,
                                            maxLines: 8,
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            style: WebStyles.h8(
                                                ColorConsts.kBodyTextColor,
                                                letterspacing: 0.3)),
                                      )
                                    : const SizedBox(),
                                const SizedBox(
                                  height: 20,
                                ),
                                args.button != null
                                    ? WebbuttonCustom(
                                        context: context,
                                        title: args.button!,
                                        onPressed: () {
                                          Navigator.pop(context1);
                                          args.onPressed!();
                                        })
                                    : const SizedBox(),
                                const SizedBox(
                                  height: 20,
                                )
                              ],
                            ),
                          ),
                        );
                      }));
            })));
  }
}
