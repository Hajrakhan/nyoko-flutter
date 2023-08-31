import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/transection.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/income/topgrid.dart';
import 'package:nyoko/screens/account/widgets/income/withdrawcard.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class RevenueScreen extends StatefulWidget {
  static const routeName = '/revenue';
  const RevenueScreen({super.key});

  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends State<RevenueScreen> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    Future<List<Transaction>> transactions =
        Provider.of<ProfileP>(context, listen: false).getTransactions();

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
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // topGridIcome(),
              // const SizedBox(height: 20),
              FutureBuilder(
                future: transactions,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.hasData) {
                    return withdrawCard(
                        context,
                        int.parse(snapshot.data!
                            .map((e) => e.amount)
                            .reduce((value, element) => value + element)));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        margin: const EdgeInsets.only(top: 20),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(15),
                          //Kaccentcolor border
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 200,
                              height: 30,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Container(
                              width: 200,
                              height: 30,
                              color: Colors.white,
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            //full width rounded corner white button
                          ],
                        ),
                      ),
                    );
                  }

                  return Container();
                },
              ),

              const SizedBox(height: 20),
              // table for transactions
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: 30,
                  itemBuilder: (context, index) {
                    return Container(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: kAccentColor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '2021-05-20',
                            style: TextStyle(
                              color: kSecondaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: kFontFamily,
                            ),
                          ),
                          Text(
                            'Cash',
                            style: TextStyle(
                              color: kSecondaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: kFontFamily,
                            ),
                          ),
                          Text(
                            'QR200',
                            style: TextStyle(
                              color: kSecondaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: kFontFamily,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
