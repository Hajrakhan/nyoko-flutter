import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

import 'widgets/text.dart';

class MessageScreen extends StatelessWidget {
  static const routeName = '/message';
  final ScreenArguments args;
  const MessageScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: backButton(context)),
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
              headingCustom(title: args.title),
              const SizedBox(
                height: 20,
              ),
              textCustom(title: args.message, maxLines: 8),
              const SizedBox(
                height: 20,
              ),
              args.message2 != null
                  ? Padding(
                      padding: const EdgeInsets.only(
                        bottom: 20,
                      ),
                      child: textCustom(title: args.message, maxLines: 8),
                    )
                  : SizedBox(),
              args.button != null
                  ? buttonCustom(
                      title: args.button!,
                      onPressed: () {
                        //push named and clear stack
                        // Navigator.of(context).pushNamedAndRemoveUntil(
                        //     args.route, (Route<dynamic> route) => false);
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: args.route!,
                          withNavBar: true,
                          pageTransitionAnimation:
                              PageTransitionAnimation.cupertino,
                        );
                      },
                    )
                  : SizedBox(),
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
  final Widget? route;

  ScreenArguments(
      {required this.title,
      required this.message,
      required this.message2,
      required this.button,
      this.route});

  ScreenArguments.fromJson(Map<String, dynamic> json)
      : title = json['title'],
        message = json['message'],
        message2 = json['message2'],
        button = json['button'],
        route = json['route'];

  Map<String, dynamic> toJson() => {
        'title': title,
        'message': message,
        'message2': message2,
        'button': button,
        'route': route,
      };
}
