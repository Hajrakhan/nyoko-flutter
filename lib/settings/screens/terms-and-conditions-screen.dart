import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/backbutton_icon.dart';
import 'package:nyoko/Utils/reused-widgets/web-app-bar.dart';
import 'package:nyoko/settings/screens/privacypolicy.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsAndConditions extends StatefulWidget {
  const TermsAndConditions({super.key});

  @override
  State<TermsAndConditions> createState() => _TermsAndConditionsState();
}

class _TermsAndConditionsState extends State<TermsAndConditions> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    if (!kIsWeb) {
      super.initState();
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(ColorConsts.kBackgroundColor)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() {
                isLoading = true;
              });
            },
            onPageFinished: (String url) {
              setState(() {
                isLoading = false;
              });
            },
            onWebResourceError: (WebResourceError error) {},
            onNavigationRequest: (NavigationRequest request) {
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse('https://nyoko.com/terms-and-conditions'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? TermsAndConditionsScreenWidget(
            isLoggedIn: true,
          )
        : Scaffold(
            appBar: AppBar(
              leading: backButton(context),
            ),
            body: Stack(
              children: [
                WebViewWidget(
                  controller: controller,
                  layoutDirection: TextDirection.ltr,
                ),
                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          );
  }
}

class TermsAndConditionsScreenWidget extends StatefulWidget {
  TermsAndConditionsScreenWidget({super.key, this.isLoggedIn = false});
  bool isLoggedIn;
  @override
  State<TermsAndConditionsScreenWidget> createState() =>
      _TermsAndConditionsScreenWidgetState();
}

class _TermsAndConditionsScreenWidgetState
    extends State<TermsAndConditionsScreenWidget> {
  GlobalKey section1 = GlobalKey();

  GlobalKey section2 = GlobalKey();

  GlobalKey section3 = GlobalKey();

  GlobalKey section4 = GlobalKey();

  GlobalKey section5 = GlobalKey();

  GlobalKey section6 = GlobalKey();

  GlobalKey section7 = GlobalKey();

  GlobalKey section8 = GlobalKey();

  GlobalKey section9 = GlobalKey();

  GlobalKey section10 = GlobalKey();

  GlobalKey section11 = GlobalKey();

  GlobalKey section12 = GlobalKey();

  GlobalKey section13 = GlobalKey();
  GlobalKey section14 = GlobalKey();
  GlobalKey section15 = GlobalKey();
  GlobalKey section16 = GlobalKey();
  GlobalKey section17 = GlobalKey();
  GlobalKey section18 = GlobalKey();
  GlobalKey section19 = GlobalKey();
  GlobalKey section20 = GlobalKey();
  GlobalKey section21 = GlobalKey();
  GlobalKey section22 = GlobalKey();
  GlobalKey section23 = GlobalKey();
  GlobalKey section24 = GlobalKey();
  GlobalKey section25 = GlobalKey();
  GlobalKey section26 = GlobalKey();
  GlobalKey section27 = GlobalKey();
  GlobalKey section28 = GlobalKey();

  final yourScrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return termsandconiditions(true);
      } else {
        return termsandconiditions(false);
      }
    });
  }

  Widget termsandconiditions(isWeb) {
    return Scaffold(
        appBar: isWeb
            ? MyAppBar(
                isLoggedIn: widget.isLoggedIn,
              )
            : AppBar(
                leading: backButton(context),
              ),
        backgroundColor: Colors.black,
        body: ScrollbarTheme(
            data: ScrollbarThemeData(
              thumbColor: WidgetStateProperty.all(ColorConsts.kBackgroundColor),
              radius: const Radius.circular(20),
            ),
            child: RawScrollbar(
              thumbColor: ColorConsts.kCardsColor,
              radius: const Radius.circular(20),
              thumbVisibility: true,
              controller: yourScrollController,
              thickness: 10,
              trackVisibility: true,
              child: SingleChildScrollView(
                controller: yourScrollController,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal:
                          AlignmentConstants.getHorizontalPaddingWeb(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: kFontFamily,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(
                              text: "TERMS AND CONDITIONS\n\n",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: "Last updated ",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: "March 05, 2024\n\n",
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: "AGREEMENT TO OUR LEGAL TERMS\n\n"),
                            TextSpan(
                              text: "Nyoko Inc (",
                            ),
                            TextSpan(
                              text: '"the Company", ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '"'),
                            TextSpan(
                              text: 'we',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '", "'),
                            TextSpan(
                              text: 'us',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '", or "'),
                            TextSpan(
                              text: 'our',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: '"),'),
                            TextSpan(
                              text:
                                  ' is the proprietor and operator of the mobile application Nyoko (the "Application"), along with any associated products and services that reference or are linked to these legal terms (collectively, the "Legal Terms"). This encompasses the entirety of our offerings, collectively referred to as the "Services".',
                            ),
                          ],
                        ),
                      ),
                      Text(
                          'The Nyoko platform serves as a facilitative marketplace connecting users ("Members") with photographers. Members seeking photography services can find, book, and review photographers ("Photographers"), while those offering photography services are termed as "Photographers." Our services enable Photographers to list their photography services ("Photography Services"), and each individual service offering is referred to as a "Package.' +
                              "It's important to note that we, as the platform provider, do not directly manage or own any Photography Services. We are not involved in the actual transactions or agreements between Photographers and Members who book their services. Consequently, we are not a party to any contracts made between Photographers and Members, nor do we function as a photography agency, payment processor, or insurer. Our role is strictly limited to providing a platform for Members to discover and book photography services for their convenience. Any payments, bookings, or reviews conducted through the platform are managed independently by the Members and Photographers. We act solely as an intermediary, facilitating connections between users and photographers, without any direct involvement in the transactions or services provided.",
                          style: WebStyles.h8(
                              ColorConsts.kHeadingsAndLogosColor,
                              letterspacing: 0.4)),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                          'Our practices regarding the collection and utilization of personal data is provided in Nyoko’s privacy policy that can be found at  https://nyoko.com/privacy-policy.',
                          style: WebStyles.h8(
                              ColorConsts.kHeadingsAndLogosColor,
                              letterspacing: 0.4)),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                          'These Legal Terms constitute a legally binding agreement made between you, whether personally or on behalf of an entity ("you"), and Nyoko Inc, concerning your access to and use of the Services. You agree that by accessing the Services, you have read, understood, and agreed to be bound by all of these Legal Terms. If you do not agree with all of these legal terms, then you are expressly prohibited from using the services and you must discontinue use immediately.',
                          style: WebStyles.h8(
                              ColorConsts.kHeadingsAndLogosColor,
                              letterspacing: 0.4)),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                          'The Services are intended for users who are at least 18 years old. Persons under the age of 18 are not permitted to use or register for the Services. We recommend that you print a copy of these Legal Terms for your records.',
                          style: WebStyles.h8(
                              ColorConsts.kHeadingsAndLogosColor,
                              letterspacing: 0.4)),
                      const SizedBox(
                        height: 20,
                      ),
                      const Text(
                        "TABLE OF CONTENTS",
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      _buildLink("1. OUR SERVICES", 'ourservices', 1),
                      _buildLink("2. INTELLECTUAL PROPERTY RIGHTS", 'ipr', 2),
                      _buildLink("3. USER REPRESENTATIONS", 'userreps', 3),
                      _buildLink("4. USER REGISTRATION", 'userregistration', 4),
                      _buildLink("5. PROHIBITED ACTIVITIES",
                          'prohibitedactivities', 5),
                      _buildLink("6. USER GENERATED CONTRIBUTIONS",
                          'usercontributions', 6),
                      _buildLink(
                          "7. CONTRIBUTION LICENSE", 'contributionlicense', 7),
                      _buildLink("8. GUIDELINES FOR REVIEWS", 'reviews', 8),
                      _buildLink(
                          "9. MOBILE APPLICATION LICENSE", 'mobilelicense', 9),
                      _buildLink("10. THIRD-PARTY WEBSITES AND CONTENT",
                          'thirdpartycontent', 10),
                      _buildLink(
                          "11. SERVICES MANAGEMENT", 'servicesmanagement', 11),
                      _buildLink("12. PRIVACY POLICY", 'privacypolicy', 12),
                      _buildLink(
                          "13. COPYRIGHT INFRINGEMENTS", 'copyright', 13),
                      _buildLink("14. TERM AND TERMINATION", 'termination', 14),
                      _buildLink("15. RESOLVING DISPUTES AND COMPLAINTS",
                          'disputes', 15),
                      _buildLink("16. MODIFICATIONS AND INTERRUPTIONS",
                          'modifications', 16),
                      _buildLink("17. GOVERNING LAW", 'governinglaw', 17),
                      _buildLink(
                          "18. DISPUTE RESOLUTION", 'disputeresolution', 18),
                      _buildLink("19. CORRECTIONS", 'corrections', 19),
                      _buildLink("20. DISCLAIMER", 'disclaimer', 20),
                      _buildLink(
                          "21. LIMITATIONS OF LIABILITY", 'liability', 21),
                      _buildLink("22. INDEMNIFICATION", 'indemnification', 22),
                      _buildLink("23. USER DATA", 'userdata', 23),
                      _buildLink(
                          "24. ELECTRONIC COMMUNICATIONS, TRANSACTIONS, AND SIGNATURES",
                          'electroniccomms',
                          24),
                      _buildLink("25. MISCELLANEOUS", 'miscellaneous', 25),
                      _buildLink("26. CONTACT US", 'contactus', 26),
                      section1Widget(),
                      section2Widget(),
                      section3Widget(),
                      section4Widget(),
                      section5Widget(),
                      section6Widget(),
                      section7Widget(),
                      section8Widget(),
                      section9Widget(),
                      section10Widget(),
                      section11Widget(),
                      section12Widget(),
                      section13Widget(),
                      section14Widget(),
                      section15Widget(),
                      section16Widget(),
                      section17Widget(),
                      section18Widget(),
                      section19Widget(),
                      section20Widget(),
                      section21Widget(),
                      section22Widget(),
                      section23Widget(),
                      section24Widget(),
                      section25Widget(),
                      section26Widget(),
                      section27Widget(),
                      section28Widget(),
                    ],
                  ),
                ),
              ),
            )));
  }

  Widget _buildListItem(String item) {
    return Container(
      padding: const EdgeInsets.only(top: 2.0, bottom: 2, left: 30),
      child: Row(
        children: [
          const Text('-  '),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Text(item,
                style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildLink(String text, String section, int index) {
    return InkWell(
      onTap: () {
        if (index == 1) {
          Scrollable.ensureVisible(
            section1.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 2) {
          Scrollable.ensureVisible(
            section2.currentContext!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 3) {
          Scrollable.ensureVisible(
            section3.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 4) {
          Scrollable.ensureVisible(
            section4.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 5) {
          Scrollable.ensureVisible(
            section5.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 6) {
          Scrollable.ensureVisible(
            section6.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 7) {
          Scrollable.ensureVisible(
            section7.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 8) {
          Scrollable.ensureVisible(
            section8.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 9) {
          Scrollable.ensureVisible(
            section9.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 10) {
          Scrollable.ensureVisible(
            section10.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 11) {
          Scrollable.ensureVisible(
            section11.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 12) {
          Scrollable.ensureVisible(
            section12.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 13) {
          Scrollable.ensureVisible(
            section13.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 14) {
          Scrollable.ensureVisible(
            section14.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 15) {
          Scrollable.ensureVisible(
            section15.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 16) {
          Scrollable.ensureVisible(
            section16.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 17) {
          Scrollable.ensureVisible(
            section17.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 18) {
          Scrollable.ensureVisible(
            section18.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 19) {
          Scrollable.ensureVisible(
            section19.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 20) {
          Scrollable.ensureVisible(
            section20.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 21) {
          Scrollable.ensureVisible(
            section21.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 22) {
          Scrollable.ensureVisible(
            section22.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 23) {
          Scrollable.ensureVisible(
            section23.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 24) {
          Scrollable.ensureVisible(
            section24.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 25) {
          Scrollable.ensureVisible(
            section25.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 26) {
          Scrollable.ensureVisible(
            section26.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 27) {
          Scrollable.ensureVisible(
            section27.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else if (index == 28) {
          Scrollable.ensureVisible(
            section28.currentContext!,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Text(
          text,
          style: const TextStyle(
            color: ColorConsts.kHeadingsAndLogosColor,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget section28Widget() {
    return Container(
        key: section28,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('28. CONTACT US',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "In order to resolve a complaint regarding the Services or to receive further information regarding use of the Services, please contact us at: support@nyoko.com",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section27Widget() {
    return Container(
        key: section27,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('27. MISCELLANEOUS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "These Legal Terms and any policies or operating rules posted by us on the Services or in respect to the Services constitute the entire agreement and understanding between you and us. Our failure to exercise or enforce any right or provision of these Legal Terms shall not operate as a waiver of such right or provision. These Legal provision is deemed severable from these Legal Terms and does not affect the validity and enforceability of any remaining provisions. There is no joint venture, partnership, employment or agency relationship created between you and us as a result of these Legal Terms or use of the Services. You agree that these Legal Terms will not be construed against us by virtue of having drafted them. You hereby waive any and all defenses you may have based on the electronic form of these Legal Terms and the lack of signing by the parties hereto to execute these Legal Terms.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section26Widget() {
    return Container(
        key: section26,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('26. ELECTRONIC COMMUNICATIONS, TRANSACTIONS, AND SIGNATURES',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "Visiting the Services, sending us emails, and completing online forms constitute electronic communications. You consent to receive electronic communications, and you agree that all agreements, notices, disclosures, and other communications we provide to you electronically, via email and on the Services, satisfy any legal requirement that such communication be in writing. YOU HEREBY AGREE TO THE USE OF ELECTRONIC SIGNATURES, CONTRACTS, ORDERS, AND OTHER RECORDS, AND TO ELECTRONIC DELIVERY OF NOTICES, POLICIES, AND RECORDS OF TRANSACTIONS INITIATED OR COMPLETED BY US OR VIA THE SERVICES. You hereby waive any rights or requirements under any statutes, regulations, rules, ordinances, or other laws in any jurisdiction which require an original signature or delivery or retention of non-electronic records, or to payments or the granting of credits by any means other than electronic means.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section25Widget() {
    return Container(
        key: section25,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('25. USER DATA',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "We will maintain certain data that you transmit to the Services for the purpose of managing the performance of the Services, as well as data relating to your use of the Services. Although we perform regular routine backups of data, you are solely responsible for all data that you transmit or that relates to any activity you have undertaken using the Services. You agree that we shall have no liability to you for any loss or corruption of any such data, and you hereby waive any right of action against us arising from any such loss or corruption of such data.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section24Widget() {
    return Container(
        key: section24,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('24. INDEMNIFICATION',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "You agree to defend, indemnify, and hold us harmless, including our subsidiaries, affiliates, and all of our respective officers, agents, partners, and employees, from and against any loss, damage, liability, claim, or demand, including reasonable attorneys’ fees and expenses, made by any third party due to or arising out of: (1) your Contributions; (2) use of the Services; (3) breach of these Legal Terms; (4) any breach of your representations and warranties set forth in these Legal Terms; (5) your violation of the rights of a third party, including but not limited to intellectual property rights; or (6) any overt harmful act toward any other user of the Services with whom you connected via the Services. Notwithstanding the foregoing, we reserve the right, at your expense, to assume the exclusive defense and control of any matter for which you are required to indemnify us, and you agree to cooperate, at your expense, with our defense of such claims. We will use reasonable efforts to notify you of any such claim, action, or proceeding which is subject to this indemnification upon becoming aware of it.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section23Widget() {
    return Container(
        key: section23,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('23. LIMITATIONS OF LIABILITY',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "IN NO EVENT WILL WE OR OUR DIRECTORS, EMPLOYEES, OR AGENTS BE LIABLE TO YOU OR ANY THIRD PARTY FOR ANY DIRECT, INDIRECT, CONSEQUENTIAL, EXEMPLARY, INCIDENTAL, SPECIAL, OR PUNITIVE DAMAGES, INCLUDING LOST PROFIT, LOST REVENUE, LOSS OF DATA, OR OTHER DAMAGES ARISING FROM YOUR USE OF THE SERVICES, EVEN IF WE HAVE BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGES. NOTWITHSTANDING ANYTHING TO THE CONTRARY CONTAINED HEREIN, OUR LIABILITY TO YOU FOR ANY CAUSE WHATSOEVER AND REGARDLESS OF THE FORM OF THE ACTION, WILL AT ALL TIMES BE LIMITED TO THE AMOUNT PAID, IF ANY, BY YOU TO US DURING THE SIX (6) MONTH PERIOD PRIOR TO ANY CAUSE OF ACTION ARISING. CERTAIN US STATE LAWS AND INTERNATIONAL LAWS DO NOT ALLOW LIMITATIONS ON IMPLIED WARRANTIES OR THE EXCLUSION OR LIMITATION OF CERTAIN DAMAGES. IF THESE LAWS APPLY TO YOU, SOME OR ALL OF THE ABOVE DISCLAIMERS OR LIMITATIONS MAY NOT APPLY TO YOU, AND YOU MAY HAVE ADDITIONAL RIGHTS.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section22Widget() {
    return Container(
        key: section22,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('22. DISCLAIMER',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "THE SERVICES ARE PROVIDED ON AN AS-IS AND AS-AVAILABLE BASIS. YOU AGREE THAT YOUR USE OF THE SERVICES WILL BE AT YOUR SOLE RISK. TO THE FULLEST EXTENT PERMITTED BY LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, IN CONNECTION WITH THE SERVICES AND YOUR USE THEREOF, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NONINFRINGEMENT. WE MAKE NO WARRANTIES OR REPRESENTATIONS ABOUT THE ACCURACY OR COMPLETENESS OF THE SERVICES' CONTENT OR THE CONTENT OF ANY WEBSITES OR MOBILE APPLICATIONS LINKED TO THE SERVICES AND WE WILL ASSUME NO LIABILITY OR RESPONSIBILITY FOR ANY (1) ERRORS, MISTAKES, OR INACCURACIES OF CONTENT AND MATERIALS, (2) PERSONAL INJURY OR PROPERTY DAMAGE, OF ANY NATURE WHATSOEVER, RESULTING FROM YOUR ACCESS TO AND USE OF THE SERVICES, (3) ANY UNAUTHORIZED ACCESS TO OR USE OF OUR SECURE SERVERS"
              'AND/OR ANY AND ALL PERSONAL INFORMATION AND/OR FINANCIAL INFORMATION STORED THEREIN, (4) ANY INTERRUPTION OR CESSATION OF TRANSMISSION TO OR FROM THE SERVICES, (5) ANY BUGS, VIRUSES, TROJAN HORSES, OR THE LIKE WHICH MAY BE TRANSMITTED TO OR THROUGH THE SERVICES BY ANY THIRD PARTY, AND/OR (6) ANY ERRORS OR OMISSIONS IN ANY CONTENT AND MATERIALS OR FOR ANY LOSS OR DAMAGE OF ANY KIND INCURRED AS A RESULT OF THE USE OF ANY CONTENT POSTED, TRANSMITTED, OR OTHERWISE MADE AVAILABLE VIA THE SERVICES. WE DO NOT WARRANT, ENDORSE, GUARANTEE, OR ASSUME RESPONSIBILITY FOR ANY PRODUCT OR SERVICE ADVERTISED OR OFFERED BY A THIRD PARTY THROUGH THE SERVICES, ANY HYPERLINKED WEBSITE, OR ANY WEBSITE OR MOBILE APPLICATION FEATURED IN ANY BANNER OR OTHER ADVERTISING, AND WE WILL NOT BE A PARTY TO OR IN ANY WAY BE RESPONSIBLE FOR MONITORING ANY TRANSACTION BETWEEN YOU AND ANY THIRD-PARTY PROVIDERS OF PRODUCTS OR SERVICES. AS WITH THE PURCHASE OF A PRODUCT OR SERVICE THROUGH ANY MEDIUM OR IN ANY ENVIRONMENT, YOU SHOULD USE YOUR BEST JUDGMENT AND EXERCISE CAUTION WHERE APPROPRIATE.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section21Widget() {
    return Container(
        key: section21,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('21. CORRECTIONS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "There may be information on the Services that contains typographical errors, inaccuracies, or omissions, including descriptions, pricing, availability, and various other information. We reserve the right to correct any errors, inaccuracies, or omissions and to change or update the information on the Services at any time, without prior notice.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section20Widget() {
    return Container(
        key: section20,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('20. Exceptions to Informal Negotiations and Arbitration',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "The Parties agree that the following Disputes are not subject to the above provisions concerning informal negotiations binding arbitration: (a) any Disputes seeking to enforce or protect, or concerning the validity of, any of the intellectual property rights of a Party; (b) any Dispute related to, or arising from, allegations of theft, piracy, invasion of privacy, or unauthorized use; and (c) any claim for injunctive relief. If this provision is found to be illegal or unenforceable, then neither Party will elect to arbitrate any Dispute falling within that portion of this provision found to be illegal or unenforceable and such Dispute shall be decided by a court of competent jurisdiction within the courts listed for jurisdiction above, and the Parties agree to submit to the personal jurisdiction of that court.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section18Widget() {
    return Container(
        key: section18,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('18. DISPUTE RESOLUTION',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text("Informal Negotiations",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              'To expedite resolution and control the cost of any dispute, controversy, or claim related to these Legal Terms (each a "Dispute" and collectively, the "Disputes") brought by either you or us (individually, a "Party" and collectively, the "Parties"), the Parties agree to first attempt to negotiate any Dispute (except those Disputes expressly provided below) informally for at least thirty (30) days before initiating arbitration. Such informal negotiations commence upon written notice from one Party to the other Party. Binding Arbitration'
              'Any dispute arising out of or in connection with these Legal Terms, including any question regarding its existence, validity, or termination, shall be referred to and finally resolved by the International Commercial Arbitration Court under the European Arbitration Chamber (Belgium, Brussels, Avenue Louise, 146) according to the Rules of this ICAC, which, as a result of referring to it, is considered as the part of this clause. The number of arbitrators shall be three (3). The seat, or legal place, or arbitration shall be Doha, Qatar. The language of the proceedings shall be English. The governing law of these Legal Terms shall be substantive law of Qatar.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section19Widget() {
    return Container(
        key: section19,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('19. Restrictions',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "The Parties agree that any arbitration shall be limited to the Dispute between the Parties individually. To the full extent permitted by law, (a) no arbitration shall be joined with any other proceeding; (b) there is no right or authority for any Dispute to be arbitrated on a class-action basis or to utilize class action procedures; and (c) there is no right or authority for any Dispute to be brought in a purported representative capacity on behalf of the general public or any other persons.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section17Widget() {
    return Container(
        key: section17,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('17. GOVERNING LAW',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "These Legal Terms shall be governed by and defined following the laws of Qatar. Nyoko Inc and yourself irrevocably consent that the courts of Qatar shall have exclusive jurisdiction to resolve any dispute which may arise in connection with these Legal Terms.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section16Widget() {
    return Container(
        key: section16,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('16. MODIFICATIONS AND INTERRUPTIONS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "We reserve the right to change, modify, or remove the contents of the Services at any time or for any reason at our sole discretion without notice. However, we have no obligation to update any information on our Services. We will not be liable to you or any third party for any modification, price change, suspension, or discontinuance of the Services. We cannot guarantee the Services will be available at all times. We may experience hardware, software, or other problems or need to perform maintenance related to the Services, resulting in interruptions, delays, or errors. We reserve the right to change, revise, update, suspend, discontinue, or otherwise modify the Services at any time or for any reason without notice to you. You agree that we have no liability whatsoever for any loss, damage, or inconvenience caused by your inability to access or use the Services during any downtime or discontinuance of the Services. Nothing in these Legal Terms will be construed to obligate us to maintain and support the Services or to supply any corrections, updates, or releases in connection therewith.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section15Widget() {
    return Container(
        key: section15,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('15. RESOLVING DISPUTES AND COMPLAINTS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "If a user submits valid evidence indicating that a photographer has misrepresented their services or delivered a photoshoot significantly deviating from what was agreed upon, or if a photographer presents evidence that a user has caused financial loss by failing to appear at the designated location or not fulfilling the payment agreement:",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          buildBulletPoint(
              "Misrepresentation of services, where the delivered photoshoot does not align with the description or quality promised by the photographer"),
          buildBulletPoint(
              "Financial loss incurred by the photographer due to the user's non-appearance or non-payment"),
          buildBulletPoint(
              'Financial loss incurred by the user due to the photographer\'s failure to deliver the agreed-upon service, leading to direct consequences such as missed opportunities or additional expenses,'
              'the affected party may report the issue to our platform and/or seek resolution through our dedicated Resolution Center. Upon receipt of such a claim, we will notify the involved party, providing an opportunity for response and resolution. If the dispute escalates within our platform and, based on our sole discretion, we find the claim to be valid and attributable to the reported party, we will facilitate a resolution process.'),
          const SizedBox(height: 10),
          Text(
              "It's important to emphasize that our role in this process is to provide a platform for resolution and not to act as an arbitrator or assume legal responsibility for the dispute's outcome. We encourage open communication and negotiation between the parties to reach an amicable resolution. In cases where platform intervention is necessary, we may take actions, such as account suspension or content modification, in line with our terms and conditions to ensure fair and respectful interactions on our platform. However, the ultimate responsibility for the resolution of disputes rests with the involved parties, and our platform does not bear liability for losses or damages resulting from such disputes.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section14Widget() {
    return Container(
        key: section14,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('14. TERM AND TERMINATION',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "These Legal Terms shall remain in full force and effect while you use the Services. WITHOUT LIMITING ANY OTHER PROVISION OF THESE LEGAL TERMS, WE RESERVE THE RIGHT TO, IN OUR SOLE DISCRETION AND WITHOUT NOTICE OR LIABILITY, DENY ACCESS TO AND USE OF THE SERVICES (INCLUDING BLOCKING CERTAIN IP ADDRESSES), TO ANY PERSON FOR ANY REASON OR FOR NO REASON, INCLUDING WITHOUT LIMITATION FOR BREACH OF ANY REPRESENTATION, WARRANTY, OR COVENANT CONTAINED IN THESE LEGAL TERMS OR OF ANY APPLICABLE LAW OR REGULATION. WE MAY TERMINATE YOUR USE OR PARTICIPATION IN THE SERVICES OR DELETE YOUR ACCOUNT AND ANY CONTENT OR INFORMATION THAT YOU POSTED AT ANY TIME, WITHOUT WARNING, IN OUR SOLE DISCRETION. If we terminate or suspend your account for any reason, you are prohibited from registering and creating a new account under your name, a fake or borrowed name, or the name of any third party, even if you may be acting on behalf of the third party. In addition to terminating or suspending your account, we reserve the right to take appropriate legal action, including without limitation pursuing civil, criminal, and injunctive redress.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section8Widget() {
    return Container(
        key: section8,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('8. GUIDELINES FOR REVIEWS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "We may provide you areas on the Services to leave reviews or ratings. When posting a review, you must comply with the following criteria:",
              style: WebStyles.h8(
                ColorConsts.kHeadingsAndLogosColor,
              )),
          const SizedBox(height: 10),
          buildBulletPoint(
              "You should have firsthand experience with the person/entity being reviewed;"),
          buildBulletPoint(
              "Your reviews should not contain offensive profanity, or abusive, racist, offensive, or hateful language;"),
          buildBulletPoint(
              "Your reviews should not contain discriminatory references based on religion, race, gender, national origin, age, marital status, sexual orientation, or disability;"),
          buildBulletPoint(
              "Your reviews should not contain references to illegal activity;"),
          buildBulletPoint(
              "You should not be affiliated with competitors if posting negative reviews;"),
          buildBulletPoint(
              "You should not make any conclusions as to the legality of conduct;"),
          buildBulletPoint(
              "You may not post any false or misleading statements; and"),
          buildBulletPoint(
              "You may not organize a campaign encouraging others to post reviews, whether positive or negative."),
          buildBulletPoint(
              "We may accept, reject, or remove reviews in our sole discretion. We have absolutely no obligation to screen reviews or to delete reviews, even if anyone considers reviews objectionable or inaccurate."),
          buildBulletPoint(
              "Reviews are not endorsed by us, and do not necessarily represent our opinions or the views of any of our affiliates or partners."),
          buildBulletPoint(
              "We do not assume liability for any review or for any claims, liabilities, or losses resulting from any review."),
          buildBulletPoint(
              "By posting a review, you hereby grant to us a perpetual, nonexclusive, worldwide, royalty-free, fully paid, assignable, and sublicensable right and license to reproduce, modify, translate, transmit by any means, display, perform, and/or distribute all content relating to review."),
          const SizedBox(height: 20),
        ]));
  }

  Widget section13Widget() {
    return Container(
        key: section13,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('13. COPYRIGHT INFRINGEMENTS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "We respect the intellectual property rights of others. If you believe that any material available on or through the Services infringes upon any copyright you own or control, please immediately notify us using the contact information provided below (a \"Notification\"). A copy of your Notification will be sent to the person who posted or stored the material addressed in the Notification. Please be advised that pursuant to applicable law you may be held liable for damages if you make material misrepresentations in a Notification. Thus, if you are not sure that material located on or linked to by the Services infringes your copyright, you should consider first contacting an attorney.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section12Widget() {
    return Container(
        key: section12,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('12. PRIVACY POLICY',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              'We care about data privacy and security. Please review our Privacy Policy: https://nyoko.com/privacy-policy. By using the Services, you agree to be bound by our Privacy Policy, which is incorporated into these Legal Terms. Please be advised the Services are hosted in Qatar. If you access the Services from any other region of the world with laws or other requirements governing personal data collection, use, or disclosure that differ from applicable laws in Qatar, then through your continued use of the Services, you are transferring your data to Qatar, and you expressly consent to have your data transferred to and processed in Qatar.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section11Widget() {
    return Container(
        key: section11,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('11. SERVICES MANAGEMENT',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text('We reserve the right, but not the obligation, to:',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          buildBulletPoint(
              'monitor the Services for violations of these Legal Terms'),
          buildBulletPoint(
              'take appropriate legal action against anyone who, in our sole discretion, violates the law or these Legal Terms, including without limitation, reporting such user to law enforcement authorities'),
          buildBulletPoint(
              'in our sole discretion and without limitation, refuse, restrict access to, limit the availability of, or disable (to the extent technologically feasible) any of your Contributions or any portion thereof'),
          buildBulletPoint(
              'in our sole discretion and without limitation, notice, or liability, to remove from the Services or otherwise disable all files and content that are excessive in size or are in any way burdensome to our systems'),
          buildBulletPoint(
              'otherwise manage the Services in a manner designed to protect our rights and property and to facilitate the proper functioning of the Services.'),
          const SizedBox(height: 20),
        ]));
  }

  Widget section10Widget() {
    return Container(
        key: section10,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('10.THIRD-PARTY WEBSITES AND CONTENT',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "The Services may contain (or you may be sent via the App) links to other websites (\"Third-Party Websites\") as well as articles, photographs, text, graphics, pictures, designs, music, sound, video, information, applications, software, and other content or items belonging to or originating from third parties (\"Third-Party Content\"). Such Third-Party Websites and Third-Party Content are not investigated, monitored, or checked for accuracy, appropriateness, or completeness by us, and we are not responsible for any Third-Party Websites accessed through the Services or any Third-Party Content posted on, available through, or installed from the Services, including the content, accuracy, offensiveness, opinions, reliability, privacy practices, or other policies of or contained in the Third-Party Websites or the Third-Party Content. Inclusion of, linking to, or permitting the use or installation of any Third-Party Websites or any Third-Party Content does not imply approval or endorsement thereof by us. If you decide to leave the Services and access the Third-Party Websites or to use or install any Third-Party Content, you do so at your own risk, and you should be aware these Legal Terms no longer govern. You should review the applicable terms and policies, including privacy and data gathering practices, of any website to which you navigate from the Services or relating to any applications you use or install from the Services. Any purchases you make through Third-Party Websites will be through other websites and from other companies, and we take no responsibility whatsoever in relation to such purchases which are exclusively between you and the applicable third party. You agree and acknowledge that we do not endorse the products or services offered on Third-Party Websites and you shall hold us blameless from any harm caused by your purchase of such products or services. Additionally, you shall hold us blameless from any losses sustained by you or harm caused to you relating to or resulting in any way from any Third-Party Content or any contact with Third-Party Website.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section9Widget() {
    return Container(
        key: section9,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('9. MOBILE APPLICATION LICENSE',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text('Use License',
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "If you access the Services via the App, then we grant you a revocable,"
              'non-exclusive, non-transferable, limited right to install and use the App on wireless electronic devices owned or controlled by you, and to access and use the App on such devices strictly in accordance with the terms and conditions of this mobile application license contained in these Legal Terms. You shall not:'
              '\n(1) except as permitted by applicable law, decompile, reverse engineer, disassemble, attempt to derive the source code of, or decrypt the App'
              '\n(2) make any modification, adaptation, improvement, enhancement, translation, or derivative work from the App'
              '\n(3) violate any applicable laws, rules, or regulations in connection with your access or use of the App'
              '\n(4) remove, alter, or obscure any proprietary notice (including any notice of copyright or trademark) posted by us or the licensors of the App'
              '\n(5) use the App for any revenuegenerating endeavor, commercial enterprise, or other purpose for which it is not designed or intended'
              '\n(6) make the App available over a network or other environment permitting access or use by multiple devices or users at the same time'
              '\n(7) use the App for creating a product, service, or software that is, directly or indirectly, competitive with or in any way a substitute for the App'
              '\n(8) use the App to send automated queries to any website or to send any unsolicited commercial email'
              '\n(9) use any proprietary information or any of our interfaces or our other intellectual property in the design, development, manufacture, licensing, or distribution of any applications, accessories, or devices for use with the App.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text('Apple and Android Devices',
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              'The following terms apply when you use the App obtained from either the Apple Store or Google Play (each an "App Distributor") to access the Services:'
              '\n(1) the license granted to you for our App is limited to a non-transferable license to use the application on a device that utilizes the Apple iOS or Android operating systems, as applicable, and in accordance with the usage rules set forth in the applicable App Distributor’s terms of service'
              '\n(2) we are responsible for providing any maintenance and support services with respect to the App as specified in the terms and conditions of this mobile application license contained in these Legal Terms or as otherwise required under applicable law, and you acknowledge that each App Distributor has no obligation whatsoever to furnish any maintenance and support services with respect to the App'
              '\n(3) in the event of any failure of the App to conform to any applicable warranty, you may notify the applicable App Distributor, and the App Distributor, in accordance with its terms and policies, may refund the purchase price, if any, paid for the App, and to the maximum extent permitted by applicable law, the App Distributor will have no other warranty obligation whatsoever with respect to the App'
              '\n(4) you represent and warrant that (i) you are not located in a country that is subject to a US government embargo, or that has been designated by the US government as a "terrorist supporting" country and (ii) you are not listed on any US government list of prohibited or restricted parties'
              '\n(5) you must comply with applicable third-party terms of agreement when using the App, e.g., if you have a VoIP application, then you must not be in violation of their wireless data service agreement when using the App'
              '\n(6) you acknowledge and agree that the App Distributors are third-party beneficiaries of the terms and conditions in this mobile application license contained in these Legal Terms, and that each App Distributor will have the right (and will be deemed to have accepted the right) to enforce the terms and conditions in this mobile application license contained in these Legal Terms against you as a third-party beneficiary thereof.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor,
                  letterspacing: 0.4)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section7Widget() {
    return Container(
        key: section7,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('7. CONTRIBUTION LICENSE',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "By posting your Contributions to any part of the Services, you automatically grant, and you represent and warrant that you have the right to grant, to us an unrestricted, unlimited, irrevocable, perpetual, non-exclusive, transferable, royalty-free, fully-paid, worldwide right, and license to host, use, copy, reproduce, disclose, sell, resell, publish, broadcast, retitle, archive, store, cache, publicly perform, publicly display, reformat, translate, transmit, excerpt (in whole or in part), and distribute such Contributions (including, without limitation, your image and voice) for any purpose, commercial, advertising, or otherwise, and to prepare derivative works of, or incorporate into other works, such Contributions, and grant and authorize sublicenses of the foregoing. The use and distribution may occur in any media formats and through any media channels. This license will apply to any form, media, or technology now known or hereafter developed, and includes our use of your name, company name, and franchise name, as applicable, and any of the trademarks, service marks, trade names, logos, and personal and commercial images you provide. You waive all moral rights in your Contributions, and you warrant that moral rights have not otherwise been asserted in your Contributions. We do not assert any ownership over your Contributions. You retain full ownership of all of your Contributions and any intellectual property rights or other proprietary rights associated with your Contributions. We are not liable for any statements or representations in your Contributions provided by you in any area on the Services. You are solely responsible for your Contributions to the Services and you expressly agree to exonerate us from any and all responsibility and to refrain from any legal action against us regarding your Contributions. We have the right, in our sole and absolute discretion, (1) to edit, redact, or otherwise change any Contributions; (2) to re-categorize any Contributions to place them in more appropriate locations on the Services; and (3) to pre-screen or delete any Contributions at any time and for any reason, without notice. We have no obligation to monitor your Contributions.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section6Widget() {
    return Container(
        key: section6,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('6. USER GENERATED CONTRIBUTIONS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "The Services may invite you to chat, create profile, add portfolio and create packages and may provide you with the opportunity to create, submit, post, display, transmit, perform, publish, distribute, or broadcast content and materials to us or on the Services, including but not limited to text, writings, video, audio, photographs, graphics, comments, suggestions, or personal information or other material (collectively, \"Contributions\"). Contributions may be viewable by other users of the Services and through third-party websites. As such, any Contributions you transmit may be treated as non-confidential and non-proprietary. When you create or make available any Contributions, you thereby represent and warrant that: The creation, distribution, transmission, public display, or performance, and the accessing, downloading, or copying of your Contributions do not and will not infringe the proprietary rights, including but not limited to the copyright, patent, trademark, trade secret, or moral rights of any third party. You are the creator and owner of or have the necessary licenses, rights, consents, releases, and permissions to use and to authorize us, the Services, and other users of the Services to use your Contributions in any manner contemplated by the Services and these Legal Terms. You have the written consent, release, and/or permission of each and every identifiable individual person in your Contributions to use the name or likeness of each and every such identifiable individual person to enable inclusion and use of your Contributions in any manner contemplated by the Services and these Legal Terms. Your Contributions are not false, inaccurate, or misleading." +
                  "Your Contributions are not unsolicited or unauthorized advertising, promotional materials, pyramid schemes, chain letters, spam, mass mailings, or other forms of solicitation. Your Contributions are not obscene, lewd, lascivious, filthy, violent, harassing, libelous, slanderous, or otherwise objectionable (as determined by us). Your Contributions do not ridicule, mock, disparage, intimidate, or abuse anyone. Your Contributions are not used to harass or threaten (in the legal sense of those terms) any other person and to promote violence against a specific person or class of people. Your Contributions do not violate any applicable law, regulation, or rule. Your Contributions do not violate the privacy or publicity rights of any third party. Your Contributions do not violate any applicable law concerning child pornography, or otherwise intended to protect the health or well-being of minors. Your Contributions do not include any offensive comments that are connected to race, national origin, gender, sexual preference, or physical handicap. Your Contributions do not otherwise violate, or link to material that violates, any provision of these Legal Terms, or any applicable law or regulation. Any use of the Services in violation of the foregoing violates these Legal Terms and may result in, among other things, termination or suspension of your rights to use the Services.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section5Widget() {
    return Container(
        key: section5,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('5. PROHIBITED ACTIVITIES',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "You may not access or use the Services for any purpose other than that for which we make the Services available. The Services may not be used in connection with any commercial endeavors except those that are specifically endorsed or approved by us.\n\nAs a user of the Services, you agree not to:",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          buildBulletPoint(
              "Systematically retrieve data or other content from the Services to create or compile, directly or indirectly, a collection, compilation, database, or directory without written permission from us."),
          buildBulletPoint(
              "Trick, defraud, or mislead us and other users, especially in any attempt to learn sensitive account information such as user passwords."),
          buildBulletPoint(
              "Circumvent, disable, or otherwise interfere with security-related features of the Services, including features that prevent or restrict the use or copying of any Content or enforce limitations on the use of the Services and/or the Content contained therein."),
          buildBulletPoint(
              "Disparage, tarnish, or otherwise harm, in our opinion, us and/or the Services."),
          buildBulletPoint(
              "Use any information obtained from the Services in order to harass, abuse, or harm another person."),
          buildBulletPoint(
              "Make improper use of our support services or submit false reports of abuse or misconduct."),
          buildBulletPoint(
              "Use the Services in a manner inconsistent with any applicable laws or regulations."),
          buildBulletPoint(
              "Engage in unauthorized framing of or linking to the Services."),
          buildBulletPoint(
              "Upload or transmit (or attempt to upload or to transmit) viruses, Trojan horses, or other material, including excessive use of capital letters and spamming (continuous posting of repetitive text), that interferes with any party’s uninterrupted use and enjoyment of the Services or modifies, impairs, disrupts, alters, or interferes with the use, features, functions, operation, or maintenance of the Services."),
          buildBulletPoint(
              "Engage in any automated use of the system, such as using scripts to send comments or messages, or using any data mining, robots, or similar data gathering and extraction tools."),
          buildBulletPoint(
              "Delete the copyright or other proprietary rights notice from any Content."),
          buildBulletPoint(
              "Attempt to impersonate another user or person or use the username of another user."),
          buildBulletPoint(
              "Upload or transmit (or attempt to upload or to transmit) any material that acts as a passive or active information collection or transmission mechanism, including without limitation, clear graphics interchange formats ('gifs'), 1×1 pixels, web bugs, cookies, or other similar devices (sometimes referred to as 'spyware' or 'passive collection mechanisms' or 'pcms')."),
          buildBulletPoint(
              "Interfere with, disrupt, or create an undue burden on the Services or the networks or services connected to the Services."),
          buildBulletPoint(
              "Harass, annoy, intimidate, or threaten any of our employees or agents or other users engaged in providing any portion of the Services to you."),
          buildBulletPoint(
              "Attempt to bypass any measures of the Services designed to prevent or restrict access to the Services, or any portion of the Services."),
          buildBulletPoint(
              "Copy or adapt the Services' software, including but not limited to Flash, PHP, HTML, JavaScript, or other code. Except as permitted by applicable law, decipher, decompile, disassemble, or reverse engineer any of the software comprising or in any way making up a part of the Services."),
          buildBulletPoint(
              "Except as may be the result of standard search engine or Internet browser usage, use, launch, develop, or distribute any automated system, including without limitation, any spider, robot, cheat utility, scraper, or offline reader that accesses the Services, or use or launch any unauthorized script or other software."),
          buildBulletPoint(
              "Use a buying agent or purchasing agent to make purchases on the Services."),
          buildBulletPoint(
              "Make any unauthorized use of the Services, including collecting usernames and/or email addresses of users by electronic or other means for the purpose of sending unsolicited email, or creating user accounts by automated means or under false pretenses."),
          buildBulletPoint(
              "Use the Services as part of any effort to compete with us or otherwise use the Services and/or the Content for any revenue-generating endeavor or commercial enterprise."),
          const SizedBox(height: 20),
        ]));
  }

  Widget section4Widget() {
    return Container(
        key: section4,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('4. USER REGISTRATION',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              "You may be required to register to use the Services. For registration, we may ask you to provide username, email and password. In addition to registration, you may be required to complete your profile by providing image, name, phone number, language, age. You agree to keep your password confidential and will be responsible for all use of your account and password. We reserve the right to remove, reclaim, or change a username you select if we determine, in our sole discretion, that such username is inappropriate, obscene, or otherwise objectionable.",
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 20),
        ]));
  }

  Widget section2Widget() {
    return Container(
      key: section2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('2. INTELLECTUAL PROPERTY RIGHTS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              'We are the owner or the licensee of all intellectual property rights in our Services, including all source code, databases, functionality, software, website designs, audio, video, text, photographs, and graphics in the Services (collectively, the "Content"), as well as the trademarks, service marks, and logos contained therein (the "Marks"). Our Content and Marks are protected by copyright and trademark laws (and various other intellectual property rights and unfair competition laws) and treaties in the United States and around the world. The Content and Marks are provided in or through the Services "AS IS" for your personal, non-commercial use or internal business purpose only.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor,
                  letterspacing: 0.4)),
          const SizedBox(height: 10),
          Text(
              "Your use of our Services (Needs to be changed, describe features of app and users data be used in those features)",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          const Text(
            "User’s terms:",
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          questionAndAnswer('Searching a photographer',
              "Our platform enables users to effortlessly search for photographers by either location or the photographer's name. The search results are carefully curated to match the entered criteria, ensuring that users can easily find photographers who meet their specific needs. Each photographer's profile is rich with detail, providing essential information such as their location, the various packages they offer, and their pricing."),
          questionAndAnswer("Booking a photoshoot",
              "When booking a photoshoot on our platform, users can explore photographer profiles, view their portfolios, read reviews, and select their preferred time, date, and location for the shoot. The platform also allows users to provide a detailed description for the shoot to ensure the photographer understands their specific needs.\nUpon confirming a booking, users are committing to the financial terms of the engagement, which encompasses the photoshoot's price, any applicable service fees, and taxes, among other potential costs, collectively referred to as the \"Total Price.\" In instances where a currency conversion is necessary due to the user opting for a currency different from that specified by the photographer, the conversion will be executed based on a rate determined by our platform.\nFinalizing a booking establishes a contractual agreement between the user and the photographer. Users are encouraged to thoroughly review all terms, including the cancellation policy and any other rules or requirements outlined in the photographer's profile or during the booking process. It's important for users to understand these terms fully before completing their booking."),
          questionAndAnswer("Booking Cancellation",
              "Our platform accords users the discretion to cancel a booking in the event that the photographer has not yet acknowledged or responded to the booking request. A 24-hour window is provided for the photographer to respond, beyond which the booking is deemed expired and becomes immutable by either party.\nImportantly, photographers also retain the right to cancel a booking prior to its confirmation, ensuring flexibility and fairness for both parties involved. Once a booking receives confirmation from the photographer, the option for cancellation is withdrawn, solidifying the booking's status as 'Confirmed'."),
          const SizedBox(height: 10),
          const Text(
            "Photographer’s terms:",
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          questionAndAnswer("Becoming a photographer",
              "As a photographer, the Nyoko platform empowers you with the opportunity to showcase your portfolio, images, and array of photoshoot services to our dynamic community of users, enabling you to monetize your expertise. The process of curating packages on our platform is designed to be straightforward, granting you full autonomy over the execution of your photoshoot services. You have the flexibility to determine your pricing, set your availability, choose your preferred locations, and specify the services included in each package. This approach ensures that you can tailor your offering to align with your professional vision and client needs, all within the framework of our terms of service."),
          questionAndAnswer("Packages",
              "As a photographer on our platform, you have the capability to craft your own unique packages, specifying details such as price, availability, and the location of your photoshoots. Part of setting up your offering involves uploading your portfolio, showcasing your work to potential clients and helping them make an informed decision.\nOur platform provides intuitive tools to streamline the creation and management of your packages. It's imperative that your packages contain comprehensive and accurate information regarding the services you provide, including any additional fees (if applicable), and the terms and conditions that your clients need to be aware of. You bear the responsibility for the actions and the content you provide, ensuring that details like your availability and portfolio are kept current and reflective of your offerings. While our platform allows for the creation of multiple packages, each tailored to different client needs, it's crucial that each package remains distinct and clearly defined. Adhering to these guidelines ensures a trustworthy and transparent marketplace for both you and your potential clients."),
          questionAndAnswer("Accepting Booking",
              "When you accept a booking request or confirm a booking through the Nyoko platform, you are directly entering into an agreement with the user, committing to deliver your photoshoot services as detailed in your package. This agreement encompasses the delivery of services at the prices you've specified in your package. It's crucial that any additional terms or conditions you set forth in agreements with users are in harmony with our Terms of Service, any supplementary legal terms, our policies, and the information outlined in your package. Furthermore, these terms must be clearly highlighted within the description of your package.\nNyoko does not impose any fees for accepting bookings. The entire amount agreed upon for photoshoots or bookings is directly transferred to you, the photographer, without any deductions. This model is designed to support our photographers fully, ensuring that you receive the full value of your work without having to worry about additional fees."),
          questionAndAnswer("Independence from Platform",
              "As a photographer utilizing the Nyoko platform, your status is that of an independent contractor, distinct from being an employee, representative, collaborator, or partner of Nyoko. We recognize and respect your autonomy in conducting your business, underscoring that we do not exert any oversight or dictate the specifics of your photoshoot services. You retain full discretion in determining if, when, and how you wish to offer your services, including the freedom to set your own prices and terms for each photoshoot. This framework is designed to affirm your independence while providing a supportive platform to connect with potential clients."),
          questionAndAnswer("Legal Obligations",
              "As a photographer offering services through our app, it is imperative that you possess a comprehensive understanding of and adhere to any applicable laws, regulations, and agreements with third parties that might affect your packages or photoshoot services. For instance, certain locations may have restrictions or necessitate permissions for conducting photoshoots, which could be influenced by property ownership, public space regulations, or specific venue policies.\nMoreover, pricing for your services should be set with consideration to market standards, and any licensing requirements for conducting commercial photography activities must be meticulously observed, as these can vary significantly depending on local jurisdiction. It's also crucial that the information you provide in your listings, including details about the shoot location, package offerings, and pricing, remains accurate and up to date.\nIn some areas, professional photography may require specific permits or licenses, especially if the shoots are conducted in unique or regulated environments. It's your responsibility to ensure that all legal and regulatory obligations are met, including securing any necessary permissions for the use of particular locations.\nWe advise all photographers to conduct their due diligence and, if necessary, consult with legal professionals to fully understand the implications of local laws and regulations on their services. Managing and utilizing personal data of clients should also be in strict compliance with applicable privacy laws and the terms outlined in our platform, including our privacy standards. It's crucial to stay informed and compliant with these requirements to ensure a smooth and lawful operation of your photography services on our platform."),
          questionAndAnswer("Your submissions and contributions",
              "Please review this section and the \"PROHIBITED ACTIVITIES\" section carefully prior to using our Services to understand the rights you give us and obligations you have when you post or upload any content through the Services."),
          questionAndAnswer("Submissions:",
              "By directly sending us any question, comment, suggestion, idea, feedback, or other information about the Services (\"Submissions\"), you agree to assign to us all intellectual property rights in such Submission. You agree that we shall own this Submission and be entitled to its unrestricted use and dissemination for any lawful purpose, commercial or otherwise, without acknowledgment or compensation to you."),
          questionAndAnswer("Contributions:",
              "The Services may invite you to chat, create profile, add portfolio and create packages during which you may submit, post, display, transmit, publish, distribute or broadcast content and materials to us or through the Services, including but not limited to text, writings, video, audio, photographs, music, graphics, comments, reviews, rating suggestions, personal information, or other material (\"Contributions\"). Any Submission that is publicly posted shall also be treated as a Contribution. You understand that Contributions may be viewable by other users of the Services and possibly through third-party websites."),
          questionAndAnswer("You are responsible for what you post or upload",
              "By sending us Submissions and/or posting Contributions through any part of the Services or making Contributions accessible through the Services, you:\nConfirm that you have read and agree with our \"PROHIBITED ACTIVITIES\" and will not post, send, publish, upload, or transmit through the Services any Submission nor post any Contribution that is illegal, harassing, hateful, harmful, defamatory, obscene, bullying, abusive, discriminatory, threatening to any person or group, sexually explicit, false, inaccurate, deceitful, or misleading; to the extent permissible by applicable law, waive any and all moral rights to any such Submission and/or Contribution; warrant that any such Submission and/or Contributions are original to you or that you have the necessary rights and licenses to submit such Submissions and/or Contributions and that you have full authority to grant us the above mentioned rights in relation to your Submissions and/or Contributions; and warrant and represent that your Submissions and/or Contributions do not constitute confidential information. You are solely responsible for your Submissions and/or Contributions and you expressly agree to reimburse us for any and all losses that we may suffer because of your breach of (a) this section, (b) any third party’s intellectual property rights, or (c) applicable law."),
          questionAndAnswer("We may remove or edit your Content",
              "Although we have no obligation to monitor any Contributions, we shall have the right to remove or edit any Contributions at any time without notice if in our reasonable opinion we consider such Contributions harmful or in breach of these Legal Terms. If we remove or edit any such Contributions, we may also suspend or disable your account and report you to the authorities."),
          questionAndAnswer("Copyright infringement",
              "We respect the intellectual property rights of others. If you believe that any material available on or through the Services infringes upon any copyright you own or control, please immediately refer to the \"COPYRIGHT INFRINGEMENTS\" section below.")
        ],
      ),
    );
  }

  Widget section3Widget() {
    return Container(
      key: section3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('3. USER REPRESENTATIONS',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text("By using the Services, you represent and warrant that:",
              style: WebStyles.h8Bold(ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          buildBulletPoint(
              "all registration information you submit will be true, accurate, current, and complete"),
          buildBulletPoint(
              "you will maintain the accuracy of such information and promptly update such registration information as necessary"),
          buildBulletPoint(
              "you have the legal capacity and you agree to comply with these Legal Terms"),
          buildBulletPoint(
              "you are not a minor in the jurisdiction in which you reside"),
          buildBulletPoint(
              "you will not access the Services through automated or non-human means, whether through a bot, script or otherwise"),
          buildBulletPoint(
              "you will not use the Services for any illegal or unauthorized purpose"),
          buildBulletPoint(
              "your use of the Services will not violate any applicable law or regulation. If you provide any information that is untrue, inaccurate, not current, or incomplete, we have the right to suspend or terminate your account and refuse any and all current or future use of the Services (or any portion thereof)."),
        ],
      ),
    );
  }

  Widget section1Widget() {
    return Container(
        key: section1,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('1. OUR SERVICES',
              style:
                  WebStyles.h6Bold(color: ColorConsts.kHeadingsAndLogosColor)),
          const SizedBox(height: 10),
          Text(
              'The information provided when using the Services is not intended for distribution to or use by any person or entity in any jurisdiction or country where such distribution or use would be contrary to law or regulation or which would subject us to any registration requirement within such jurisdiction or country. Accordingly, those persons who choose to access the Services from other locations do so on their own initiative and are solely responsible for compliance with local laws, if and to the extent local laws are applicable.',
              style: WebStyles.h8(ColorConsts.kHeadingsAndLogosColor,
                  letterspacing: 0.4)),
          const SizedBox(height: 20),
        ]));
  }
}
