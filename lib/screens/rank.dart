import 'package:flutter/material.dart';
import 'package:nyoko/screens/leaderboard/widgets/topthree.dart';
import 'package:nyoko/widgets/topbar.dart';

class RankScreen extends StatefulWidget {
  const RankScreen({super.key});

  @override
  State<RankScreen> createState() => _RankScreenState();
}

class _RankScreenState extends State<RankScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
        body: SingleChildScrollView(
            child: Column(
          children: [
            //top three users
            //TopThreeLeaderBoard(),
            //other 10 users
            //other users
          ],
        )));
  }
}
