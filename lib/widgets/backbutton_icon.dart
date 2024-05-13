import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

Widget backButton(context, {Function()? onPressed}) => Padding(
      padding: const EdgeInsets.only(left: 10),
      child: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          iconSize: 20,
          color: const Color.fromRGBO(213, 211, 212, 1),
          onPressed: onPressed ??
              () {
                Navigator.pop(context);
                // GoRouter.of(context).pop();
              }),
    );
