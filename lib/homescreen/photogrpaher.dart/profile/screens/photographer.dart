import 'package:flutter/material.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_app.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';

class PhotographerScreen extends StatelessWidget {
  final int id;
  bool? fromChat;
  PhotographerScreen({
    Key? key,
    required this.fromChat,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotographerScreenWeb(
          id: id,
          fromChat: fromChat,
        );
      } else {
        return PhotographerScreenApp(
          id: id,
          fromChat: fromChat,
        );
      }
    });
  }
}
