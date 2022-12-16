import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

Widget coverPic({required String url}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPortfolioButtonColor,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        image: DecorationImage(
          image: url == ''
              ? const NetworkImage('https://via.placeholder.com/150')
              : NetworkImage(url),
          fit: BoxFit.cover,
        ),
      ),
    ),
  );
}
