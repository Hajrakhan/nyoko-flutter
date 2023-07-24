import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/providers/userP.dart';
import 'package:nyoko/screens/checklist.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:provider/provider.dart';

Widget topGridDesktop() {
  return Row(
    children: [
      Expanded(
        flex: 20,
        child: Container(
          decoration: BoxDecoration(
            color: kAccentColor,
            borderRadius: const BorderRadius.all(
              Radius.circular(10),
            ),
            border: Border.all(
              color: kAccentColor,
              width: 0,
            ),
          ),
          child: Consumer<ProfileP>(
            builder: (context, ProfileP profile, child) {
              return FutureBuilder(
                  future: profile.completionStatus(),
                  builder: (context, AsyncSnapshot snapshot) {
                    print(snapshot.data);
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        const Text('Profile Creation',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12)),
                        const SizedBox(
                          height: 20,
                        ),
                        snapshot.data == 100
                            ? SvgPicture.asset(
                                roundedTickIcon,
                                height: 32,
                                color: Colors.green,
                              )
                            : const Icon(
                                Icons.incomplete_circle,
                                color: kSecondaryColor,
                                size: 32,
                              ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                            snapshot.data != null
                                ? '${snapshot.data}% Complete'
                                : '0% Complete',
                            style: const TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12)),
                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    );
                  });
            },
          ),
        ),
      ),
      const Expanded(
        flex: 1,
        child: SizedBox(),
      ),
      Expanded(
        flex: 20,
        child: Container(
          decoration: BoxDecoration(
            color: kAccentColor,
            borderRadius: const BorderRadius.all(
              Radius.circular(10),
            ),
            border: Border.all(
              color: kAccentColor,
              width: 0,
            ),
          ),
          child: Consumer<ProfileP>(
            builder: (context, ProfileP profile, child) {
              return FutureBuilder(
                  future: profile.completionStatus(),
                  builder: (context, AsyncSnapshot snapshot) {
                    print(snapshot.data);
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        const Text('Profile Status',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12)),
                        const SizedBox(
                          height: 20,
                        ),
                        snapshot.data == 100
                            ? SvgPicture.asset(
                                roundedTickIcon,
                                height: 32,
                                color: Colors.green,
                              )
                            : const Icon(
                                Icons.incomplete_circle,
                                color: kSecondaryColor,
                                size: 32,
                              ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                            snapshot.data != null
                                ? '${snapshot.data}% Complete'
                                : '0% Complete',
                            style: const TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12)),
                        const SizedBox(
                          height: 20,
                        ),
                      ],
                    );
                  });
            },
          ),
        ),
      ),
      const Expanded(
        flex: 1,
        child: SizedBox(),
      ),
      Expanded(
        flex: 20,
        child: Container(
            decoration: BoxDecoration(
              color: kAccentColor,
              borderRadius: const BorderRadius.all(
                Radius.circular(10),
              ),
              border: Border.all(
                color: kAccentColor,
                width: 0,
              ),
            ),
            child: Consumer<UserP>(builder: (context, UserP user, child) {
              return FutureBuilder(
                  future: user.getChecklist(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return GestureDetector(
                        onTap: () {
                          PersistentNavBarNavigator.pushNewScreen(context,
                              screen: const ChecklistScreen(),
                              withNavBar: true);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 20,
                            ),
                            const Text('Checklist',
                                style: TextStyle(
                                    color: kSecondaryColor,
                                    fontFamily: kFontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12)),
                            const SizedBox(
                              height: 20,
                            ),
                            SvgPicture.asset(
                              checklistsIcon,
                              height: 32,
                              color: kSecondaryColor,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              snapshot.data?.profileCompletionPercentage == 100
                                  ? 'Completed'
                                  : 'Incomplete',
                              style: const TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                          ],
                        ),
                      );
                    } else {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 20,
                          ),
                          const Text('Checklist',
                              style: TextStyle(
                                  color: kSecondaryColor,
                                  fontFamily: kFontFamily,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                          const SizedBox(
                            height: 20,
                          ),
                          SvgPicture.asset(
                            checklistsIcon,
                            height: 32,
                            color: kSecondaryColor,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          const Text(
                            'Clear',
                            style: TextStyle(
                                color: kSecondaryColor,
                                fontFamily: kFontFamily,
                                fontWeight: FontWeight.w600,
                                fontSize: 12),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      );
                    }
                  });
            })),
      ),
    ],
  );
}
