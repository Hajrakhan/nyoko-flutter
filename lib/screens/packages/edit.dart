import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/validators.dart';
import 'package:nyoko/bookings/view-bookings/models/bookings.dart';
import 'package:nyoko/models/packages.dart';
import 'package:nyoko/providers/packagesp.dart';
import 'package:nyoko/screens/widgets/button.dart';
import 'package:nyoko/screens/packages.dart';
import 'package:nyoko/screens/packages/widgets/priceFeild.dart';
import 'package:nyoko/screens/profile/widgets/edit.dart';
import 'package:nyoko/settings/widgets/reused-widgets.dart';
import 'package:nyoko/widgets/backbutton_icon.dart';
import 'package:nyoko/screens/packages/widgets/cover.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_clean_calendar/utils/extensions.dart';
import 'package:shimmer/shimmer.dart';

class EditPkgWidget extends StatefulWidget {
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
    _titleController.text =
        '${widget.pkg.bookingItem?.name}'.capitalize() ?? '';
    _priceController.text = localprice ?? '';
    _durationController.text = widget.pkg.bookingItem?.time.toString() ?? '';
    _photoController.text = widget.pkg.bookingItem?.photos ?? '';
    _descriptionController.text =
        '${widget.pkg.bookingItem?.description}'.capitalize() ?? '';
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
    return Form(
      key: _formKey,
      child: Scaffold(
        appBar: AppBar(
            leading: backButton(context, onPressed: () {
          GoRouter.of(context).pop();
        })),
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
                  margin: const EdgeInsets.symmetric(
                      horizontal: AlignmentConstants.horizontalPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _selectedImagePath == null
                          ? pkgCoverButton(
                              context,
                              () async {
                                bool? temp = await checkForPermissions(context);
                                print(temp);
                                if (temp == true) {
                                  ImagePicker()
                                      .pickImage(source: ImageSource.gallery)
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
                                bool? temp = await checkForPermissions(context);
                                if (temp == true) {
                                  ImagePicker()
                                      .pickImage(source: ImageSource.gallery)
                                      .then((value) {
                                    setState(() {
                                      _selectedImagePath = value!.path;
                                    });
                                  });
                                }
                              },
                              child: Stack(children: [
                                //math the _selectedImagePath with urlRegEx
                                urlRegex.hasMatch(_selectedImagePath)
                                    ? Container(
                                        height: AlignmentConstants
                                            .packageImageHeight,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                              _selectedImagePath,
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        height: 200,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              AlignmentConstants.borderRadius),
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
                                        borderRadius: BorderRadius.circular(
                                            AlignmentConstants.borderRadius),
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
                              _selectedCategory = snapshot.data!.firstWhere(
                                  (element) =>
                                      element.id ==
                                      (_selectedCategory == null
                                          ? widget.pkg.bookingItem?.catagoryId
                                          : _selectedCategory.id),
                                  orElse: () => snapshot.data!.first);
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.only(
                                    right:
                                        AlignmentConstants.paddingInsideCards -
                                            5,
                                    left:
                                        AlignmentConstants.paddingInsideCards),
                                child: DropdownButtonFormField(
                                  isExpanded: true,
                                  dropdownColor: ColorConsts.kCardsColor,
                                  value: _selectedCategory,
                                  menuMaxHeight: 300,
                                  alignment: Alignment.centerLeft,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                  iconSize: 30,
                                  iconEnabledColor: ColorConsts.kBodyTextColor,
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
                                                fontSize: 15,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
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
                                      Radius.circular(
                                          AlignmentConstants.borderRadius),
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
                          inputType: TextInputType.text,
                          obscureText: false,
                          validator: Validators.titleValidation),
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
                      SettingsReusedWidgets.inputFeildCommon(
                          hintText: 'Description',
                          controller: _descriptionController,
                          inputType: TextInputType.text,
                          obscureText: false,
                          maxLines: 8,
                          validator: Validators.descriptionValidation),
                      const SizedBox(height: 30),

                      buttonCustom(
                          title: 'Submit',
                          onPressed: () {
                            EasyLoading.show(
                              status: 'Updating Package...',
                            );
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
                                price: _priceController.text,
                                coverImage: _selectedImagePath,
                                photos: _photoController.text,
                              );
                              Map bookingItem;
                              bookingItem = _bookingItemToBeUpdated.toMap();

                              if (_bookingItemToBeUpdated.coverImage!
                                  .startsWith('http')) {
                                bookingItem.removeWhere(
                                    (key, value) => key == 'cover_image');
                              }

                              Provider.of<PackageProvider>(context,
                                      listen: false)
                                  .updateBookingItem(bookingItem)
                                  .then((value) {
                                EasyLoading.dismiss();

                                if (value == 200) {
                                  Provider.of<PackageProvider>(context,
                                          listen: false)
                                      .getPackages()
                                      .then((value) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    GoRouter.of(context)
                                        .go('/${AppRoutes.packagesScreen}');
                                  });
                                }
                                if (value == 400) {
                                  EasyLoading.dismiss();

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
                          }),
                      const SizedBox(
                        height: AlignmentConstants.bottomPadding,
                      )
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
