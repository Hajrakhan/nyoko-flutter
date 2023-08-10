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
import 'package:nyoko/consts.dart';
import 'package:nyoko/models/bookings.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/location.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/auth/widgets/button.dart';
import 'package:nyoko/screens/common/widgets/input_feilds.dart';
import 'package:nyoko/screens/packages/widgets/priceFeild.dart';
import 'package:nyoko/widgets/topbar.dart';
import 'package:nyoko/screens/packages/widgets/cover.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class EditPkgWidget extends StatefulWidget {
  static const routeName = '/editPkg';
  final PackageModel pkg;
  const EditPkgWidget({super.key, required this.pkg});

  @override
  State<EditPkgWidget> createState() => _EditPkgWidgetState();
}

class _EditPkgWidgetState extends State<EditPkgWidget> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();

  final _photoController = TextEditingController();
  final _descriptionController = TextEditingController();
  var _selectedCategory;
  late UpdateBookingItem _bookingItemToBeUpdated;
  final _formKey = GlobalKey<FormState>();

  Future<List<BookingCatagory>> _catagories = Future.value([]);
  var _selectedImagePath;
  //check if the provided path is a url or a local path
  final RegExp urlRegex = RegExp(r'^(?:[a-z]+:)?//', caseSensitive: false);
  bool _isLoading = false;
  int longerThenExpected = 5;
  String currentLocation = '';

  @override
  void initState() {
    super.initState();
    //remove any ALphabets from price and make it a number
    var localprice = widget.pkg.bookingItem?.price = double.parse(widget
            .pkg.bookingItem!.price
            .toString()
            .replaceAll(RegExp('[^0-9.]'), ''))
        .toString();
    _titleController.text = widget.pkg.bookingItem?.name ?? '';
    _priceController.text = localprice ?? '';
    _durationController.text = widget.pkg.bookingItem?.time.toString() ?? '';
    _photoController.text = widget.pkg.bookingItem?.photos ?? '';
    _descriptionController.text = widget.pkg.bookingItem?.description ?? '';
    _selectedImagePath = widget.pkg.bookingItem?.coverImage;
    _catagories =
        Provider.of<PackageProvider>(context, listen: false).getAllCatagories();

    _bookingItemToBeUpdated = UpdateBookingItem(
      id: widget.pkg.bookingItem!.id ?? 0,
      catagoryId: widget.pkg.bookingItem!.catagoryId ?? 0,
      name: _titleController.text,
      price: _priceController.text,
      time: int.parse(_durationController.text),
      photos: _photoController.text,
      description: _descriptionController.text,
      coverImage: _selectedImagePath,
    );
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
      return Form(
        key: _formKey,
        child: Scaffold(
          appBar: AppBar(title: TopBar(title: 'NYOKO', logedIn: true)),
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 0,
                minWidth: double.infinity,
              ),
              child: ListView(
                scrollDirection: Axis.vertical,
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
                                              source: ImageSource.gallery)
                                          .then((value) {
                                        setState(() {
                                          _selectedImagePath = value!.path;
                                        });
                                      })
                                    }),
                              )
                            : GestureDetector(
                                onTap: () => {
                                  ImagePicker()
                                      .pickImage(source: ImageSource.gallery)
                                      .then((value) {
                                    setState(() {
                                      _selectedImagePath = value!.path;
                                    });
                                  })
                                },
                                child: Stack(children: [
                                  //math the _selectedImagePath with urlRegEx
                                  urlRegex.hasMatch(_selectedImagePath)
                                      ? Container(
                                          height: 150,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            image: DecorationImage(
                                              image: NetworkImage(
                                                _selectedImagePath,
                                              ),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                      : Container(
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
                                          color: kAccentColor.withOpacity(0.7),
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
                                _selectedCategory = snapshot.data!.firstWhere(
                                    (element) =>
                                        element.id ==
                                        widget.pkg.bookingItem?.catagoryId,
                                    orElse: () => snapshot.data!.first);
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
                                        ?.map((e) =>
                                            DropdownMenuItem<BookingCatagory>(
                                              value: e,
                                              child:
                                                  //wont overflow
                                                  Text(
                                                '${e.name} ',
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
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
                          hintText: 'Price',
                          controller: _priceController,
                          context: context,
                          inputType: TextInputType.number,
                          obscureText: false,
                          currency: 'USD',
                          validator: (value) {
                            if (value.isEmpty) {
                              return 'Please enter a price';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        inputFeildCommon(
                          hintText: 'Photos',
                          controller: _photoController,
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
                          hintText: 'Description',
                          controller: _descriptionController,
                          inputType: TextInputType.text,
                          obscureText: false,
                          maxLines: 5,
                          validator: (value) {
                            if (value.isEmpty) {
                              return 'Please enter a description';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        buttonCustom(
                            title: 'Submit',
                            onPressed: () {
                              setState(() {
                                _isLoading = true;
                              });
                              if (_formKey.currentState!.validate()) {
                                _durationController.text.isEmpty
                                    ? _durationController.text = '60'
                                    : _durationController.text;
                                _bookingItemToBeUpdated = UpdateBookingItem(
                                  id: widget.pkg.bookingItem!.id ?? 0,
                                  name: _titleController.text,
                                  description: _descriptionController.text,
                                  time: int.parse(_durationController.text),
                                  catagoryId: _selectedCategory.id,
                                  coverImage: _selectedImagePath,
                                  price: _priceController.text,
                                  photos: _photoController.text,
                                );
                                Provider.of<PackageProvider>(context,
                                        listen: false)
                                    .updateBookingItem(_bookingItemToBeUpdated)
                                    .then((value) {
                                  if (value == 200) {
                                    Provider.of<PackageProvider>(context,
                                            listen: false)
                                        .getPackages()
                                        .then((value) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Package Created'),
                                        ),
                                      );
                                      Navigator.of(context).pop();
                                    });
                                  }
                                  if (value == 400) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Something went wrong'),
                                      ),
                                    );
                                  }
                                  if (value == 403) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Unauthorized'),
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
        ),
      );
    }
  }
}
