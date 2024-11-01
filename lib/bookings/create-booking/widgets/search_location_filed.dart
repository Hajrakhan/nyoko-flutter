import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/env_file.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AutoCompleteTextField extends StatefulWidget {
  const AutoCompleteTextField({super.key});

  @override
  State<AutoCompleteTextField> createState() => _AutoCompleteTextFieldState();
}

class _AutoCompleteTextFieldState extends State<AutoCompleteTextField> {
  @override
  Widget build(BuildContext context) {
    var controller = TextEditingController();
    List<dynamic> placeList = [];

    void getSuggestion(String input) async {
      String kPLACES_API_KEY = envConsts().GOOGLE_MAP_API_KEY;
      String baseURL =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json';
      String request = '$baseURL?input=$input&key=$kPLACES_API_KEY';
      var response = await http.get(Uri.parse(request));
      if (response.statusCode == 200) {
        setState(() {
          placeList = json.decode(response.body)['predictions'];
        });
      } else {
        throw Exception('Failed to load predictions');
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        inputField(
            title: 'Search Location',
            required: true,
            controller: controller,
            inputType: TextInputType.text,
            obscureText: false,
            enabled: true,
            onChanged: (value) async {
              getSuggestion(controller.text);
            },
            validator: Validators.locationValidation),
        Align(
          alignment: Alignment.topCenter,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: "Seek your location here",
              focusColor: Colors.white,
              floatingLabelBehavior: FloatingLabelBehavior.never,
              prefixIcon: const Icon(Icons.map),
              suffixIcon: IconButton(
                onPressed: () {},
                icon: Icon(Icons.cancel),
              ),
            ),
          ),
        ),
        ListView.builder(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: placeList.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(placeList[index]["description"]),
            );
          },
        )
      ],
    );
  }
}
