import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/photoshoot/models/bookings.dart';
import 'package:nyoko/models/deliverable%20.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';

class Dispute extends StatefulWidget {
  Dispute({
    super.key,
  });

  @override
  State<Dispute> createState() => _DisputeState();
}

class _DisputeState extends State<Dispute> {
  String? error;
  bool? isError;

  final TextEditingController _detailsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<BookingP>(builder: (context, BookingP booking, child) {
      if (booking.selectedBooking!.bookingStatus!.name != 'Pending' &&
          booking.selectedBooking!.bookingStatus!.name != 'Cancelled' &&
          booking.selectedBooking!.bookingStatus!.name != 'Withdrawn') {
        return Container(
          padding: const EdgeInsets.all(5),
          child: booking.selectedBooking!.dispute == true
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.help_center,
                      size: 22,
                      color: ColorConsts.kBodyTextColor,
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Text(
                      'This booking is in dispute',
                      style: TextStyle(
                          color: ColorConsts.kTextColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                )
              : Row(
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
                        showModalBottomSheet(
                            // enableDrag: true,
                            // isDismissible: true,
                            isScrollControlled: true,
                            context: context,
                            backgroundColor: ColorConsts.kCardsColor,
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
                                padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(context)
                                        .viewInsets
                                        .bottom,
                                    left: 20,
                                    right: 20),
                                width: MediaQuery.of(context).size.width,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Center(
                                      child: Container(
                                        alignment: Alignment.center,
                                        padding: EdgeInsets.only(top: 7),
                                        width: 40,
                                        child: Divider(
                                            thickness: 5,
                                            color: ColorConsts.other),
                                      ),
                                    ),
                                    Container(
                                        padding: const EdgeInsets.only(
                                            top: 20, bottom: 5),
                                        child: const Text(
                                          'Why do you want to start a dispute?',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: kFontFamily),
                                        )),
                                    const Text(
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
                                    error != null
                                        ? Container(
                                            padding: const EdgeInsets.only(
                                                bottom: 10),
                                            child: InfoWidget(
                                              content: error!,
                                              type: isError == true
                                                  ? AppString.error
                                                  : AppString.success,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                    Form(
                                      child: inputFeildCommon(
                                          hintText:
                                              'Please provide details of your dispute here',
                                          controller: _detailsController,
                                          inputType: TextInputType.text,
                                          obscureText: false,
                                          maxLines: 5,
                                          validator:
                                              Validators.detailValidation,
                                          borderColor: ColorConsts.darkGrey),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.9,
                                      child: TextButton(
                                        onPressed: () async {
                                          if (_detailsController.text == "") {
                                            setState(() {
                                              isError = true;
                                              error = "Please fill the details";
                                            });
                                          } else {
                                            await Bookings()
                                                .startaDispute(
                                                    id: booking
                                                        .selectedBooking!.id,
                                                    reason:
                                                        _detailsController.text)
                                                .then((value) {
                                              if (value == 201) {
                                                Navigator.of(context).pop();
                                                booking.startDispute();
                                                return showModalBottomSheet(
                                                    // enableDrag: true,
                                                    // isDismissible: true,
                                                    context: context,
                                                    backgroundColor:
                                                        ColorConsts.kCardsColor,
                                                    shape:
                                                        const RoundedRectangleBorder(
                                                      // <-- SEE HERE
                                                      borderRadius:
                                                          BorderRadius.vertical(
                                                        top:
                                                            Radius.circular(20),
                                                      ),
                                                    ),
                                                    builder: (context) {
                                                      return Container(
                                                        decoration:
                                                            const BoxDecoration(
                                                          color: ColorConsts
                                                              .kCardsColor,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                            Radius.circular(20),
                                                          ),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 20),
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                        child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: <Widget>[
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      top: 7),
                                                              width: 40,
                                                              child: const Divider(
                                                                  thickness: 5,
                                                                  color:
                                                                      ColorConsts
                                                                          .other),
                                                            ),
                                                            const SizedBox(
                                                              height: 40,
                                                            ),
                                                            Lottie.asset(
                                                                'assets/success.json',
                                                                repeat: false),
                                                            const SizedBox(
                                                              height: 20,
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      top: 10,
                                                                      bottom:
                                                                          5),
                                                              child: const Text(
                                                                "Dispute Submitted",
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontFamily:
                                                                      kFontFamily,
                                                                ),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                "Your dispute has been successfully submitted. We will review your case and get back to you shortly.",
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 14,
                                                                  color: ColorConsts
                                                                      .kBodyTextColor,
                                                                  fontFamily:
                                                                      kFontFamily,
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
                                              } else {
                                                Navigator.of(context).pop();

                                                showSnackBar(
                                                    "You can't report this user",
                                                    false);
                                              }
                                              _detailsController.clear();
                                            });
                                          }
                                        },
                                        style: ButtonStyle(
                                          backgroundColor:
                                              MaterialStateProperty.all(
                                                  ColorConsts
                                                      .kHeadingsAndLogosColor),
                                          shape: MaterialStateProperty.all<
                                              RoundedRectangleBorder>(
                                            RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(7),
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
                                    const SizedBox(
                                      height: 40,
                                    ),
                                  ],
                                ),
                              );
                            });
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
      } else {
        return SizedBox();
      }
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
            bottom: MediaQuery.of(context).size.height - 80,
            left: 10,
            right: 10),
      ));
}
