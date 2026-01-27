import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StepPage extends StatefulWidget {
  final DateTime date;
  const StepPage({super.key, required this.date});

  @override
  State<StepPage> createState() => _StepPageState();
}

class _StepPageState extends State<StepPage> {
  int steps = 0;
  final supabase = Supabase.instance.client;

  void _saveSteps() async {
    final userId = supabase.auth.currentUser!.id;
    final dateOnly = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
    );

    await supabase.from('daily_progress').upsert({
      'user_id': userId,
      'date': dateOnly.toIso8601String(),
      'steps': steps,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Steps")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "$steps",
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                steps += 500;
              });
            },
            child: const Text("+500 steps"),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _saveSteps, child: const Text("Save")),
        ],
      ),
    );
  }
}
