import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatsPage extends StatefulWidget {
  final User user;

  StatsPage({required this.user});

  @override
  State<StatefulWidget> createState() => StatsPageState();
}

class StatsPageState extends State<StatsPage> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text("My Progress"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      // <--- FIXED: Scrollable body prevents "Bottom Overflow" errors
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('assignments')
              .where('userId', isEqualTo: widget.user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return Container(height: 300, child: Center(child: CircularProgressIndicator()));

            var docs = snapshot.data!.docs;
            int total = docs.length;
            int done = docs.where((doc) => doc['isDone'] == true).length;
            int pending = total - done;

            // Calculate Percentages
            double completionRate = total == 0 ? 0 : (done / total) * 100;

            // Calculate Priorities
            int high = docs.where((doc) => doc['priority'] == 'High').length;
            int medium = docs.where((doc) => doc['priority'] == 'Medium').length;
            int low = docs.where((doc) => doc['priority'] == 'Low').length;

            if (total == 0) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 100.0),
                  child: Column(
                    children: [
                      Icon(Icons.bar_chart, size: 80, color: Colors.grey[300]),
                      SizedBox(height: 20),
                      Text("No data yet. Start working!", style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Overview", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 15),

                  // 1. TOP CARDS ROW
                  Row(
                    children: [
                      _buildStatCard(
                          title: "Total Tasks",
                          value: "$total",
                          icon: Icons.assignment,
                          color: Colors.blueAccent,
                          isDarkMode: isDarkMode
                      ),
                      SizedBox(width: 15),
                      _buildStatCard(
                          title: "Success Rate",
                          value: "${completionRate.toStringAsFixed(0)}%",
                          icon: Icons.emoji_events,
                          color: Colors.orangeAccent,
                          isDarkMode: isDarkMode
                      ),
                    ],
                  ),

                  SizedBox(height: 30),
                  Text("Completion Status", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),

                  // 2. PIE CHART SECTION
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                        color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
                        ]
                    ),
                    padding: EdgeInsets.all(20),
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                touchedIndex = -1;
                                return;
                              }
                              touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            color: Colors.orange,
                            value: pending.toDouble(),
                            title: '${(pending/total*100).toStringAsFixed(0)}%',
                            radius: touchedIndex == 0 ? 60 : 50,
                            titleStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                            badgeWidget: _badge(Icons.pending_actions),
                            badgePositionPercentageOffset: .98,
                          ),
                          PieChartSectionData(
                            color: Colors.deepPurple,
                            value: done.toDouble(),
                            title: '${(done/total*100).toStringAsFixed(0)}%',
                            radius: touchedIndex == 1 ? 60 : 50,
                            titleStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                            badgeWidget: _badge(Icons.check_circle),
                            badgePositionPercentageOffset: .98,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // LEGEND
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildIndicator(Colors.deepPurple, "Completed", isDarkMode),
                      SizedBox(width: 20),
                      _buildIndicator(Colors.orange, "Pending", isDarkMode),
                    ],
                  ),

                  SizedBox(height: 30),
                  Text("Workload by Priority", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 15),

                  // 3. PRIORITY BREAKDOWN ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildPriorityColumn("High", high, Colors.red),
                      _buildPriorityColumn("Medium", medium, Colors.orange),
                      _buildPriorityColumn("Low", low, Colors.green),
                    ],
                  ),

                  SizedBox(height: 50), // Bottom padding for scroll
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _badge(IconData icon) {
    return Container(
      width: 24, height: 24,
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(icon, size: 16, color: Colors.black),
    );
  }

  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color, required bool isDarkMode}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: color),
            SizedBox(height: 10),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black87)),
            Text(title, style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(Color color, String text, bool isDarkMode) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        SizedBox(width: 6),
        Text(text, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87)),
      ],
    );
  }

  Widget _buildPriorityColumn(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2)
          ),
          child: Center(child: Text("$count", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color))),
        ),
        SizedBox(height: 8),
        Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
    );
  }
}