import 'dart:async';
import 'package:flutter/material.dart';

class FocusPage extends StatefulWidget {
  final String taskTitle;

  FocusPage({required this.taskTitle});

  @override
  _FocusPageState createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  // Default: 25 minutes (Pomodoro)
  static const int _defaultTime = 25 * 60;
  int _secondsRemaining = _defaultTime;
  Timer? _timer;
  bool _isRunning = false;

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(Duration(seconds: 1), (timer) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _timer?.cancel();
            _isRunning = false;
            // Optional: Add sound or vibration here
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Focus Session Complete! Great job!"))
            );
          }
        });
      });
    }
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = _defaultTime;
      _isRunning = false;
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = _secondsRemaining / _defaultTime;

    return Scaffold(
      backgroundColor: Color(0xFF1E1E1E), // Dark Focus Mode
      appBar: AppBar(
        title: Text("Focus Mode"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Focusing on:",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          SizedBox(height: 10),
          Text(
            widget.taskTitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 50),

          // CIRCULAR TIMER
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 250,
                height: 250,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 15,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      progress > 0.2 ? Colors.deepPurpleAccent : Colors.redAccent
                  ),
                ),
              ),
              Text(
                _formatTime(_secondsRemaining),
                style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.white
                ),
              ),
            ],
          ),
          SizedBox(height: 50),

          // CONTROLS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FloatingActionButton(
                heroTag: "btn1",
                backgroundColor: _isRunning ? Colors.orange : Colors.green,
                onPressed: _toggleTimer,
                child: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
              ),
              SizedBox(width: 20),
              FloatingActionButton(
                heroTag: "btn2",
                backgroundColor: Colors.blue,
                onPressed: _resetTimer,
                child: Icon(Icons.refresh),
              ),
            ],
          ),
        ],
      ),
    );
  }
}