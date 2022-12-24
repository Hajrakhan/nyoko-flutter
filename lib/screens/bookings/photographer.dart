import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/screens/bookings/widgets/picturecarasul.dart';
import 'package:nyoko/widgets/bootom_bar.dart';
import 'package:nyoko/widgets/topbar.dart';

class PhotographerProfile extends StatefulWidget {
  static const routeName = '/photographer';
  const PhotographerProfile({super.key});

  @override
  State<PhotographerProfile> createState() => _PhotographerProfileState();
}

class _PhotographerProfileState extends State<PhotographerProfile> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: TopBar(title: 'NYOKO', logedIn: false)),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              imageSliderPP(1),
              const SizedBox(height: 20),
              //row  with profile picture and name
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(width: 20),
                  const CircleAvatar(
                    radius: 50,
                    backgroundImage: CachedNetworkImageProvider(
                      'https://via.placeholder.com/150',
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Photographer Name',
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: kFontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Icon(
                            Icons.location_on_outlined,
                            color: kSecondaryColor,
                          ),
                          Text(
                            'Diani Beach, Kenya',
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Icon(
                            Icons.star,
                            color: kSecondaryColor,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '4.5 (100 reviews)',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Hello, I am a photographer based in Nairobi. I have been in the industry for 5 years and I have worked with many clients. I am passionate about photography and I love to capture the best moments in life. I am available for all kinds of photography including weddings, portraits, events, and more. I am also available for travel.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: kFontFamily,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: kAccentColor,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Center(
                  child: Text(
                    'Send Message',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              //card with date and time feilds amd package feild
              Card(
                color: kPrimaryColor,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                     
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Icon(
                            Icons.access_time,
                            color: kSecondaryColor,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Time',
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: const [
                          Icon(
                            Icons.photo_camera,
                            color: kSecondaryColor,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Package',
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: kFontFamily,
                              fontWeight: FontWeight.w600,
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
        bottomNavigationBar: const BottomBar(currentIndex: 0));
  }
}
