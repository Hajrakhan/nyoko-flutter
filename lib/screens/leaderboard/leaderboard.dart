import 'package:flutter/material.dart';
import 'package:nyoko/screens/leaderboard/widgets/topthree.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';

class LeaderBoardScreen extends StatefulWidget {
  static const routeName = '/leaderboard';

  const LeaderBoardScreen({super.key});

  @override
  State<LeaderBoardScreen> createState() => _LeaderBoardScreenState();
}

class _LeaderBoardScreenState extends State<LeaderBoardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
      body: SingleChildScrollView(
        child: Column(
          children: [TopThreeLeaderBoard()],
        ),
      ),
    );
  }
}
