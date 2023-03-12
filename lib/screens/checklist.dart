import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/packages/create.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:pie_chart/pie_chart.dart';

class ChecklistScreen extends StatefulWidget {
  static const routeName = '/checklist';

  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
        appBar: AppBar(title: TopBar(title: "NYOKO", logedIn: true)),
        body: Consumer<UserP>(builder: (context, UserP user, child) {
          return FutureBuilder(
              future: user.getChecklist(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: SpinKitDoubleBounce(
                    color: kSecondaryColor,
                    size: 50.0,
                  ));
                }
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      //checklist
                      Container(
                          child: Row(
                        children: [
                          const Text(
                            'Checklist',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 20),
                          ),
                        ],
                      )),
                      const SizedBox(height: 20),
                      //pie chart
                      PieChart(
                        totalValue: 100,
                        dataMap: {
                          'Completed': snapshot
                              .data!.profileCompletionPercentage
                              .toDouble(),
                          'Incomplete': snapshot
                                  .data!.profileCompletionPercentage
                                  .toDouble() -
                              100,
                        },
                        animationDuration: const Duration(milliseconds: 800),
                        chartLegendSpacing: 32,
                        chartRadius: MediaQuery.of(context).size.width / 3.2,
                        colorList: const [
                          kSecondaryColor,
                          kAccentColor,
                        ],
                        initialAngleInDegree: 0,
                        chartType: ChartType.ring,
                        ringStrokeWidth: 32,
                        centerText: snapshot.data!.profileCompletionPercentage
                            .toString(),
                        legendOptions: const LegendOptions(
                          showLegendsInRow: false,
                          legendPosition: LegendPosition.right,
                          showLegends: true,
                          legendShape: BoxShape.circle,
                          legendTextStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        chartValuesOptions: const ChartValuesOptions(
                          showChartValueBackground: true,
                          showChartValues: true,
                          showChartValuesInPercentage: false,
                          showChartValuesOutside: false,
                        ),
                      ),
                      const SizedBox(height: 50),
                      const Text(
                        'Profile Completion Steps',
                        style: TextStyle(
                            color: kSecondaryColor,
                            fontFamily: kFontFamily,
                            fontWeight: FontWeight.w600,
                            fontSize: 20),
                      ),
                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data!.profilePicture == true
                                ? const Icon(
                                    Icons.check_circle_outline,
                                    color: kSecondaryColor,
                                    size: 30,
                                  )
                                : const Icon(
                                    Icons.circle_outlined,
                                    color: kSecondaryColor,
                                    size: 30,
                                  ),
                            const SizedBox(width: 5),
                            const Text(
                              'Profile Picture Uploaded',
                              style: TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      const Icon(
                        Icons.arrow_downward,
                        color: kSecondaryColor,
                        size: 20,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data!.coverPhoto == true
                                ? const Icon(
                                    Icons.check_circle_outline,
                                    color: kSecondaryColor,
                                    size: 30,
                                  )
                                : const Icon(
                                    Icons.circle_outlined,
                                    color: kSecondaryColor,
                                    size: 30,
                                  ),
                            const SizedBox(
                              width: 5,
                            ),
                            const Text(
                              'Cover Picture Uploaded',
                              style: TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                      //downward arrow
                      const SizedBox(
                        height: 10,
                      ),
                      const Icon(
                        Icons.arrow_downward,
                        color: kSecondaryColor,
                        size: 20,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 20,
                            ),
                            snapshot.data!.portfolio == true
                                ? const Icon(
                                    Icons.check_circle_outline,
                                    color: kSecondaryColor,
                                    size: 30,
                                  )
                                : const Icon(
                                    Icons.circle_outlined,
                                    color: kSecondaryColor,
                                    size: 30,
                                  ),
                            const SizedBox(
                              width: 5,
                            ),
                            const Text(
                              'Upload  photo on portfolio',
                              style: TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                      //downward arrow
                      const SizedBox(
                        height: 10,
                      ),
                      const Icon(
                        Icons.arrow_downward,
                        color: kSecondaryColor,
                        size: 20,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatePkgWidget()));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: kPrimaryColor,
                              borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 20,
                              ),
                              snapshot.data!.bookingItem == true
                                  ? const Icon(
                                      Icons.check_circle_outline,
                                      color: kSecondaryColor,
                                      size: 30,
                                    )
                                  : const Icon(
                                      Icons.circle_outlined,
                                      color: kSecondaryColor,
                                      size: 30,
                                    ),
                              const SizedBox(
                                width: 5,
                              ),
                              const Text(
                                'Add at least 1 package',
                                style: TextStyle(
                                    color: kSecondaryColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              });
        }),
        bottomNavigationBar: const AuthBottomBar(
          currentIndex: 0,
        ));
  }
}
