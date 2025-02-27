import 'package:flutter/material.dart';
import 'package:nyoko/admin/screens/users/users-list-app.dart';
import 'package:nyoko/admin/screens/users/users-list-web.dart';

class AdminUsersScreen extends StatelessWidget {
  AdminUsersScreen({super.key, required this.screenName});
  String screenName;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return UsersListScreenWeb(
          screenName: screenName,
        );
      } else {
        return UsersListScreenApp(
          screenName: screenName,
        );
      }
    });
  }
}
