import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class NoPhotoshoot extends StatelessWidget {
  NoPhotoshoot({super.key, this.index});
  int? index;
  String text = '';
  @override
  Widget build(BuildContext context) {
    switch (index) {
      case 1:
        text = 'You currently don\'t have any upcoming photoshoots';
        break;
      case 2:
        text = 'You currently don\'t have any completed photoshoots';
        break;
      case 3:
        text = 'You currently don\'t have any cancelled photoshoots';
        break;
      case 4:
        text = 'You currently don\'t have any cancelled photoshoots';
        break;
      default:
        text = 'You currently don\'t have any photoshoots';
    }
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 10,
          ),
          const Text('No Bookings Found',
              style: TextStyle(
                  color: ColorConsts.kHeadingsAndLogosColor,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 18)),
          const SizedBox(
            height: 10,
          ),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: ColorConsts.kBodyTextColor,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                  fontSize: 14)),
        ],
      ),
    );
  }
}
