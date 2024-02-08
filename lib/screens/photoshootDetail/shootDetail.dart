// ignore: must_be_immutable
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/backend/bookings.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/providers/bookings.dart';
import 'package:nyoko/providers/photovault.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/photoshootDetail/shootDetailPhotographer.dart';
import 'package:nyoko/screens/photoshootDetail/shootDetailUser.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class ShootDetailScreen extends StatefulWidget {
  static const routeName = 'photoshoot-details/:id';
  final int bookingId;
  Function()? onPressed;

  ShootDetailScreen({super.key, required this.bookingId, this.onPressed});

  @override
  State<ShootDetailScreen> createState() => _PhotoshootDetailsScreenState();
}

class _PhotoshootDetailsScreenState extends State<ShootDetailScreen> {
  BookingModel? booking;

  @override
  void initState() {
    Provider.of<PhotoVaultP>(context, listen: false)
        .getDeliverables(widget.bookingId);

    super.initState();
    print(Provider.of<BookingP>(context, listen: false).selectedBooking);
    if (Provider.of<BookingP>(context, listen: false).selectedBooking == null) {
      EasyLoading.show(status: 'Loading...');

      _fetchBookingData(widget.bookingId);
    } else {
      booking = Provider.of<BookingP>(context, listen: false).selectedBooking;
    }
  }

  Future<void> _fetchBookingData(int bookingId) async {
    await Bookings().getBookingById(bookingId).then((value) {
      setState(() {
        booking = value;
        EasyLoading.dismiss();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return booking != null
        ? Provider.of<ProfileP>(context).isVerifiedPhotographer() == true
            ? ShootDetailPhotographer(booking: booking, onPressed: () {})
            : ShootDetailUser(
                booking: booking!,
                onPressed: widget.onPressed!,
              )
        : Scaffold(
            backgroundColor: ColorConsts.kBackgroundColor,
            body: Container(),
          );
  }
}
