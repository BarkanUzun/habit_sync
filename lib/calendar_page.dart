import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'models/habit.dart';

class CalendarPage extends StatefulWidget {
  final List<Habit> habits;

  const CalendarPage({super.key, required this.habits});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.habits.where((h) => h.completedToday).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Habit Calendar')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Completed today: $completedCount / ${widget.habits.length}',
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }
}
