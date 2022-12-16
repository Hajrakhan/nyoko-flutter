import 'package:flutter/material.dart';
import 'package:nyoko/common.dart';
import 'package:nyoko/models/profile.dart';
import 'package:nyoko/providers/profile_p.dart';
import 'package:nyoko/screens/profile/widgets/discription.dart';
import 'package:nyoko/screens/profile/widgets/heading.dart';
import 'package:nyoko/screens/profile/widgets/images_handle.dart';
import 'package:nyoko/screens/profile/widgets/name.dart';
import 'package:nyoko/screens/profile/widgets/subtitle.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class ProfileShow extends StatelessWidget {
  final Future<ProfileModel> profile;
  const ProfileShow({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        child: FutureBuilder<ProfileModel>(
            future: profile,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bgAndPP(
                      bgImage: snapshot.data!.coverImage ?? '',
                      ppImage: snapshot.data!.profileImage ?? '',
                    ),
                    const SizedBox(
                      height: 80,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: fullName(
                          name:
                              '${snapshot.data!.firstName} ${snapshot.data!.lastName}'),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    subTitle(
                        title:
                            'Upload your cover photo that reflectes the package'),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'About Me', fontSize: 20),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.about),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Email', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.email ?? ''),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Birth Date', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(
                        title:
                            '${snapshot.data!.dateBirth.day}  ${monthName(snapshot.data!.dateBirth.month)}  ${snapshot.data!.dateBirth.year}'),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Languages', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.languages),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Gender', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.gender),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Home Address', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.homeLocation),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Phone Number', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.phone),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Custom URL', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(
                        title:
                            'https://www.nyoko.com/${snapshot.data!.username}'),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Camera Model', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    discriptionP(title: snapshot.data!.camera),
                    const SizedBox(
                      height: 20,
                    ),
                  ],
                );
              } else if (snapshot.hasError) {
                return Text("${snapshot.error}");
              }
              return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    shimmerbgandPP(),
                    const SizedBox(
                      height: 80,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: shimerName(),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    subTitle(
                        title:
                            'Upload your cover photo that reflectes the package'),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'About Me', fontSize: 20),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(100),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Email', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Birth Date', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Languages', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Gender', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Home Address', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Phone Number', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Custom URL', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                    headingProfile(title: 'Camera Model', fontSize: 18),
                    const SizedBox(
                      height: 10,
                    ),
                    shimerDiscription(20),
                    const SizedBox(
                      height: 20,
                    ),
                  ]);
            }));
  }
}
