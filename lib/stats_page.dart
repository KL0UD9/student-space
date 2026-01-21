import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatsPage extends StatelessWidget {
  final User user;

  StatsPage({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Progress", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('assignments')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;
          if (docs.isEmpty) return Center(child: Text("No data yet!"));

          // 1. CALCULATE THE NUMBERS
          int total = docs.length;
          int done = docs.where((doc) => doc['isDone'] == true).length;
          int pending = total - done;

          // Avoid division by zero
          double donePercent = (total == 0) ? 0 : (done / total) * 100;
          double pendingPercent = (total == 0) ? 0 : (pending / total) * 100;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Text("Task Completion", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 30),

                // 2. THE PIE CHART
                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: [
                        // Slice 1: DONE (Green)
                        PieChartSectionData(
                          color: Colors.green,
                          value: done.toDouble(),
                          title: '${donePercent.toStringAsFixed(0)}%',
                          radius: 60,
                          titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        // Slice 2: PENDING (Orange)
                        PieChartSectionData(
                          color: Colors.orange,
                          value: pending.toDouble(),
                          title: '${pendingPercent.toStringAsFixed(0)}%',
                          radius: 60,
                          titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // 3. LEGEND (Explanation)
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildLegendItem(Colors.green, "Completed", "$done tasks"),
                        Divider(),
                        _buildLegendItem(Colors.orange, "Pending", "$pending tasks"),
                        Divider(),
                        _buildLegendItem(Colors.blue, "Total Missions", "$total tasks"),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 16, height: 16, color: color),
            SizedBox(width: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Text(value, style: TextStyle(fontSize: 16)),
      ],
    );
  }
}