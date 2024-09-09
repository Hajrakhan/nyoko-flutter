import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/consts/web-styles.dart';
import 'package:nyoko/Utils/reused-widgets/button.dart';

class TimeRangePickCustom extends StatefulWidget {
  final DateTime selectedDate;
  final List<DateTime> busyHours;
  final bool isWeb;
  final void Function(DateTime, DateTime) onDateRangeSelected;

  const TimeRangePickCustom({
    Key? key,
    required this.isWeb,
    required this.selectedDate,
    required this.busyHours,
    required this.onDateRangeSelected,
  }) : super(key: key);

  @override
  _TimeRangePickCustomState createState() => _TimeRangePickCustomState();
}

class _TimeRangePickCustomState extends State<TimeRangePickCustom> {
  DateTime? _start;
  DateTime? _end;
  bool _isInRange(DateTime time) {
    if (_start == null || _end == null) {
      return true;
    }
    return time.isBefore(_start!) || time.isAfter(_end!);
  }

  List<Widget> _buildChips() {
    // Create a list of all possible times in the day, starting at the top of the hour.
    final now = DateTime.now();
    var start = widget.selectedDate;
    //if the selected date is today, start from the next hour
    if (start.day == now.day) {
      start = start.add(const Duration(hours: 1));
    } else {
      //if the selected date is not today, start from 12am to 11pm
      //reset the time to 12 am
      start = DateTime(start.year, start.month, start.day, 00, 00);
    }
    //only show the chips to the midnight of the selected date
    final end = DateTime(start.year, start.month, start.day, 23, 59);

    final allTimes = List.generate(end.difference(start).inHours + 1,
        (index) => start.add(Duration(hours: index)));

    // Filter out busy times and times in the past.
    final times = allTimes.where((time) => time.isAfter(now));

    // Build a list of chips.
    final chips = times.map<Widget>(_buildChip).toList();

    return chips;
  }

  bool _isBusy(DateTime time) {
    for (var bt in widget.busyHours) {
      if (bt.hour == time.hour) {
        return true;
      }
    }
    return false;
  }

  bool _isJumpingOveraBusyHour(DateTime start, DateTime end) {
    if (start.hour > end.hour) {
      var temp = start;
      start = end;
      end = temp;
      //clear temp
    }
    for (var bt in widget.busyHours) {
      if (bt.hour > start.hour && bt.hour < end.hour) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _start = null;
    _end = null;
  }

  @override
  Widget build(BuildContext context) {
    double width = widget.isWeb
        ? MediaQuery.of(context).size.width * 0.33
        : MediaQuery.of(context).size.width * 0.9;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      // backgroundColor: ColorConsts.kCardsColor,
      insetPadding: const EdgeInsets.all(16),
      shadowColor: Colors.transparent,
      shape: widget.isWeb
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
      child: Container(
        color: ColorConsts.kCardsColor,
        padding: widget.isWeb
            ? const EdgeInsets.all(30)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        width: width,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: 1,
          itemBuilder: (context, index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Time',
                    style:
                        WebStyles.h20Bold(color: ColorConsts.kBodyTextColor)),
                const SizedBox(
                  height: 25,
                ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: width,
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: _buildChips(),
                  ),
                ),
                const SizedBox(
                  height: 25,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ButtonStyle(
                          padding: WidgetStateProperty.all(EdgeInsets.zero),
                          shape: WidgetStateProperty.all(RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                7), // Optional: Add rounded corners
                          )),
                          backgroundColor:
                              WidgetStateProperty.all(ColorConsts.kCardsColor),
                          side: WidgetStateProperty.all(
                            const BorderSide(
                                color: ColorConsts.kBodyTextColor,
                                width: 1), // Customize color and width
                          ),
                        ),
                        child: Text('Cancel',
                            style: AppStyles.h10Bold(
                                color: ColorConsts.kBodyTextColor)),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    Container(
                      width: 110,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: _start != null && _end != null
                            ? () {
                                //if tim.hour is less than _start.hour, swap them
                                if (_start!.hour > _end!.hour) {
                                  var temp = _start;
                                  _start = _end;
                                  _end = temp;
                                  //clear temp
                                }
                                widget.onDateRangeSelected(_start!, _end!);
                                Navigator.pop(context);
                              }
                            : null,
                        style: ButtonStyle(
                          padding: WidgetStateProperty.all(EdgeInsets.zero),
                          shape: WidgetStateProperty.all(RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                7), // Optional: Add rounded corners
                          )),
                          backgroundColor: WidgetStateProperty.all(
                              ColorConsts.kPrimaryButtonColor),
                        ),
                        child: Text('Done',
                            style: AppStyles.h10Bold(
                                color: ColorConsts.kBackgroundColor)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip(
    DateTime time,
  ) {
    final bool isSelected = _start != null &&
            _end != null &&
            time.isAfter(_start!) &&
            time.isBefore(_end!) ||
        _start == time ||
        _end == time;
    final bool isInRange = _isInRange(time);
    final String label = '${time.hour.toString().padLeft(2, '0')}:00';
    final Color color = isSelected
        ? ColorConsts.kHeadingsAndLogosColor
        : _isBusy(time)
            ? Colors.red
            : ColorConsts.kCardsColor;
    return Container(
      margin: widget.isWeb
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      decoration: BoxDecoration(
        color: ColorConsts.kBackgroundColor,
        borderRadius: BorderRadius.circular(
            AlignmentConstants.borderRadius), //border corner radius
        boxShadow: [
          BoxShadow(
            color:
                ColorConsts.kBackgroundColor.withOpacity(0.3), //color of shadow
            spreadRadius: 3,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isInRange
            ? () {
                setState(() {
                  if (_isBusy(time)) {
                    return;
                  }
                  if (_start == null) {
                    _start = time;
                    return;
                  }
                  if (_start != null) {
                    //if tim.hour is less than _start.hour, swap them

                    if (_isJumpingOveraBusyHour(_start!, time)) {
                      _start = time;
                      _end = null;
                      return;
                    }
                  }
                  if (_end == null) {
                    _end = time;
                    return;
                  }
                });
                if (_start != null && _end != null) {
                  //if tim.hour is less than _start.hour, swap them
                  if (_start!.hour > _end!.hour) {
                    var temp = _start;
                    _start = _end;
                    _end = temp;
                    //clear temp
                  }
                  widget.onDateRangeSelected(_start!, _end!);
                  Navigator.pop(context);
                }
              }
            : null,
        style: ButtonStyle(
          padding: WidgetStateProperty.all(EdgeInsets.zero),
          elevation: WidgetStateProperty.all(50),
          backgroundColor: WidgetStateProperty.all(color),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: (widget.isWeb
                  ? MediaQuery.of(context).size.width * 0.032
                  : MediaQuery.of(context).size.width * 0.07)),
          child: Text(
            label,
            style: WebStyles.h8(ColorConsts.kBodyTextColor),
          ),
        ),
      ),
    );
  }
}
