import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';

class SetingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  const SetingsScreen({super.key});

  @override
  State<SetingsScreen> createState() => _SetingsScreenState();
}

class _SetingsScreenState extends State<SetingsScreen> {
  int currentIndex = 3;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'Nyoko',
          logedIn: false,
        ),
      ),
      body: Container(
        child: Text('Settings'),
      ),
      bottomNavigationBar: BottomBar(currentIndex: currentIndex),
    );
  }
}
