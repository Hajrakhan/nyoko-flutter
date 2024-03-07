import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';

class Dispute extends StatefulWidget {
  Dispute({super.key, this.bookingModel});
  BookingModel? bookingModel;

  @override
  State<Dispute> createState() => _DisputeState();
}

class _DisputeState extends State<Dispute> {
  final TextEditingController _detailsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5),
      width: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.help_center,
            size: 22,
            color: ColorConsts.kBodyTextColor,
          ),
          const SizedBox(
            width: 5,
          ),
          InkWell(
            onTap: () {
              _showReportBottomSheet();
            },
            child: const Text(
              'Start a dispute',
              style: TextStyle(
                  color: ColorConsts.kTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  _showReportBottomSheet() {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        backgroundColor: Colors.red,
        constraints: BoxConstraints(),
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(20),
              ),
            ),
            height: MediaQuery.of(context).size.height * 0.71,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.only(top: 7),
                    width: 40,
                    child: Divider(thickness: 5, color: ColorConsts.other),
                  ),
                ),
                Container(
                    padding: const EdgeInsets.only(top: 20, bottom: 5),
                    child: const Text(
                      'Why do you want to start a dispute?',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: kFontFamily),
                    )),
                Text(
                  "Your dispute is handled anonymously. If you're reporting an intellectual property infringement, your identity may be disclosed. For immediate danger, contact local emergency services—do not delay.",
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorConsts.kBodyTextColor,
                    fontFamily: kFontFamily,
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                inputFeildCommon(
                    hintText: 'Email Address',
                    controller: _detailsController,
                    inputType: TextInputType.text,
                    obscureText: false,
                    maxLines: 1,
                    validator: Validators.validateEmail,
                    borderColor: ColorConsts.darkGrey),
                const SizedBox(
                  height: 15,
                ),
                inputFeildCommon(
                    hintText: 'What is your dispute about?',
                    controller: _detailsController,
                    inputType: TextInputType.text,
                    obscureText: false,
                    maxLines: 1,
                    validator: Validators.detailValidation,
                    borderColor: ColorConsts.darkGrey),
                const SizedBox(
                  height: 15,
                ),
                inputFeildCommon(
                    hintText: 'Provide any additional information here',
                    controller: _detailsController,
                    inputType: TextInputType.text,
                    obscureText: false,
                    maxLines: 5,
                    validator: Validators.detailValidation,
                    borderColor: ColorConsts.darkGrey),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: TextButton(
                    onPressed: () async {
                      _showDisputeSuccessBottomSheet();
                      // await UserData()
                      //     .reportUser(
                      //         againstUser: snapshot.id!,
                      //         title: text,
                      //         detail: _detailsController.text)
                      //     .then((value) {
                      //   if (value == 201) {
                      //     Navigator.of(context).pop();
                      //     Navigator.of(context).pop();

                      //     _showReportSuccessBottomSheet(
                      //       snapshot,
                      //       'Thanks for letting us know',
                      //       'Your feedback is important in helping us keep the Nyoko community safe.',
                      //     );
                      //   } else {
                      //     Navigator.of(context).pop();
                      //     Navigator.of(context).pop();

                      //     showSnackBar("You can't report this user", false);
                      //   }
                      // });
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                          ColorConsts.kHeadingsAndLogosColor),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      padding: MaterialStateProperty.all(
                        const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 25),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        });
  }

  _showDisputeSuccessBottomSheet() {
    return showModalBottomSheet(
        // enableDrag: true,
        // isDismissible: true,
        isScrollControlled: true,
        context: context,
        backgroundColor: Colors.red,
        constraints: BoxConstraints(),
        shape: const RoundedRectangleBorder(
          // <-- SEE HERE
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        builder: (context) {
          return Container(
            decoration: const BoxDecoration(
              color: ColorConsts.kCardsColor,
              borderRadius: BorderRadius.all(
                Radius.circular(20),
              ),
            ),
            height: MediaQuery.of(context).size.height * 0.4,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            width: MediaQuery.of(context).size.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.only(top: 7),
                  width: 40,
                  child: const Divider(thickness: 5, color: ColorConsts.other),
                ),
                const SizedBox(
                  height: 40,
                ),
                Lottie.asset('assets/success.json', repeat: false),
                const SizedBox(
                  height: 20,
                ),
                Container(
                  padding: const EdgeInsets.only(top: 10, bottom: 5),
                  child: Text(
                    "Dispute Submitted",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: kFontFamily,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    "Your dispute has been successfully submitted. We will review your case and get back to you shortly.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorConsts.kBodyTextColor,
                      fontFamily: kFontFamily,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
              ],
            ),
          );
        });
  }

  showSnackBar(text, bool success) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          text,
          style: const TextStyle(
            fontFamily: 'lato',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 238, 238, 238),
          ),
        ),
        backgroundColor: success == true
            ? ColorConsts.kAcceptButtonColor
            : const Color.fromARGB(255, 255, 69, 58),
        dismissDirection: DismissDirection.up,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 150,
            left: 10,
            right: 10),
      ));
}
