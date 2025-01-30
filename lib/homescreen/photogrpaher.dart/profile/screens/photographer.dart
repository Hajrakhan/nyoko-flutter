import 'package:flutter/material.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_app.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer_web.dart';

class PhotographerScreen extends StatelessWidget {
  final int id;
  int chatId;
  int? bookingId;
  PhotographerScreen(
      {Key? key, required this.chatId, required this.id, this.bookingId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return PhotographerScreenWeb(
          id: id,
          chatId: chatId,
          bookingId: bookingId,
        );
      } else {
        return PhotographerScreenApp(
          id: id,
          bookingId: bookingId,
          chatId: chatId,
        );
      }
    });
  }
}
