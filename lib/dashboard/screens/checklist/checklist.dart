import 'package:flutter/material.dart';
import 'package:nyoko/dashboard/screens/checklist/checklist-app.dart';
import 'package:nyoko/dashboard/screens/checklist/checklist-screen-web.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return ChecklistScreenWeb(
          isWeb: true,
        );
      } else {
        return ChecklistScreenApp();
      }
    });
  }
}
