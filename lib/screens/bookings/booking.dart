import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/consts.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/user.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photographer.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/auth/message.dart';
import 'package:nyoko/screens/photoshoots.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/widgets/bottombarnew.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class BookingScreen extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;
  // ignore: prefer_typing_uninitialized_variables
  final packageId;
  // ignore: prefer_typing_uninitialized_variables
  final userDate;
  final String? reviewDetails;
  const BookingScreen(
      {super.key,
      required this.startDate,
      required this.endDate,
      required this.packageId,
      this.userDate,
      this.reviewDetails});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController _discController = TextEditingController();
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    Future<UserModel> userData =
        Provider.of<PhotographerProfilrProvider>(context, listen: false)
            .getPhotographerProfile(widget.userDate);
    Future<String> currency = Provider.of<UserP>(context).getCurrency();

    return Scaffold(
      appBar: AppBar(
        leading: backButton(context),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                //gridiant color
                color: Colors.cyan,
                semanticsLabel: 'Sending request',
                strokeWidth: 5,
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //row from photographer screen with round avatar and name of photographer on other side
                            FutureBuilder(
                                future: userData,
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 6),
                                      decoration: BoxDecoration(
                                        color: ColorConsts.kCardsColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          CircleAvatar(
                                            radius: 50,
                                            backgroundImage:
                                                CachedNetworkImageProvider(
                                              '${snapshot.data?.profilePhoto}',
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          Flexible(
                                            fit: FlexFit.loose,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${snapshot.data!.firstName} ${snapshot.data?.lastName}',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontFamily: kFontFamily,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .location_on_outlined,
                                                      color: ColorConsts
                                                          .kHeadingsAndLogosColor,
                                                    ),
                                                    Text(
                                                      '${snapshot.data?.homeLocation}',
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontFamily: kFontFamily,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.star,
                                                      color: ColorConsts
                                                          .kHeadingsAndLogosColor,
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Text(
                                                      widget.reviewDetails ??
                                                          '',
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return Center(
                                      child: Shimmer.fromColors(
                                        baseColor: Colors.grey,
                                        highlightColor: Colors.white,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            const SizedBox(width: 20),
                                            const CircleAvatar(
                                              radius: 50,
                                            ),
                                            const SizedBox(width: 20),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: 200,
                                                  height: 20,
                                                  color:
                                                      ColorConsts.kCardsColor,
                                                ),
                                                const SizedBox(height: 10),
                                                Container(
                                                  width: 200,
                                                  height: 20,
                                                  color:
                                                      ColorConsts.kCardsColor,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                }),
                            const SizedBox(height: 10),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: ColorConsts.kCardsColor,
                                  width: 2,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Start Date: ',
                                          style: TextStyle(
                                            fontFamily: kFontFamily,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        Text(
                                          dateTimeConverterWhole(
                                              widget.startDate),
                                          style: const TextStyle(
                                            fontFamily: kFontFamily,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    //devide line
                                    Container(
                                      height: 1,
                                      color: ColorConsts.kCardsColor,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'End Date: ',
                                          style: TextStyle(
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        Text(
                                          dateTimeConverterWhole(
                                              widget.endDate),
                                          style: const TextStyle(
                                            fontFamily: kFontFamily,
                                            color: ColorConsts
                                                .kHeadingsAndLogosColor,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    //devide line
                                    Container(
                                      height: 1,
                                      color: ColorConsts.kCardsColor,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Package: ',
                                          style: TextStyle(
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        Flexible(
                                          fit: FlexFit.loose,
                                          child: Text(
                                            '${widget.packageId.name}',
                                            style: const TextStyle(
                                              fontFamily: kFontFamily,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    //devide line
                                    Container(
                                      height: 1,
                                      color: ColorConsts.kCardsColor,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Total Price: ',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontFamily: kFontFamily,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        FutureBuilder(
                                          future: currency,
                                          builder: (context, snapshot) => Text(
                                            '${snapshot.hasData ? snapshot.data : 'USD'} ${(widget.startDate.difference(widget.endDate).inHours * double.parse(widget.packageId!.priceindigits)).abs()}',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontFamily: kFontFamily,
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('About your photo shoot',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(height: 10),
                      const Text(
                          '''Please mention a few words to describe how you'd like to conduct the photoshoot with your photographer.
                          ''',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )),
                      const SizedBox(height: 10),
                      //Text box for Description
                      TextFormField(
                        controller: _discController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(
                          color: ColorConsts.kHeadingsAndLogosColor,
                          fontFamily: kFontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLength: 1000,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: ColorConsts.kCardsColor),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          hintText: 'Description',
                          hintStyle: TextStyle(
                            color: ColorConsts.kCardsColor,
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: ColorConsts.kCardsColor),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: ColorConsts.kCardsColor),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          enabled: true,
                        ),
                        cursorColor: ColorConsts.kHeadingsAndLogosColor,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter some text';
                          }
                          return null;
                        },
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                      const SizedBox(height: 10),
                      //heading for the next section
                      const Text('2. Select Payment Method',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(height: 10),
                      //discrption for the next section
                      const Text(
                          '''We support only cash payment for now, please make sure you have enough cash with you on the day of the shoot.''',
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          )),
                      const SizedBox(height: 10),
                      //terms and conditions checkbox
                      Row(
                        children: [
                          Checkbox(
                              splashRadius: 20,
                              value: true,
                              fillColor: MaterialStateProperty.all(
                                  ColorConsts.kCardsColor),
                              checkColor: ColorConsts.kHeadingsAndLogosColor,
                              onChanged: (value) {},
                              activeColor: Colors.grey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(1),
                              )),
                          const Flexible(
                            fit: FlexFit.loose,
                            child: Text(
                              'I agree to Nyoko`s terms and conditions and privacy policy.',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                color: ColorConsts.kCardsColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      //Send Request button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_discController.text.isNotEmpty) {
                              setState(() {
                                isLoading = true;
                              });
                              Provider.of<BookingP>(context, listen: false)
                                  .makeBookingRequest(BookingModel(
                                    bookingItemId: BookingItemBookingModel(
                                        id: widget.packageId!.id),
                                    startDate: widget.startDate,
                                    endDate: widget.endDate,
                                    about: _discController.text,
                                  ))
                                  .then((value) => {
                                        setState(() {
                                          isLoading = false;
                                        }),
                                        if (value == 201)
                                          {
                                            Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        MessageScreen(
                                                          args: ScreenArguments(
                                                              title:
                                                                  'Booking Request Sent',
                                                              message:
                                                                  'Your booking request has been sent successfully. We will notify you once the photgrapher responds to your request.',
                                                              message2:
                                                                  'Your Request will be automatically rejected if no response from the photographer within 24 hours.',
                                                              button:
                                                                  'Go To Photoshoots',
                                                              onPressed: () {
                                                                context
                                                                    .pushReplacement(
                                                                  '/bottombarnew/${1}',
                                                                );
                                                              }),
                                                        )))
                                          }
                                        else
                                          {
                                            setState(() {
                                              isLoading = false;
                                            }),
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Something went wrong, please try again later')))
                                          }
                                      });
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Please enter a description')));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConsts.kHeadingsAndLogosColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Send Request',
                            style: TextStyle(
                              fontFamily: kFontFamily,
                              fontSize: 16,
                              color: ColorConsts.kCardsColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      //card for Booking Details
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
