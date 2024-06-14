import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';

class SuccessMessageScreen extends StatelessWidget {
  final ScreenArguments args;
  const SuccessMessageScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backButton(context, onPressed: args.onPressed)),
      body: Container(
        width: MediaQuery.of(context).size.width,
        //background image

        padding: const EdgeInsets.only(
            left: 20, right: 20, top: AlignmentConstants.topPadding - 50),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ReusedWidgets.headingWidget(args.title),
              const SizedBox(
                height: 20,
              ),
              ReusedWidgets.bodyWidget(title: args.message, maxLines: 8),
              const SizedBox(
                height: 20,
              ),
              args.message2 != null
                  ? Padding(
                      padding: const EdgeInsets.only(
                        bottom: 20,
                      ),
                      child: ReusedWidgets.bodyWidget(
                          title: args.message2!, maxLines: 8),
                    )
                  : const SizedBox(),
              args.button != null
                  ? buttonCustom(
                      context: context,
                      title: args.button!,
                      onPressed: args.onPressed)
                  : const SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}

class ScreenArguments {
  final String title;
  final String message;
  final String? message2;

  final String? button;
  final Function()? onPressed;

  ScreenArguments({
    required this.title,
    required this.message,
    required this.message2,
    required this.button,
    this.onPressed,
  });

  ScreenArguments.fromJson(Map<String, dynamic> json)
      : title = json['title'],
        message = json['message'],
        message2 = json['message2'],
        button = json['button'],
        onPressed = json['onPressed'];

  Map<String, dynamic> toJson() => {
        'title': title,
        'message': message,
        'message2': message2,
        'button': button,
        'onPressed': onPressed,
      };
}
