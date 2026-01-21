import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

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
  Map<DateTime, List<dynamic>> _events = {}; // Cache for dots

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // Helper to strip time from date for accurate comparison
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Schedule", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('assignments')
            .where('userId', isEqualTo: widget.user.uid)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          // 1. PROCESS DATA FOR DOTS
          _events = {};
          var docs = snapshot.data!.docs;

          for (var doc in docs) {
            var data = doc.data() as Map<String, dynamic>;
            if (data.containsKey('deadline') && data['deadline'] != null) {
              DateTime date = (data['deadline'] as Timestamp).toDate();
              DateTime normalizedDate = _normalizeDate(date);

              if (_events[normalizedDate] == null) _events[normalizedDate] = [];
              _events[normalizedDate]!.add(data);
            }
          }

          // 2. FILTER TASKS FOR SELECTED DAY
          List<DocumentSnapshot> selectedDayTasks = docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            if (!data.containsKey('deadline') || data['deadline'] == null) return false;

            DateTime taskDate = (data['deadline'] as Timestamp).toDate();
            return isSameDay(taskDate, _selectedDay);
          }).toList();

          return Column(
            children: [
              // CALENDAR WIDGET
              TableCalendar(
                firstDay: DateTime.utc(2020, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

                // Load dots
                eventLoader: (day) {
                  return _events[_normalizeDate(day)] ?? [];
                },

                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) setState(() => _calendarFormat = format);
                },

                // Styling
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(color: Colors.deepPurple.withOpacity(0.5), shape: BoxShape.circle),
                  selectedDecoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
                  markerDecoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                ),
              ),

              Divider(),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                    "Tasks for ${_selectedDay!.day}/${_selectedDay!.month}",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                ),
              ),

              // TASK LIST FOR SELECTED DAY
              Expanded(
                child: selectedDayTasks.isEmpty
                    ? Center(child: Text("No deadlines on this day!", style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                  itemCount: selectedDayTasks.length,
                  itemBuilder: (context, index) {
                    var data = selectedDayTasks[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Icon(Icons.assignment, color: Colors.deepPurple),
                        title: Text(data['title']),
                        subtitle: Text(data['subject']),
                        trailing: data['isDone']
                            ? Icon(Icons.check_circle, color: Colors.green)
                            : Icon(Icons.circle_outlined, color: Colors.grey),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}