import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/screens/packages/view.dart';
import 'package:nyoko/widgets/createpackagebtn.dart';
import 'package:nyoko/widgets/photoshoots/package.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class PackagesScreen extends StatefulWidget {
  static const routeName = 'packages';
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  int currentIndex = 0;
  String currency = 'USD';
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Provider.of<PackageProvider>(
      context,
      listen: false,
    ).getPackages();
  }

  @override
  initState() {
    super.initState();
    Provider.of<UserP>(context, listen: false).getCurrency().then((value) {
      setState(() {
        currency = value;
      });
    });
  }

  @override
  void didUpdateWidget(covariant PackagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    Provider.of<PackageProvider>(
      context,
      listen: false,
    ).getPackages();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(
            top: AlignmentConstants.topPadding,
            left: AlignmentConstants.horizontalPadding,
            right: AlignmentConstants.horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TopBar(title: 'Packages'),
            Expanded(
              flex: 9,
              child: SmartRefresher(
                controller: _refreshController,
                enablePullDown: true,
                onRefresh: () async {
                  Provider.of<PackageProvider>(context, listen: false)
                      .getPackages();
                  _refreshController.refreshCompleted();
                },
                child: SingleChildScrollView(
                    child: Consumer<PackageProvider>(
                  key: UniqueKey(),
                  builder: (context, PackageProvider value, child) {
                    if (value.isloading) {
                      //show button to create package
                      return Shimmer.fromColors(
                        baseColor: ColorConsts.kCardsColor,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            children: [
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    vertical:
                                        AlignmentConstants.spaceBetweenCards),
                                height: 200,
                                width: double.infinity,
                                color: Colors.white,
                              ),
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    vertical:
                                        AlignmentConstants.spaceBetweenCards),
                                height: 200,
                                width: double.infinity,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: value.packages.length + 1,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          if (value.packages.length >= 4) {
                            return Container();
                          } else if (value.packages.length < 4) {
                            return createpkgButton(context, () {
                              PersistentNavBarNavigator.pushNewScreen(context,
                                  screen: const CreatePkgWidget(),
                                  withNavBar: false);
                            });
                          }
                        }
                        return value.isloading
                            ? Shimmer.fromColors(
                                baseColor: Colors.black12,
                                highlightColor: Colors.grey[100]!,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.white,
                                  ),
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
                                      const SizedBox(
                                        height: 10,
                                      ),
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
                                    ' ${value.packages[index - 1].bookingItem!.price}',
                                image:
                                    '${value.packages[index - 1].bookingItem!.coverImage}',
                                location:
                                    '${value.packages[index - 1].location?.first.address}',
                                category:
                                    '${value.packages[index - 1].catagory?.name}',
                                onPressed: () {
                                  PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: ViewPackage(
                                        package: value.packages[index - 1],
                                      ),
                                      withNavBar: true);
                                },
                              );
                      },
                    );
                  },
                )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
