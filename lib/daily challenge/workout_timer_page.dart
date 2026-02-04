import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/workout.dart';

class WorkoutTimerPage extends StatefulWidget {
  final Workout workout;
  const WorkoutTimerPage({super.key, required this.workout});

  @override
  State<WorkoutTimerPage> createState() => _WorkoutTimerPageState();
}

class _WorkoutTimerPageState extends State<WorkoutTimerPage> {
  // --- SIMPLE VARIABLES ---
  late int totalSeconds;
  late int remainingSeconds;
  Timer? timer;
  bool isRunning = false;
  bool isPaused = false;

  @override
  void initState() {
    super.initState();
    // Viva Tip: We turn minutes into seconds here when the page opens
    totalSeconds = widget.workout.duration * 60;
    remainingSeconds = totalSeconds;
  }

  // --- THE CLOCK LOGIC ---
  void startOrPauseTimer() {
    if (isRunning == false) {
      setState(() {
        isRunning = true;
        isPaused = false;
      });

      // Viva Tip: Timer.periodic runs every 1 second
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (remainingSeconds <= 0) {
          t.cancel();
          setState(() {
            isRunning = false;
          });
          saveProgress();
        } else {
          setState(() {
            remainingSeconds = remainingSeconds - 1;
          });
        }
      });
    } else {
      timer?.cancel();
      setState(() {
        isRunning = false;
        isPaused = true;
      });
    }
  }

  // --- RESET LOGIC ---
  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
      isPaused = false;
    });
  }

  // --- SAVE TO DATABASE ---
  Future<void> saveProgress() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      await Supabase.instance.client.from('daily_progress').insert({
        'user_id': user.id,
        'calories': widget.workout.calories,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Workout Completed 🎉")));
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel(); // Viva Tip: Always cancel timers to save phone battery
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Our theme color used across the app
    const Color yellowTheme = Color(0xFFF5C518);

    return Scaffold(
      backgroundColor: const Color(0xFF1E2328),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2328),
        elevation: 0,
        // BACK BUTTON COLOR
        iconTheme: const IconThemeData(color: yellowTheme),
        // TITLE COLOR
        title: Text(
          widget.workout.title,
          style: const TextStyle(
            color: yellowTheme,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),

            // 1. THE CIRCLE PROGRESS
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 220,
                  width: 220,
                  child: CircularProgressIndicator(
                    // Viva Tip: This calculates the percentage for the circle
                    value: 1 - (remainingSeconds / totalSeconds),
                    strokeWidth: 12,
                    backgroundColor: Colors.white12,
                    color: yellowTheme,
                  ),
                ),
                Text(
                  "${(remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(remainingSeconds % 60).toString().padLeft(2, '0')}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // 2. THE STATS ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text(
                      "Level",
                      style: TextStyle(color: Colors.white54),
                    ),
                    Text(
                      widget.workout.level,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                      "Calories",
                      style: TextStyle(color: Colors.white54),
                    ),
                    Text(
                      "${widget.workout.calories} kcal",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 50),

            // 3. THE BUTTONS
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: yellowTheme,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: startOrPauseTimer,
                      child: Text(
                        isRunning ? "PAUSE" : (isPaused ? "RESUME" : "START"),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                IconButton(
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: resetTimer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
