import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class PackagesScreen extends StatefulWidget {
  static const routeName = '/packages';
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
        appBar: AppBar(
          title: AppBar(
            backgroundColor: kBackgroundColor,
            elevation: 0,
            title: TopBar(
              title: 'NYOKO',
              logedIn: false,
            ),
          ),
        ),
        body: Container(
          child: Center(
            child: Text('Dashboard'),
          ),
        ),
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: currentIndex)
            : BottomBar(
                currentIndex: currentIndex,
              ));
  }
}
