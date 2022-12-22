import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/createpackagebtn.dart';
import 'package:nyoko/widgets/photoshoots/package.dart';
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
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: SingleChildScrollView(
            child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              createpkgButton(context, () {}),
              const SizedBox(
                height: 20,
              ),
              packageCard(
                title: 'Wedding Package',
                price: '1000',
                category: 'Wedding',
                image: 'https://picsum.photos/250?image=9',
                location: 'Doha, Qatar',
                onPressed: () {},
              ),
            ],
          ),
        )),
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: 1)
            : BottomBar(
                currentIndex: 1,
              ));
  }
}
