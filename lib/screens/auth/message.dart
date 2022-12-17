import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/auth/widgets/heading.dart';
import 'package:nyoko/widgets/topbar.dart';

import 'widgets/text.dart';

class MessageScreen extends StatelessWidget {
  static const routeName = '/message';
  final ScreenArguments args;
  const MessageScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        //background image
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
                'https://images.unsplash.com/photo-1588001832198-c15cff59b078?ixlib=rb-4.0.3&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=687&q=80'),
            fit: BoxFit.cover,
            repeat: ImageRepeat.noRepeat,
            //darken the image
            opacity: 0.7,
            colorFilter: ColorFilter.mode(
              Colors.black54,
              BlendMode.darken,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(
                height: 60,
              ),
              TopBar(
                title: 'NYOKO',
                logedIn: false,
              ),
              const SizedBox(
                height: 50,
              ),
              headingCustom(title: args.title),
              const SizedBox(
                height: 20,
              ),
              textCustom(title: args.message, maxLines: 5),
              const SizedBox(
                height: 20,
              ),
              buttonCustom(
                title: args.button,
                onPressed: () {
                  //push named and clear stack
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      args.route, (Route<dynamic> route) => false);
                },
              ),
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
  final String button;
  final String route;

  ScreenArguments(
      {required this.title,
      required this.message,
      required this.button,
      required this.route});

  ScreenArguments.fromJson(Map<String, dynamic> json)
      : title = json['title'],
        message = json['message'],
        button = json['button'],
        route = json['route'];

  Map<String, dynamic> toJson() => {
        'title': title,
        'message': message,
        'button': button,
        'route': route,
      };
}
