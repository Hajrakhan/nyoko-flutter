import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

// make a widget for the time range picker like a calendar day range picker
// takes the selected date and a list for busy hours
// returns the start date time and end date time according to the selected time range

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
  DateTime _startTime = DateTime.now();
  DateTime _endTime = DateTime.now();

  void _updateDateRange() {
    widget.onDateRangeSelected(_startTime, _endTime);
  }

  @override
  Widget build(BuildContext context) {
    // make a grid of hours with am/pm for the selected date and if the hour is busy make it disabled else they can be range selected
    return Container(
      child: GridView.count(
        crossAxisCount: 3,
        children: List.generate(24, (index) {
          var hours = widget.busyHours
              .where((element) =>
                  element.hour == index &&
                  element.day == widget.selectedDate.day &&
                  element.month == widget.selectedDate.month &&
                  element.year == widget.selectedDate.year)
              .toList();
          return Container(
            padding: EdgeInsets.symmetric(vertical: 20),
            margin: EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: hours.length > 0
                  ? null
                  : () {
                      if (_startTime == _endTime ||
                          index < _startTime.hour ||
                          index == _startTime.hour) {
                        setState(() {
                          _startTime = DateTime(
                              widget.selectedDate.year,
                              widget.selectedDate.month,
                              widget.selectedDate.day,
                              index);
                          _endTime = DateTime(
                              widget.selectedDate.year,
                              widget.selectedDate.month,
                              widget.selectedDate.day,
                              index + 1);
                        });
                        _updateDateRange();
                      } else if (index >= _endTime.hour) {
                        setState(() {
                          _endTime = DateTime(
                              widget.selectedDate.year,
                              widget.selectedDate.month,
                              widget.selectedDate.day,
                              index + 1);
                        });
                        _updateDateRange();
                      } else {
                        setState(() {
                          _startTime = DateTime(
                              widget.selectedDate.year,
                              widget.selectedDate.month,
                              widget.selectedDate.day,
                              index);
                        });
                        _updateDateRange();
                      }
                    },
              child: Text(
                index > 12 ? '${index - 12} PM' : '$index AM',
                style: TextStyle(
                    color: hours.length > 0
                        ? Colors.white
                        : (_startTime.hour <= index && _endTime.hour > index)
                            ? Colors.white
                            : Colors.black),
              ),
              style: ButtonStyle(
                  padding:
                      MaterialStateProperty.all<EdgeInsets>(EdgeInsets.all(0)),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          side: BorderSide.none)),
                  backgroundColor:
                      MaterialStateProperty.all<Color>(hours.length > 0
                          ? Colors.grey
                          : (_startTime.hour <= index && _endTime.hour > index)
                              ? kAccentColor
                              : Colors.white)),
            ),
          );
        }),
      ),
    );
  }
}
