import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';

class FeedBackScreen extends StatefulWidget {
  static const routeName = '/feedback';
  const FeedBackScreen({super.key});

  @override
  State<FeedBackScreen> createState() => _FeedBackScreenState();
}

class _FeedBackScreenState extends State<FeedBackScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: const Center(
        child: Text('FeedBack'),
      ),
      bottomNavigationBar: const BottomBar(
        currentIndex: 3,
      ),
    );
  }
}
