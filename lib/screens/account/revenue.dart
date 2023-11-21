import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/income/withdrawcard.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class RevenueScreen extends StatefulWidget {
  static const routeName = 'revenue';
  const RevenueScreen({Key? key}) : super(key: key);

  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends State<RevenueScreen> {
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(
              left: AlignmentConstants.horizontalPadding,
              right: AlignmentConstants.horizontalPadding),
          child: Column(
            children: [
              FutureBuilder<List<Transaction>>(
                future: Provider.of<ProfileP>(context).getTransactions(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.hasData &&
                      snapshot.data!.isNotEmpty) {
                    int totalAmount = snapshot.data!
                        .map((e) => double.tryParse(e.amount) ?? 0.0)
                        .reduce((value, element) => value + element)
                        .toInt();

                    if (snapshot.data!.isEmpty) {
                      return withdrawCard(context, 0);
                    }
                    return withdrawCard(context, totalAmount);
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Shimmer.fromColors(
                      baseColor: Colors.black38,
                      highlightColor: Colors.grey[700]!,
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.only(top: 20),
                        // padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(15),
                          //kCardsColor border
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 200,
                              height: 41,
                              color: Colors.white,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              width: 200,
                              height: 30,
                              color: Colors.white,
                            ),
                            const SizedBox(
                              height: 30,
                            ),
                            //full width rounded corner white button
                          ],
                        ),
                      ),
                    );
                  }

                  return withdrawCard(context, 0);
                },
              ),

              const SizedBox(height: 20),
              // table for transactions
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                decoration: BoxDecoration(
                  color: ColorConsts.kCardsColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FutureBuilder<List<Transaction>>(
                    future: Provider.of<ProfileP>(context).getTransactions(),
                    builder: (context, snapshot) {
                      if (snapshot.data != null) {
                        if (snapshot.data!.isEmpty) {
                          return Container(
                            height: 300,
                            width: MediaQuery.of(context).size.width,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                //No Transactions
                                Text(
                                  'No Transactions',
                                  style: TextStyle(
                                    color: ColorConsts.kHeadingsAndLogosColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: kFontFamily,
                                  ),
                                ),

                                SizedBox(
                                  height: 10,
                                ),

                                //No Transactions
                              ],
                            ),
                          );
                        }
                        if (snapshot.hasData) {
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: ColorConsts.kCardsColor,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        dateTimeConverterWhole(
                                            snapshot.data![0].created),
                                        style: const TextStyle(
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: kFontFamily,
                                        ),
                                      ),
                                      const Text(
                                        'Cash',
                                        style: TextStyle(
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: kFontFamily,
                                        ),
                                      ),
                                      Text(
                                        snapshot.data![0].amount,
                                        style: const TextStyle(
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: kFontFamily,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 30,
                            itemBuilder: (context, index) {
                              return Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: ColorConsts.kCardsColor,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.black38,
                                    ),
                                    Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.grey[700]!,
                                    ),
                                    Container(
                                      width: 100,
                                      height: 20,
                                      color: Colors.black38,
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                        //if we have no data
                        return Container(
                          height: 300,
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              //No Transactions
                              Text(
                                'No Transactions',
                                style: TextStyle(
                                  color: ColorConsts.kHeadingsAndLogosColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: kFontFamily,
                                ),
                              ),

                              SizedBox(
                                height: 10,
                              ),

                              //No Transactions
                            ],
                          ),
                        );
                      }
                      return Container(
                          height: 250,
                          width: MediaQuery.of(context).size.width,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child:
                              const Center(child: CircularProgressIndicator()));
                    }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
