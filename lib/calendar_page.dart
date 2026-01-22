import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalendarPage extends StatefulWidget {
  final User user;

  CalendarPage({required this.user});

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<dynamic>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _fetchAssignments();
  }

  void _fetchAssignments() {
    FirebaseFirestore.instance
        .collection('assignments')
        .where('userId', isEqualTo: widget.user.uid)
        .snapshots()
        .listen((snapshot) {
      Map<DateTime, List<dynamic>> newEvents = {};
      for (var doc in snapshot.docs) {
        var data = doc.data();
        if (data['deadline'] != null) {
          DateTime date = (data['deadline'] as Timestamp).toDate();
          DateTime dayKey = DateTime(date.year, date.month, date.day);
          if (newEvents[dayKey] == null) newEvents[dayKey] = [];
          newEvents[dayKey]!.add(data);
        }
      }
      if (mounted) {
        setState(() {
          _events = newEvents;
        });
      }
    });
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    DateTime dayKey = DateTime(day.year, day.month, day.day);
    return _events[dayKey] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("Schedule"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      // <--- THE FIX: SingleChildScrollView wraps the Column
      body: SingleChildScrollView(
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2020, 10, 16),
              lastDay: DateTime.utc(2030, 3, 14),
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
              eventLoader: _getEventsForDay,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(color: Colors.deepPurpleAccent, shape: BoxShape.circle),
                selectedDecoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
                markerDecoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
              ),
            ),
            const SizedBox(height: 8.0),
            Divider(),
            // Display events for the selected day
            ..._getEventsForDay(_selectedDay!).map((event) => ListTile(
              leading: Icon(Icons.event_note, color: Colors.deepPurple),
              title: Text(event['title'] ?? 'No Title'),
              subtitle: Text(event['subject'] ?? 'No Subject'),
              trailing: event['isDone'] ? Icon(Icons.check_circle, color: Colors.green) : null,
            )).toList(),

            // Add extra padding at the bottom so scrolling feels good
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}