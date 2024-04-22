import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/models/availibility.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:provider/provider.dart';

class AvailibilityScreen extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;
  const AvailibilityScreen(
      {super.key, required this.startDate, required this.endDate});

  @override
  State<AvailibilityScreen> createState() => _AvailibilityScreenState();
}

class _AvailibilityScreenState extends State<AvailibilityScreen> {
  bool _isLoading = false;
  bool _accepted = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text('AvailibilityScreen'),
      ),
      body: SingleChildScrollView(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //heading for setting account Availibility
                const SizedBox(
                  height: 20,
                ),
                const Text(
                  'Set your availibility',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                const Text(
                  "Note: Performing this action will make your account invisible to customers for the selected dates",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                //heading for details
                const Text(
                  'Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ColorConsts.kCardsColor,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Start Date',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              '${widget.startDate.day}/${widget.startDate.month}/${widget.startDate.year}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'End Date',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              '${widget.endDate.day}/${widget.endDate.month}/${widget.endDate.year}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: kFontFamily,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )),
                const SizedBox(
                  height: 20,
                ),
                //input for reason
                const Text(
                  'Personal Note',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                TextFormField(
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  scrollPadding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  decoration: InputDecoration(
                    //background color of the text field
                    fillColor: ColorConsts.kInputFieldColor,
                    filled: true,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: ColorConsts.kInputFieldColor,
                      ),
                    ),

                    suffixStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: kFontFamily,
                      letterSpacing: 1,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      height: 1.2,
                    ),
                    hintText: 'Add a personal note',
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Colors.red,
                      ),
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: kFontFamily,
                      letterSpacing: 1,
                      color: ColorConsts.kHeadingsAndLogosColor,
                      height: 1.2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: ColorConsts.kInputFieldColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                //checkbox for accepting terms and conditions
                Row(
                  children: [
                    Checkbox(
                      value: _accepted,
                      checkColor: ColorConsts.kHeadingsAndLogosColor,
                      activeColor: ColorConsts.kCardsColor,
                      onChanged: (value) {
                        setState(() {
                          _accepted = value!;
                        });
                      },
                    ),
                    Expanded(
                      child: const Text(
                        'I accept to perform the above mentioned action',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: kFontFamily,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                //button for submit
                Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
<<<<<<< Updated upstream
                      // primary: ColorConsts.kCardsColor,
=======
                      backgroundColor: ColorConsts.kCardsColor,
>>>>>>> Stashed changes
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      if (_accepted) {
                        setState(() {
                          _isLoading = true;
                        });
                        Provider.of<UserP>(context, listen: false)
                            .setAvailability(SetAvailibityModel(
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                        ))
                            .then((value) {
                          setState(() {
                            _isLoading = false;
                          });
                          if (value == 201) {
                            Navigator.of(context).pop();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Something went wrong',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: kFontFamily,
                                  ),
                                ),
                              ),
                            );
                          }
                        });
                      }
                    },
                    child: Text(
                      _isLoading ? 'Loading...' : 'Submit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: kFontFamily,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
