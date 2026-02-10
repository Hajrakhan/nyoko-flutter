import 'package:flutter/material.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-user/inbox-screen-app.dart';
import 'package:nyoko/notifications/screens/inbox/inbox-user/inbox-screen-web.dart';

class InboxScreen extends StatelessWidget {
  InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return InboxScreenWeb(
          role: "user",
        );
      } else {
        return InboxScreenApp();
      }
    });
  }
}
