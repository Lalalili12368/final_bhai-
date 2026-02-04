import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/workout.dart';
import 'workout_timer_page.dart';

class WorkoutDetailPage extends StatefulWidget {
  final Workout workout;
  const WorkoutDetailPage({super.key, required this.workout});

  @override
  State<WorkoutDetailPage> createState() => _WorkoutDetailPageState();
}

class _WorkoutDetailPageState extends State<WorkoutDetailPage> {
  late VideoPlayerController _controller;
  bool isReady = false;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.asset('assets/videos/${widget.workout.videoFile}')
          ..initialize().then((_) {
            setState(() {
              isReady = true;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The specific yellow color used across your app
    const Color yellowTheme = Color(0xFFF5C518);

    return Scaffold(
      backgroundColor: const Color(0xFF1E2328),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E2328),
        elevation: 0,
        // THIS MAKES THE BACK ARROW YELLOW
        iconTheme: const IconThemeData(color: yellowTheme),
        centerTitle: true,
        title: Text(
          widget.workout.title,
          style: const TextStyle(
            color: yellowTheme,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. THE VIDEO BOX
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: isReady
                  ? AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    )
                  : const CircularProgressIndicator(color: yellowTheme),
            ),

            const SizedBox(height: 20),

            // 2. THE PLAY AND PAUSE BUTTON
            IconButton(
              iconSize: 60,
              icon: Icon(
                _controller.value.isPlaying
                    ? Icons.pause_circle
                    : Icons.play_circle,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  if (_controller.value.isPlaying) {
                    _controller.pause();
                  } else {
                    _controller.play();
                  }
                });
              },
            ),

            const SizedBox(height: 30),

            // 3. THE INFO ROW (Duration, Level, Calories)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoColumn("Duration", "${widget.workout.duration} min"),
                _buildInfoColumn("Level", widget.workout.level),
                _buildInfoColumn("Calories", "${widget.workout.calories} kcal"),
              ],
            ),

            const SizedBox(height: 50),

            // 4. THE BIG YELLOW START BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellowTheme,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          WorkoutTimerPage(workout: widget.workout),
                    ),
                  );
                },
                child: const Text(
                  "START WORKOUT",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Simple helper to keep the Row code from looking messy
  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
