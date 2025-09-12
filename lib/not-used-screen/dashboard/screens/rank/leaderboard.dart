import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/navigation/web-app-bar.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/rank/leaderboard-app.dart';
import 'package:nyoko/not-used-screen/dashboard/screens/rank/leaderboard-web.dart';
import 'package:nyoko/main.dart';
import '../../dashboard-controller.dart';

class LeaderBoardScreen extends StatelessWidget {
  LeaderBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        extendBody: true,
        body: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth > 900) {
            return LeaderboardScreenWeb();
          } else {
            return LeaderboardAppScreen();
          }
        }));
  }
}
