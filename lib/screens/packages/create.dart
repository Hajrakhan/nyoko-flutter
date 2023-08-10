import 'dart:async';
import 'dart:io';

import 'package:delayed_widget/delayed_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/location.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/widgets/priceFeild.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:nyoko/screens/packages/widgets/cover.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class CreatePkgWidget extends StatefulWidget {
  static const routeName = '/createPkg';
  const CreatePkgWidget({super.key});

  @override
  State<CreatePkgWidget> createState() => _CreatePkgWidgetState();
}

class _CreatePkgWidgetState extends State<CreatePkgWidget> {
  PackagesScreen? ancestor;
  bool serviceEnabled = false;
  LocationPermission permission = LocationPermission.denied;
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();

  final _photoController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  var _selectedCategory;
  final _formKey = GlobalKey<FormState>();
  final bool _location = false;
  final List<int> _locationIds = [];
  final List<LocationsModel> _locations = [];
  //user currency code
  String _currency = 'USD';
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));

  ScrollController _scrollController = ScrollController();
  Future<List<BookingCatagory>> _catagories = Future.value([]);
  bool _locationLoading = false;
  var _selectedImagePath;
  bool _isLoading = false;
  int longerThenExpected = 5;
  String currentLocation = '';
  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _photoController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    LocalStorage storage = LocalStorage('nyoko');
    _currency = storage.getItem('currency');
    _catagories =
        Provider.of<PackageProvider>(context, listen: false).getAllCatagories();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SpinKitDoubleBounce(
              color: kSecondaryColor,
              size: 50.0,
            ),
            const SizedBox(height: 20),
            const Text(
              'Creating Package',
              style: TextStyle(
                color: kSecondaryColor,
                fontSize: 20,
              ),
            ),
            //if time pass more than 5 sec show message
            DelayedWidget(
              delayDuration: const Duration(seconds: 5),
              animationDuration: const Duration(seconds: 1),
              child: const Column(
                children: [
                  SizedBox(height: 20),
                  Text(
                    'This might take a while',
                    style: TextStyle(
                      color: kSecondaryColor,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(title: TopBar(title: 'NYOKO', logedIn: true)),
        body: Form(
          key: _formKey,
          child: ListView.builder(
              itemCount: 1,
              scrollDirection: Axis.vertical,
              controller: _scrollController,
              itemBuilder: (context, index) {
                return SingleChildScrollView(
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Container(
                      padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 20),
                                _selectedImagePath == null
                                    ? pkgCoverButton(
                                        context,
                                        (() => {
                                              ImagePicker()
                                                  .pickImage(
                                                      source:
                                                          ImageSource.gallery)
                                                  .then((value) {
                                                setState(() {
                                                  _selectedImagePath =
                                                      value!.path;
                                                });
                                              })
                                            }),
                                      )
                                    : GestureDetector(
                                        onTap: () => {
                                          ImagePicker()
                                              .pickImage(
                                                  source: ImageSource.gallery)
                                              .then((value) {
                                            setState(() {
                                              _selectedImagePath = value!.path;
                                            });
                                          })
                                        },
                                        child: Stack(children: [
                                          Container(
                                            height: 150,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              image: DecorationImage(
                                                image: FileImage(
                                                  File(_selectedImagePath),
                                                ),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: GestureDetector(
                                              onTap: () => {
                                                setState(() {
                                                  _selectedImagePath = null;
                                                })
                                              },
                                              child: Container(
                                                height: 30,
                                                width: 30,
                                                decoration: BoxDecoration(
                                                  color: kAccentColor
                                                      .withOpacity(0.7),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: const Icon(Icons.delete,
                                                    color: Colors.red),
                                              ),
                                            ),
                                          ),
                                        ]),
                                      ),
                                const SizedBox(height: 20),
                                //drop down feild
                                Container(
                                  width: double.infinity,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: kAccentColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                      child: FutureBuilder(
                                    future: _catagories,
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        return Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20),
                                          child: DropdownButtonFormField(
                                            isExpanded: true,
                                            dropdownColor: kAccentColor,
                                            value: _selectedCategory,
                                            menuMaxHeight: 300,
                                            alignment: Alignment.centerLeft,
                                            decoration: const InputDecoration(
                                              border: InputBorder.none,
                                            ),
                                            iconSize: 30,
                                            iconEnabledColor: Colors.white,
                                            hint: const Text(
                                              'Select Category',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            items: snapshot.data
                                                ?.map((e) => DropdownMenuItem<
                                                        BookingCatagory>(
                                                      value: e,
                                                      child:
                                                          //wont overflow
                                                          Text(
                                                        '${e.name} ',
                                                        style: const TextStyle(
                                                          fontSize: 20,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ))
                                                .toList(),
                                            onChanged: (value) {
                                              setState(() {
                                                _selectedCategory = value!;
                                              });
                                            },
                                          ),
                                        );
                                      } else {
                                        return Shimmer.fromColors(
                                          baseColor: Colors.black26,
                                          highlightColor: Colors.grey[300]!,
                                          child: Container(
                                            width: double.infinity,
                                            height: 60,
                                            decoration: const BoxDecoration(
                                              color: kPrimaryColor,
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(10),
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  )),
                                ),
                                const SizedBox(height: 20),
                                inputFeildCommon(
                                  hintText: 'Title',
                                  controller: _titleController,
                                  maxLength: 100,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  validator: (value) {
                                    if (value.isEmpty) {
                                      return 'Please enter a title';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                //price Feild with trailing icon
                                priceFeildPkg(
                                  hintText: 'Eg. 10',
                                  controller: _priceController,
                                  inputType: TextInputType.number,
                                  obscureText: false,
                                  currency: _currency,
                                  context: context,
                                  validator: (value) {
                                    if (value.isEmpty) {
                                      return 'Please enter a price';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                inputFeildCommon(
                                  hintText: 'Eg. 20 to 30 photos',
                                  controller: _photoController,
                                  maxLength: 30,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  validator: (value) {
                                    if (value.isEmpty) {
                                      return 'Please enter a duration';
                                    }
                                    return null;
                                  },
                                ),
                                // const SizedBox(height: 20),
                                // inputFeildCommon(
                                //   hintText: 'Avrage Duration',
                                //   controller: _durationController,
                                //   inputType: TextInputType.number,
                                //   obscureText: false,
                                //   validator: (value) {
                                //     if (value.isEmpty) {
                                //       return 'Please enter a duration';
                                //     }
                                //     return null;
                                //   },
                                // ),
                                const SizedBox(height: 20),
                                inputFeildCommon(
                                  hintText: 'I will ...',
                                  controller: _descriptionController,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  maxLines: 5,
                                  maxLength: 500,
                                  validator: (value) {
                                    if (value.isEmpty) {
                                      return 'Please enter a description';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                //A feild to search for a location
                                inputFeildCommon(
                                  hintText: 'Location',
                                  controller: _locationController,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  enabled: _locationLoading ? false : true,
                                  onChanged: (value) {
                                    setState(() {
                                      predictions =
                                          places.findAutocompletePredictions(
                                        value,
                                      );
                                    });
                                  },
                                  validator: (value) {
                                    if (_locationIds.isEmpty) {
                                      return 'Please enter a location';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                //show pridicted locations in overlay
                                FutureBuilder(
                                  future: predictions,
                                  builder: (context, snapshot) {
                                    if (snapshot.hasError) {
                                      return const Text('Error');
                                    }
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const LinearProgressIndicator();
                                    }
                                    if (snapshot.hasData) {
                                      return ListView.builder(
                                        shrinkWrap: true,
                                        itemCount:
                                            snapshot.data?.predictions.length,
                                        itemBuilder: (context, index) {
                                          return ListTile(
                                            title: Text(
                                                snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .fullText,
                                                style: const TextStyle(
                                                  color: kSecondaryColor,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily: kFontFamily,
                                                )),
                                            onTap: () {
                                              setState(() {
                                                _locationController.text = '';
                                                predictions = Future.value(
                                                    const FindAutocompletePredictionsResponse(
                                                        []));
                                              });
                                              LocationsModel location =
                                                  LocationsModel(
                                                name: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .primaryText,
                                                googlePlaceId: snapshot.data!
                                                    .predictions[index].placeId,
                                                address: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .fullText,
                                                locality: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .secondaryText
                                                    .trim()
                                                    .split(',')
                                                    .first,
                                                areaLevel1: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .primaryText,
                                                areaLevel2: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .secondaryText,
                                                country: snapshot
                                                    .data!
                                                    .predictions[index]
                                                    .secondaryText
                                                    .trim()
                                                    .split(',')
                                                    .last,
                                              );
                                              setState(() {
                                                _locationLoading = true;
                                              });
                                              Provider.of<LocationP>(context,
                                                      listen: false)
                                                  .addLocation(location)
                                                  .then((value) {
                                                setState(() {
                                                  _locationLoading = false;
                                                  _locations.add(value);
                                                  _locationIds.add(value.id!);
                                                });
                                              });
                                            },
                                          );
                                        },
                                      );
                                    }
                                    return const SizedBox();
                                  },
                                ),
                                const SizedBox(height: 20),
                                //show locations selected in chips
                                Wrap(
                                  spacing: 10,
                                  children: _locations.reversed
                                      .map(
                                        (e) => Chip(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          label: Text('${e.address}'),
                                          onDeleted: () {
                                            setState(() {
                                              _locations.remove(e);
                                              _locationIds.remove(e.id);
                                            });
                                          },
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 20),
                                //button to  submit the form
                                buttonCustom(
                                    title: 'Submit',
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        _durationController.text.isEmpty
                                            ? _durationController.text = '60'
                                            : _durationController.text;
                                        CreateBookingItem bookingItem =
                                            CreateBookingItem(
                                          name: _titleController.text,
                                          description:
                                              _descriptionController.text,
                                          locations: _locationIds,
                                          time: int.parse(
                                              _durationController.text),
                                          catagoryId: _selectedCategory.id,
                                          coverImage: _selectedImagePath,
                                          price: _priceController.text,
                                          photos: _photoController.text,
                                        );
                                        setState(() {
                                          _isLoading = true;
                                        });
                                        Provider.of<PackageProvider>(context,
                                                listen: false)
                                            .createBookingItem(bookingItem)
                                            .then((value) {
                                          if (value == 201) {
                                            setState(() {
                                              _isLoading = false;
                                            });

                                            EasyLoading.showSuccess(
                                                'Package created successfully');
                                          }
                                          if (value == 400) {
                                            setState(() {
                                              _isLoading = false;
                                            });
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Something went wrong'),
                                              ),
                                            );
                                          }
                                          if (value == 403) {
                                            setState(() {
                                              _isLoading = false;
                                            });
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text('Unauthorized'),
                                              ),
                                            );
                                          }
                                          if (value == 500) {
                                            setState(() {
                                              _isLoading = false;
                                            });
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text('Server error'),
                                              ),
                                            );
                                          }
                                          //too many requests
                                          if (value == 429) {
                                            setState(() {
                                              _isLoading = false;
                                            });
                                            EasyLoading.showError(
                                                'You Exceeded the limit of 4 packages on your account');
                                          }
                                        });
                                      }
                                    })
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
        ),
      );
    }
  }
}
