import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/account/widgets/add_creditcard.dart';
import 'package:nyoko/screens/account/widgets/paypal_connect.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class PaymentsScreen extends StatefulWidget {
  static const routeName = 'add_payment';
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConsts.kBackgroundColor,
        elevation: 0,
        title: TopBar(
          title: 'NYOKO',
          logedIn: false,
        ),
      ),
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text(
                'Add Your Payment Method',
                style: TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: kFontFamily,
                ),
              ),
              addPaypal(context),
              addCraditCard(context)
            ],
          ),
        ),
      ),
    );
  }
}
