import 'package:flutter/material.dart';
import 'package:nyoko/notifications/screens/messages/messages-web.dart';
import 'package:nyoko/notifications/screens/messages/messaging-app.dart';

class MessagingScreen extends StatelessWidget {
  MessagingScreen(
      {super.key,
      required this.chatId,
      this.name,
      this.avatar,
      this.id,
      this.inInbox});
  final int chatId;
  String? name;
  final int? id;
  String? avatar;
  bool? inInbox;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return MessagingScreenWeb(
          chatId: chatId,
          name: name,
          id: id,
          inInbox: inInbox,
          avatar: avatar,
        );
      } else {
        return MessagingScreenApp(
          chatId: chatId,
          name: name,
          id: id,
          avatar: avatar,
        );
      }
    });
  }
}
