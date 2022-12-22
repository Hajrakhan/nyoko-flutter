import 'package:flutter/material.dart';
import 'package:flutter_google_places/flutter_google_places.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/auth_p.dart';
import 'package:nyoko/providers/notification_p.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/dashboard.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/search_bar.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({Key? key}) : super(key: key);
  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  TextEditingController controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    Provider.of<Authentication>(context, listen: false)
        .verifyToken()
        .then((value) => {
              if (value != 200)
                {
                  Provider.of<Authentication>(context, listen: false)
                      .refreshToken()
                      .then((value) => {
                            if (value != 200)
                              {
                                Provider.of<Authentication>(context,
                                        listen: false)
                                    .logout()
                              }
                            else
                              {
                                Provider.of<Authentication>(context,
                                        listen: false)
                                    .logout()
                              }
                          })
                }
            });
    Provider.of<NotificationProvider>(context, listen: false)
        .getNewNotifications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    //if role is photographer then navigate to photographer home screen
    bool ispr =
        Provider.of<ProfileP>(context, listen: false).isVerifiedPhotographer();
    if (ispr) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isPhotographer =
        Provider.of<ProfileP>(context).isVerifiedPhotographer();
    bool isloggedIn = Provider.of<Authentication>(context).isAuth;

    return Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: AppBar(
          backgroundColor: kBackgroundColor,
          elevation: 0,
          title: TopBar(
            title: 'NYOKO',
            logedIn: false,
          ),
        ),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 30,
                  ),
                  searchBar(
                    context,
                    controller: controller,
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  const Text(
                    'Find a professional  photographer in Qatar',
                    style: TextStyle(
                      color: kTextColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      fontFamily: kFontFamily,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ]),
          ),
        ),
        bottomNavigationBar: isPhotographer && isloggedIn
            ? AuthBottomBar(currentIndex: 0)
            : BottomBar(
                currentIndex: 0,
              ));
  }
}
