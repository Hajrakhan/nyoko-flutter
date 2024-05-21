import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/styles/consts.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/location.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/location.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/widgets/button.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/widgets/cover.dart';
import 'package:nyoko/screens/packages/widgets/priceFeild.dart';
import 'package:nyoko/screens/profile/widgets/edit.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/widgets/infowidget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class CreatePkgWidget extends StatefulWidget {
  const CreatePkgWidget({super.key});

  @override
  State<CreatePkgWidget> createState() => _CreatePkgWidgetState();
}

class _CreatePkgWidgetState extends State<CreatePkgWidget> {
  PackagesScreen? ancestor;
  bool serviceEnabled = false;
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();

  final _photoController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  var _selectedCategory;
  final _formKey = GlobalKey<FormState>();
  final List<int> _locationIds = [];
  final List<LocationsModel> _locations = [];
  //user currency code
  final places = FlutterGooglePlacesSdk(dotenv.env['GOOGLE_MAP_API_KEY']!);
  Future<FindAutocompletePredictionsResponse> predictions =
      Future.value(const FindAutocompletePredictionsResponse([]));

  final ScrollController _scrollController = ScrollController();
  Future<List<BookingCatagory>> _catagories = Future.value([]);
  bool _locationLoading = false;
  var _selectedImagePath;
  int longerThenExpected = 5;
  String currentLocation = '';
  String? error;
  bool? isError;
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
    _catagories =
        Provider.of<PackageProvider>(context, listen: false).getAllCatagories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    //update currency
    //get current location
  }
  //on come back from the next screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView.builder(
            itemCount: 1,
            scrollDirection: Axis.vertical,
            controller: _scrollController,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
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
                              error != null
                                  ? Container(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: InfoWidget(
                                        content: error!,
                                        type: isError == true
                                            ? AppString.error
                                            : AppString.success,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                              const SizedBox(height: 20),

                              _selectedImagePath == null
                                  ? pkgCoverButton(
                                      context,
                                      () async {
                                        bool? temp =
                                            await checkForPermissions(context);
                                        if (temp == true) {
                                          ImagePicker()
                                              .pickImage(
                                                  source: ImageSource.gallery)
                                              .then((value) {
                                            setState(() {
                                              _selectedImagePath = value!.path;
                                            });
                                          });
                                        }
                                      },
                                    )
                                  : GestureDetector(
                                      onTap: () async {
                                        bool? temp =
                                            await checkForPermissions(context);
                                        if (temp == true) {
                                          ImagePicker()
                                              .pickImage(
                                                  source: ImageSource.gallery)
                                              .then((value) {
                                            setState(() {
                                              _selectedImagePath = value!.path;
                                            });
                                          });
                                        }
                                      },
                                      child: Stack(children: [
                                        Container(
                                          height: AlignmentConstants
                                              .packageImageHeight,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                AlignmentConstants
                                                    .borderRadius),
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
                                                color: ColorConsts.kCardsColor
                                                    .withOpacity(0.7),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AlignmentConstants
                                                            .borderRadius),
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
                                  color: ColorConsts.kCardsColor,
                                  borderRadius: BorderRadius.circular(
                                      AlignmentConstants.borderRadius),
                                ),
                                child: Center(
                                    child: FutureBuilder(
                                  future: _catagories,
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.only(
                                            right: AlignmentConstants
                                                    .paddingInsideCards -
                                                5,
                                            left: AlignmentConstants
                                                .paddingInsideCards),
                                        child: DropdownButtonFormField(
                                          isExpanded: true,
                                          dropdownColor:
                                              ColorConsts.kCardsColor,
                                          value: _selectedCategory,
                                          menuMaxHeight: 300,
                                          alignment: Alignment.centerLeft,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                          ),
                                          iconSize: 30,
                                          iconEnabledColor:
                                              ColorConsts.kBodyTextColor,
                                          hint: const Text(
                                            'Select Category',
                                            style: TextStyle(
                                              fontSize: 15,
                                              color: ColorConsts.kBodyTextColor,
                                              fontWeight: FontWeight.w600,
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
                                                        fontSize: 15,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600,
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
                                            color: ColorConsts.kCardsColor,
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(AlignmentConstants
                                                  .borderRadius),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                )),
                              ),
                              const SizedBox(height: 20),
                              SettingsReusedWidgets.inputFeildCommon(
                                  hintText: 'Title',
                                  controller: _titleController,
                                  maxLength: 100,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  validator: Validators.titleValidation),

                              // const SizedBox(height: 20),
                              // SettingsReusedWidgets.inputFeildCommon(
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
                              SettingsReusedWidgets.inputFeildCommon(
                                  hintText:
                                      'Add a short description of your package here.',
                                  controller: _descriptionController,
                                  inputType: TextInputType.text,
                                  obscureText: false,
                                  maxLines: 5,
                                  maxLength: 500,
                                  validator: Validators.descriptionValidation),
                              const SizedBox(height: 20),
                              //price Feild with trailing icon
                              Consumer<PackageProvider>(
                                builder: (context, value, child) {
                                  return priceFeildPkg(
                                      hintText: 'Price per hour',
                                      controller: _priceController,
                                      inputType: TextInputType.number,
                                      obscureText: false,
                                      currency: value.currentCurrency,
                                      context: context,
                                      validator: Validators.priceValidation);
                                },
                              ),
                              const SizedBox(height: 20),
                              //A feild to search for a location
                              //hide the feild is locationids is not empty
                              _locationIds.isEmpty
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 20),
                                      child: SettingsReusedWidgets
                                          .inputFeildCommon(
                                              hintText: 'Location',
                                              controller: _locationController,
                                              inputType: TextInputType.text,
                                              obscureText: false,
                                              enabled: _locationLoading
                                                  ? false
                                                  : true,
                                              onChanged: (value) {
                                                setState(() {
                                                  predictions = places
                                                      .findAutocompletePredictions(
                                                    value,
                                                  );
                                                });
                                              },
                                              validator: Validators
                                                  .locationValidation),
                                    )
                                  : const SizedBox(),

                              //show pridicted locations in overlay
                              FutureBuilder(
                                future: predictions,
                                builder: (context, snapshot) {
                                  if (snapshot.hasError) {
                                    return const SizedBox();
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
                                              snapshot.data!.predictions[index]
                                                  .fullText,
                                              style: const TextStyle(
                                                color: ColorConsts
                                                    .kHeadingsAndLogosColor,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: kFontFamily,
                                              )),
                                          onTap: () {
                                            //show loading
                                            EasyLoading.show(
                                                status: 'Adding location');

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
                                              address: snapshot.data!
                                                  .predictions[index].fullText,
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
                                              EasyLoading.dismiss();

                                              setState(() {
                                                isError = false;
                                                error =
                                                    'Location added successfully';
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
                                        backgroundColor:
                                            ColorConsts.kBackgroundColor,
                                        shape: RoundedRectangleBorder(
                                          side: const BorderSide(
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor),
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                        ),
                                        label: Text(
                                          '${e.address}',
                                          style: const TextStyle(
                                              color: ColorConsts
                                                  .kHeadingsAndLogosColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        deleteIcon: const Icon(
                                          Icons.cancel_outlined,
                                          size: 16,
                                          color: ColorConsts
                                              .kHeadingsAndLogosColor,
                                        ),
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
                              const SizedBox(height: 30),
                              //button to  submit the form
                              buttonCustom(
                                  title: 'Submit',
                                  onPressed: () async {
                                    if (_formKey.currentState!.validate()) {
                                      if (_locationIds.isEmpty) {
                                        EasyLoading.showError(
                                            'Please add a location');
                                        return;
                                      }
                                      //if there is no cover image
                                      if (_selectedImagePath == null) {
                                        EasyLoading.showError(
                                            'Please select a cover image');
                                        return;
                                      }
                                      _durationController.text.isEmpty
                                          ? _durationController.text = '60'
                                          : _durationController.text;
                                      CreateBookingItem bookingItem =
                                          CreateBookingItem(
                                        name: _titleController.text,
                                        description:
                                            _descriptionController.text,
                                        locations: _locationIds,
                                        time:
                                            int.parse(_durationController.text),
                                        catagoryId: _selectedCategory.id,
                                        coverImage: _selectedImagePath,
                                        price: _priceController.text,
                                        photos: _photoController.text,
                                      );
                                      EasyLoading.show(
                                          status: 'Creating package');
                                      Provider.of<PackageProvider>(context,
                                              listen: false)
                                          .createBookingItem(bookingItem)
                                          .then((value) {
                                        EasyLoading.dismiss();
                                        if (value == 201) {
                                          EasyLoading.showSuccess(
                                              'Package created successfully');
                                          Navigator.of(context).pop();
                                        }
                                        if (value == 400) {
                                          setState(() {});
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content:
                                                  Text('Something went wrong'),
                                            ),
                                          );
                                        }
                                        if (value == 403) {
                                          setState(() {});
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text('Unauthorized'),
                                            ),
                                          );
                                        }
                                        if (value == 500) {
                                          setState(() {});
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text('Server error'),
                                            ),
                                          );
                                        }
                                        //too many requests
                                        if (value == 429) {
                                          setState(() {});
                                          EasyLoading.showError(
                                              'You Exceeded the limit of 4 packages on your account');
                                        }
                                      });
                                    }
                                  })
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: AlignmentConstants.bottomPadding,
                        )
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
