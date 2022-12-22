import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';

class DropDownSelector extends StatelessWidget {
  const DropDownSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: DropdownButtonFormField(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          filled: true,
          fillColor: const Color(0xff1E1E1E),
        ),
        focusColor: Colors.white,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: 16,
        ),
        menuMaxHeight: 200,
        items: const [
          DropdownMenuItem(
            value: 'All notifications',
            child: Text('All Notifications'),
          ),
          DropdownMenuItem(
            value: 'unread',
            child: Text('Unread'),
          ),
        ],
        dropdownColor: const Color(0xff1E1E1E),
        icon: const Icon(Icons.arrow_drop_down),
        onChanged: (value) {},
        value: 'All notifications',
      ),
    );
  }
}
