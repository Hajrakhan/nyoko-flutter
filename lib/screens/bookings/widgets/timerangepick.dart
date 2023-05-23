import 'package:flutter/material.dart';
import 'package:nyoko/consts.dart';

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
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    final allTimes = List.generate(end.difference(start).inHours,
        (index) => start.add(Duration(hours: index)));
    final times =
        allTimes.where((time) => time.isAfter(now) && !_isBusy(time)).toList();
    final chips = times.map<Widget>(_buildChip).toList();

    return chips;
  }

  bool _isBusy(DateTime time) {
    return widget.busyHours.any((busyTime) {
      final start = busyTime;
      final end = busyTime.add(const Duration(hours: 1));
      return time.isAfter(start) && time.isBefore(end);
    });
  }

  @override
  void initState() {
    super.initState();
    _start = widget.selectedDate;
    _end = null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // Wrap with SingleChildScrollView to enable scrolling
      child: Container(
        width: MediaQuery.of(context)
            .size
            .width, // Set a fixed width for the container
        child: Wrap(
          spacing: 4.0,
          runSpacing: 4.0,
          alignment: WrapAlignment.start, // Align chips to the start of the row
          children: _buildChips(),
        ),
      ),
    );
  }

  Widget _buildChip(DateTime time) {
    final isSelected = _start != null &&
            _end != null &&
            time.isAfter(_start!) &&
            time.isBefore(_end!) ||
        _start == time;
    final isInRange = _isInRange(time);
    final label = '${time.hour.toString().padLeft(2, '0')}:00';
    final color = isSelected
        ? kSecondaryColor
        : _isBusy(time)
            ? Colors.red
            : kAccentColor;
    final textColor = isSelected ? Colors.black : Colors.white;
    return ElevatedButton(
      onPressed: isInRange
          ? () {
              setState(() {
                if (_isBusy(time)) {
                  return;
                }
                if (_start == null) {
                  _start = time;
                  _end = time.add(const Duration(hours: 1));
                } else if (_end == null) {
                  if (_start!.isBefore(time)) {
                    _end = time.add(const Duration(hours: 1));
                  } else {
                    _end = _start!.add(const Duration(hours: 1));
                    _start = time;
                  }
                } else {
                  _start = time;
                  _end =
                      null; // Set _end to null if both start and end are already selected
                }
              });
              if (_start != null && _end != null) {
                widget.onDateRangeSelected(_start!, _end!);
              }
            }
          : null,
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(color),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 0.0),
        child: Text(
          label,
          style: TextStyle(color: textColor),
        ),
      ),
    );
  }
}
