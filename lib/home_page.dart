import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'stats_page.dart';
import 'calendar_page.dart';
import 'main.dart';

class HomePage extends StatefulWidget {
  final User user;

  HomePage({required this.user});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // <--- NEW: SORTING VARIABLE
  String _currentSort = 'Date (Newest)';

  String _selectedPriority = 'Medium';
  DateTime? _selectedDeadline;

  int _selectedColor = 0xFF673AB7; // Default Deep Purple

  final List<Color> _myColors = [
    Color(0xFF673AB7), // Deep Purple
    Color(0xFFE91E63), // Pink
    Color(0xFFFF9800), // Orange
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFFF44336), // Red
  ];

  bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  // <--- NEW: Helper to convert Priority to a number for sorting
  int _getPriorityValue(String priority) {
    if (priority == 'High') return 3;
    if (priority == 'Medium') return 2;
    return 1;
  }

  Future<void> _pickDate(BuildContext context, StateSetter setDialogState) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: isDarkMode(context) ? ThemeData.dark() : ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: Colors.deepPurple),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setDialogState(() {
        _selectedDeadline = picked;
      });
    }
  }

  void _addAssignment(BuildContext context) {
    _selectedPriority = 'Medium';
    _selectedDeadline = null;
    _selectedColor = 0xFF673AB7;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDarkMode(context) ? Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("New Mission", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: _subjectController,
                      decoration: InputDecoration(
                        labelText: "Subject",
                        prefixIcon: Icon(Icons.class_),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      )
                  ),
                  SizedBox(height: 10),
                  TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: "Task Description",
                        prefixIcon: Icon(Icons.assignment),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      )
                  ),
                  SizedBox(height: 10),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedPriority,
                        isExpanded: true,
                        dropdownColor: isDarkMode(context) ? Color(0xFF2C2C2C) : Colors.white,
                        items: ['High', 'Medium', 'Low'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Row(
                              children: [
                                Icon(Icons.flag,
                                    color: value == 'High' ? Colors.red : (value == 'Medium' ? Colors.orange : Colors.green),
                                    size: 20
                                ),
                                SizedBox(width: 10),
                                Text(value),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setDialogState(() {
                            _selectedPriority = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 15),

                  Text("Task Color", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: _myColors.map((color) {
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            _selectedColor = color.value;
                          });
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: _selectedColor == color.value ? Colors.black : Colors.transparent,
                                  width: 3
                              ),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
                          ),
                          child: _selectedColor == color.value
                              ? Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 15),

                  InkWell(
                    onTap: () => _pickDate(context, setDialogState),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.deepPurple),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.deepPurple.withOpacity(0.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_today, color: Colors.deepPurple, size: 20),
                          SizedBox(width: 10),
                          Text(
                            _selectedDeadline == null
                                ? "Set Deadline (Optional)"
                                : "Due: ${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}",
                            style: TextStyle(
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.bold
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(_selectedColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (_titleController.text.isNotEmpty) {
                      FirebaseFirestore.instance.collection('assignments').add({
                        'userId': widget.user.uid,
                        'subject': _subjectController.text,
                        'title': _titleController.text,
                        'priority': _selectedPriority,
                        'deadline': _selectedDeadline,
                        'color': _selectedColor,
                        'isDone': false,
                        'timestamp': FieldValue.serverTimestamp(),
                      });
                      _subjectController.clear();
                      _titleController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: Text("Create", style: TextStyle(color: Colors.white)),
                )
              ],
            );
          }
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    if (priority == 'High') return Colors.red;
    if (priority == 'Medium') return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    Color textColor = isDarkMode(context) ? Colors.white : Colors.black87;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple, Colors.indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: _isSearching
            ? TextField(
          controller: _searchController,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Search tasks...",
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.toLowerCase();
            });
          },
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Student Space", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),
            Text("Keep up the good work!", style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = "";
                  _searchController.clear();
                }
              });
            },
          ),

          // <--- NEW: SORT BUTTON
          PopupMenuButton<String>(
            icon: Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _currentSort = value;
              });
            },
            itemBuilder: (BuildContext context) {
              return [
                'Date (Newest)',
                'Date (Oldest)',
                'Priority (High to Low)',
                'A-Z',
              ].map((String choice) {
                return PopupMenuItem<String>(
                  value: choice,
                  child: Row(
                    children: [
                      Icon(Icons.check,
                          color: _currentSort == choice ? Colors.deepPurple : Colors.transparent,
                          size: 18),
                      SizedBox(width: 8),
                      Text(choice),
                    ],
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              accountName: Text("Sunchung Hay", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
              accountEmail: Text("ID: 12345", style: TextStyle(color: Colors.white70)),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text("SH", style: TextStyle(fontSize: 24, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
              ),
            ),

            ListTile(
              leading: Icon(Icons.pie_chart, color: Colors.deepPurple),
              title: Text("Statistics"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => StatsPage(user: widget.user)));
              },
            ),

            ListTile(
              leading: Icon(Icons.calendar_month, color: Colors.deepPurple),
              title: Text("Calendar"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => CalendarPage(user: widget.user)));
              },
            ),

            Divider(),

            ListTile(
              leading: Icon(Icons.dark_mode, color: Colors.deepPurple),
              title: Text("Dark Mode"),
              trailing: Switch(
                value: themeNotifier.value == ThemeMode.dark,
                activeColor: Colors.deepPurple,
                onChanged: (value) {
                  themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                },
              ),
            ),

            Divider(),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () => FirebaseAuth.instance.signOut(),
            ),
          ],
        ),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('assignments')
            .where('userId', isEqualTo: widget.user.uid)
        // Note: We only order by timestamp here as a baseline
        // The real complex sorting happens in the CLIENT code below
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          if (snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 80, color: Colors.grey[300]),
                  SizedBox(height: 10),
                  Text("No assignments yet!", style: TextStyle(color: Colors.grey, fontSize: 18)),
                  Text("Tap + to add one", style: TextStyle(color: Colors.grey[400])),
                ],
              ),
            );
          }

          // 1. FILTER (Search)
          var docs = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            String title = data['title'].toString().toLowerCase();
            String subject = data['subject'].toString().toLowerCase();
            return title.contains(_searchQuery) || subject.contains(_searchQuery);
          }).toList();

          // <--- NEW: 2. SORTING LOGIC
          docs.sort((a, b) {
            var dataA = a.data() as Map<String, dynamic>;
            var dataB = b.data() as Map<String, dynamic>;

            if (_currentSort == 'A-Z') {
              return dataA['title'].toString().toLowerCase().compareTo(dataB['title'].toString().toLowerCase());
            }
            else if (_currentSort == 'Priority (High to Low)') {
              // Get priority values (High=3, Med=2, Low=1)
              int pA = _getPriorityValue(dataA['priority'] ?? 'Medium');
              int pB = _getPriorityValue(dataB['priority'] ?? 'Medium');
              return pB.compareTo(pA); // Descending (3 before 1)
            }
            else if (_currentSort == 'Date (Oldest)') {
              Timestamp tA = dataA['timestamp'] ?? Timestamp.now();
              Timestamp tB = dataB['timestamp'] ?? Timestamp.now();
              return tA.compareTo(tB);
            }
            else {
              // Default: Date (Newest)
              Timestamp tA = dataA['timestamp'] ?? Timestamp.now();
              Timestamp tB = dataB['timestamp'] ?? Timestamp.now();
              return tB.compareTo(tA);
            }
          });
          // <--- END SORTING

          if (docs.isEmpty) {
            return Center(child: Text("No tasks found matching '$_searchQuery'"));
          }

          return ListView(
            padding: EdgeInsets.all(16),
            children: docs.map((doc) {
              var data = doc.data() as Map<String, dynamic>;
              bool isDone = data['isDone'];
              String priority = data.containsKey('priority') ? data['priority'] : 'Medium';

              Color taskColor = data.containsKey('color')
                  ? Color(data['color'])
                  : Colors.deepPurple;

              DateTime? deadline;
              if (data.containsKey('deadline') && data['deadline'] != null) {
                deadline = (data['deadline'] as Timestamp).toDate();
              }

              return Card(
                elevation: 4,
                margin: EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: LinearGradient(
                          stops: [0.03, 0.03],
                          colors: [taskColor, isDarkMode(context) ? Color(0xFF2C2C2C) : Colors.white]
                      )
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                    child: ListTile(
                      leading: Transform.scale(
                        scale: 1.2,
                        child: Checkbox(
                          activeColor: taskColor,
                          shape: CircleBorder(),
                          side: BorderSide(color: isDarkMode(context) ? Colors.white70 : Colors.black54),
                          value: isDone,
                          onChanged: (val) {
                            doc.reference.update({'isDone': val});
                          },
                        ),
                      ),
                      title: Text(
                        data['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                          color: isDone ? Colors.grey : textColor,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          Wrap(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isDone ? Colors.grey[200] : taskColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  data['subject'].toString().toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isDone ? Colors.grey : taskColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                    color: isDone ? Colors.grey[200] : _getPriorityColor(priority).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                        color: isDone ? Colors.transparent : _getPriorityColor(priority).withOpacity(0.5)
                                    )
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.flag, size: 10, color: isDone ? Colors.grey : _getPriorityColor(priority)),
                                    SizedBox(width: 4),
                                    Text(
                                      priority.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isDone ? Colors.grey : _getPriorityColor(priority),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (deadline != null && !isDone)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.red.withOpacity(0.3))
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.access_time, size: 10, color: Colors.red),
                                      SizedBox(width: 4),
                                      Text(
                                        "${deadline.day}/${deadline.month}",
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.grey),
                        onPressed: () => doc.reference.delete(),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addAssignment(context),
        label: Text("New Task", style: TextStyle(color: Colors.white)),
        icon: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}