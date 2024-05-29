import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';

class TimeRangePickCustom extends StatefulWidget {
  final DateTime selectedDate;
  final List<DateTime> busyHours;
  final void Function(DateTime, DateTime) onDateRangeSelected;

  const TimeRangePickCustom({
    Key? key,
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
    return Dialog(
      backgroundColor: ColorConsts.kCardsColor,
      insetPadding: const EdgeInsets.all(16),
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: 1,
          itemBuilder: (context, index) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Select Time',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: _buildChips(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ButtonStyle(
                          backgroundColor: MaterialStateProperty.all(
                            Colors.black,
                          ),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                      TextButton(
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
                          backgroundColor: MaterialStateProperty.all(
                            ColorConsts.kHeadingsAndLogosColor,
                          ),
                        ),
                        child: const Text('Done',
                            style: TextStyle(color: Colors.black)),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChip(DateTime time) {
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
    return ElevatedButton(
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
        backgroundColor: MaterialStateProperty.all(color),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.12,
        padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
        child: Text(
          label,
          style: const TextStyle(color: ColorConsts.kBodyTextColor),
        ),
      ),
    );
  }
}
