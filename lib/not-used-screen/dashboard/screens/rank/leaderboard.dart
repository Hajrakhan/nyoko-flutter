import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/alignment_consts.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/Utils/navigation/web-app-bar.dart';
import 'package:qpc/not-used-screen/dashboard/screens/rank/leaderboard-app.dart';
import 'package:qpc/not-used-screen/dashboard/screens/rank/leaderboard-web.dart';
import 'package:qpc/main.dart';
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
