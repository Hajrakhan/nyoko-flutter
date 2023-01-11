import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/createpackagebtn.dart';
import 'package:nyoko/widgets/photoshoots/package.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class PackagesScreen extends StatefulWidget {
  static const routeName = '/packages';
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  int currentIndex = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Provider.of<PackageProvider>(
      context,
      listen: false,
    ).getPackages();
  }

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
          child: Consumer<PackageProvider>(
            builder: (context, PackageProvider value, child) {
              if (value.packages.isEmpty) {
                //show button to create package
                return createpkgButton(context, () {
                  Navigator.of(context).pushNamed('/createPkg');
                });
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: value.packages.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return createpkgButton(context, () {
                      Navigator.of(context).pushNamed('/createPkg');
                    });
                  }
                  return value.getIsLoading
                      ? Shimmer.fromColors(
                          baseColor: Colors.black12,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            margin: EdgeInsets.only(bottom: 20),
                            child: Column(
                              children: [
                                Container(
                                  height: 200,
                                  width: double.infinity,
                                  color: Colors.white,
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Container(
                                  height: 200,
                                  width: double.infinity,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        )
                      : packageCard(
                          title:
                              '${value.packages[index - 1].bookingItem!.name}',
                          price:
                              '${value.packages[index - 1].bookingItem!.price}',
                          image:
                              '${value.packages[index - 1].bookingItem!.coverImage}',
                          location:
                              '${value.packages[index - 1].location![0].address}',
                          category:
                              '${value.packages[index - 1].catagory?.name}',
                          onPressed: () {},
                        );
                },
              );
            },
          ),
        )),
        bottomNavigationBar: isPhotographer
            ? AuthBottomBar(currentIndex: 1)
            : BottomBar(
                currentIndex: 1,
              ));
  }
}
