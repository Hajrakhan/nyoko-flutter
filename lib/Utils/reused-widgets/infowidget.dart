import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';

class InfoWidget extends StatefulWidget {
  final String? content;
  final String type;

  const InfoWidget({Key? key, required this.content, required this.type})
      : super(key: key);

  @override
  _InfoWidgetState createState() => _InfoWidgetState();
}

class _InfoWidgetState extends State<InfoWidget> {
  bool _isVisible = true;

  @override
  void initState() {
    if (widget.type == 'success') {
      Timer(const Duration(seconds: 4), () {
        if (this.mounted) {
          setState(() {
            _isVisible = false;
          });
        }
      });
    }
    super.initState();
  }

  @override
  void didUpdateWidget(InfoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Reset _isVisible to true when the widget is updated
    _isVisible = true;

    if (widget.type == AppString.success) {
      Timer(const Duration(seconds: 4), () {
        setState(() {
          _isVisible = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) {
      return const SizedBox.shrink();
    }
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: widget.type == AppString.error
            ? const Color.fromARGB(255, 255, 69, 58).withOpacity(0.22)
            : const Color.fromARGB(255, 52, 199, 89).withOpacity(0.22),

        borderRadius: BorderRadius.circular(7),
        //red colour border
        border: Border.all(
          color: widget.type == AppString.error
              ? const Color.fromARGB(255, 255, 69, 58)
              : const Color.fromARGB(255, 52, 199, 89),
          width: 1,
        ),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.type == AppString.error)
              SvgPicture.asset(
                AppIcons.errorIcon,
              ),
            if (widget.type == 'success')
              SvgPicture.asset(
                'assets/icons/sucess.svg',
              ),
            const SizedBox(
              width: 9,
            ),
            Flexible(
              child: Text(
                widget.content!,
                style: const TextStyle(
                  fontFamily: kFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color.fromARGB(255, 238, 238, 238),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
