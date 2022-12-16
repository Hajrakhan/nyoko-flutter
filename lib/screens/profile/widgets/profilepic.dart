import 'package:flutter/material.dart';

Widget profilePic({required String url}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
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
