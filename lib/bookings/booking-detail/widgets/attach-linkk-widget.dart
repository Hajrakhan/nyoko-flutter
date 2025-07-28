import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/functions/validators.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/bookings/booking-detail/controller/booking-detail-controller.dart';
import 'package:nyoko/settings/profile/widgets/inpurfeild.dart';
import 'package:nyoko/settings/widgets/buttons.dart';
import 'package:url_launcher/url_launcher.dart';

class AttachLinkStatefulWidget extends StatefulWidget {
  final BuildContext context;
  final String bookingId;
  final String bookingStatus;
  final bool isWeb;
  final BuildContext screenContext;

  const AttachLinkStatefulWidget({
    required this.context,
    required this.bookingId,
    required this.bookingStatus,
    required this.isWeb,
    required this.screenContext,
    Key? key,
  }) : super(key: key);

  @override
  State<AttachLinkStatefulWidget> createState() =>
      _AttachLinkStatefulWidgetState();
}

class _AttachLinkStatefulWidgetState extends State<AttachLinkStatefulWidget> {
  GoogleSignInAccount? _currentUser;
  GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive.file',
      'https://www.googleapis.com/auth/drive',
    ],
  );
  String? _manualLink;
  String? _linkError;
  bool _attaching = false;

  @override
  void initState() {
    super.initState();

    _googleSignIn.onCurrentUserChanged.listen((account) {
      setState(() {
        _currentUser = account;
      });
    });
    _googleSignIn.signInSilently();
  }

  Future<void> _handleSignIn() async {
    try {
      await _googleSignIn.signIn();
      print(Uri.base.origin + '/__/auth/handler');
    } catch (error) {
      setState(() {
        _linkError = "Google sign-in failed: $error";
      });
    }
  }

  Future<void> _handleSignOut() => _googleSignIn.disconnect();

  Future<void> _handleManualAttach() async {
    if (_manualLink == null || _manualLink!.trim().isEmpty) {
      setState(() => _linkError = "Please enter a link.");
      return;
    }
    if (!Uri.tryParse(_manualLink!)!.isAbsolute ?? true) {
      setState(
          () => _linkError = "Please enter a valid link (e.g. https://...)");
      return;
    }
    setState(() => _attaching = true);
    // Call your backend to attach the link
    // await Bookings().attachALink(widget.bookingId, _manualLink!.trim());
    setState(() => _attaching = false);
    Navigator.of(context).pop();
    // Show success message
  }

  @override
  Widget build(BuildContext context) {
    BookingDetailController bookingDetailController = Get.find();
    return Form(
        key: bookingDetailController.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
                padding: EdgeInsets.only(bottom: 5),
                child: Text('Attach a link',
                    style: WebStyles.h6Bold(
                        color: ColorConsts.kHeadingsAndLogosColor))),
            Text(
                "You can either attach a link manually or login with Google Drive to link a folder.",
                style: WebStyles.h9(ColorConsts.kBodyTextColor,
                    letterspacing: 0.5)),
            const SizedBox(
              height: 15,
            ),
            inputField(
              context: context,
              isWeb: true,
              title: 'Paste Google Drive or any link here',
              controller: bookingDetailController.linkController.value,
              inputType: TextInputType.text,
              obscureText: false,
              maxLines: 1,
              validator: Validators.attachALinkValidation,
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: [
                Expanded(
                  child: SettingButtons.submitBtnCommon(
                      isWeb: true,
                      text: _attaching ? "Attaching..." : "Attach",
                      onPressed: () async {
                        _handleManualAttach();
                        // if (bookingDetailController.formKey.currentState!
                        //     .validate()) {
                        //   EasyLoading.show(status: 'Adding link');
                        //   try {
                        //     int status = await Bookings().attachALink(
                        //         bookingId,
                        //         bookingDetailController
                        //             .linkController.value.text);
                        //     EasyLoading.dismiss();
                        //     if (status == 200) {
                        //       bookingDetailController
                        //           .getDeliverables(bookingId);

                        //       if (bookingStatus == "Confirmed") {
                        //         showSnackBar(SuccessMessage.linkAttached,
                        //             true, context);
                        //       } else {
                        //         showSnackBar(SuccessMessage.linkUpdated, true,
                        //             context);
                        //       }

                        //       Future.delayed(const Duration(seconds: 1), () {
                        //         Navigator.of(context, rootNavigator: true)
                        //             .pop();
                        //       });
                        //     } else {
                        //       Navigator.of(context, rootNavigator: true)
                        //           .pop();
                        //       showSnackBar(
                        //           SystemErrorMessages.failedAttachLink,
                        //           false,
                        //           context);
                        //     }
                        //   } catch (e) {
                        //     EasyLoading.dismiss();
                        //     String errorMessage = parseError(e);
                        //     showSnackBar(errorMessage, true, context);
                        //     debugPrint(
                        //         "Error in createPackage: $errorMessage");
                        //   } finally {
                        //     EasyLoading.dismiss();
                        //   }
                        // }
                      }),
                )
              ],
            ),
            Divider(),
            _currentUser == null
                ? ElevatedButton.icon(
                    icon: Icon(Icons.login),
                    label: Text("Login with Google Drive",
                        style: AppStyles.bodySemiBold(
                            color: ColorConsts.kBackgroundColor)),
                    onPressed: _handleSignIn,
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 20
                            // horizontal: 52,
                            ),
                        backgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AlignmentConstants.borderRadius),
                        )))
                : Column(
                    children: [
                      Text("Logged in as: ${_currentUser!.email}"),
                      ElevatedButton.icon(
                        icon: Icon(Icons.folder),
                        label: Text("Pick Google Drive Folder"),
                        onPressed: () async {
                          // TODO: Implement Google Drive folder picker
                          // This is non-trivial on mobile; you may need to use Google Drive API
                          // or open a URL for the user to pick a folder.
                          // For now, you can launch Google Drive in browser:
                          final url = "https://drive.google.com/drive/my-drive";
                          if (await canLaunchUrl(Uri.parse(url))) {
                            await launchUrl(Uri.parse(url));
                          }
                        },
                      ),
                      TextButton(
                        onPressed: _handleSignOut,
                        child: Text("Logout"),
                      ),
                    ],
                  ),
            SizedBox(
              height: 40,
            ),
          ],
        ));

    return SingleChildScrollView(
      child: Column(
        children: [
          Text("Attach a Link",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text(
              "You can either attach a link manually or login with Google Drive to link a folder."),
          TextField(
            decoration: InputDecoration(
              labelText: "Paste Google Drive or any link here",
              errorText: _linkError,
            ),
            onChanged: (val) {
              setState(() {
                _manualLink = val;
                _linkError = null;
              });
            },
          ),
          ElevatedButton(
            onPressed: _attaching ? null : _handleManualAttach,
            child: Text(_attaching ? "Attaching..." : "Attach"),
          ),
        ],
      ),
    );
  }
}
