import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  return Stack(
    children: [
      Container(
        height: 200,
        width: 200,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      Positioned(
        top: 0,
        right: 0,
        child: Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.close,
            color: Colors.red,
          ),
        ),
      ),
    ],
  );
}
