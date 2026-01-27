import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/water_glass.dart';

class WaterPage extends StatefulWidget {
  final DateTime? selectedDate; // ✅ Add this

  const WaterPage({super.key, this.selectedDate}); // ✅ Named parameter

  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> {
  static const int targetMl = 2500;
  final SupabaseClient _client = Supabase.instance.client;

  late String userId;
  late String today;
  int waterMl = 0;

  final List<Map<String, String>> todayLogs = [];

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    userId = _client.auth.currentUser!.id;

    // ✅ Use selectedDate if passed, otherwise today
    final date = widget.selectedDate ?? DateTime.now();
    today = DateFormat('yyyy-MM-dd').format(date);

    _ensureTodayRow().then((_) => _loadTodayWater());
  }

  // ================= SUPABASE =================
  Future<void> _ensureTodayRow() async {
    final data = await _client
        .from('daily_progress')
        .select()
        .eq('user_id', userId)
        .eq('created_at', today)
        .maybeSingle();

    if (data == null) {
      await _client.from('daily_progress').insert({
        'user_id': userId,
        'steps': 0,
        'water_ml': 0,
        'calories': 0,
        'created_at': today,
      });
    }
  }

  Future<void> _loadTodayWater() async {
    final data = await _client
        .from('daily_progress')
        .select('water_ml')
        .eq('user_id', userId)
        .eq('created_at', today)
        .maybeSingle();

    if (data != null) {
      setState(() {
        waterMl = data['water_ml'] ?? 0;
      });
    }
  }

  Future<void> _addWater(int amount) async {
    final newValue = waterMl + amount;

    await _client
        .from('daily_progress')
        .update({'water_ml': newValue})
        .eq('user_id', userId)
        .eq('created_at', today);

    setState(() {
      waterMl = newValue;
      todayLogs.insert(0, {
        'amount': '${amount}ml',
        'time': DateFormat('HH:mm').format(DateTime.now()),
      });
    });
  }

  // ================= LOGIC =================
  String hydrationStatus() {
    if (waterMl < 800) return "Low";
    if (waterMl < 1500) return "Moderate";
    return "Good";
  }

  String athletePerformance() {
    if (waterMl < 800) return "-60%";
    if (waterMl < 1500) return "-30%";
    return "+10%";
  }

  String energyLevel() {
    if (waterMl < 800) return "-50%";
    if (waterMl < 1500) return "-20%";
    return "+15%";
  }

  String hydrationTipText() {
    if (waterMl < 800) {
      return "You are dehydrated. Drink water immediately!";
    }
    if (waterMl < 1500) {
      return "Keep drinking. You are halfway there.";
    }
    return "Great job! You are well hydrated today 💧";
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final double level = (waterMl / targetMl).clamp(0, 1);
    final int percent = ((waterMl / targetMl) * 100).clamp(0, 100).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFF1F2A30),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2A30),
        elevation: 0,
        title: const Text(
          "Drink Water Glass",
          style: TextStyle(color: Colors.amber),
        ),
        iconTheme: const IconThemeData(color: Colors.amber),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.amber,
          ), // ✅ Back arrow
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔥 EVERYTHING ELSE UNCHANGED 🔥
            // Just make sure WaterGlass(level: level) works now
          ],
        ),
      ),
    );
  }
}
