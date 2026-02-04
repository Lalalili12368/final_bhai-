import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../daily challenge/workout_detail_page.dart';
import '../services/workout_service.dart';
import '../profile/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WorkoutService service = WorkoutService();
  String userGoal = "Keep Fit";
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserGoal();
  }

  Future<void> _loadUserGoal() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final data = await Supabase.instance.client
        .from('user_profile')
        .select('goal')
        .eq('id', user.id)
        .maybeSingle();

    if (mounted && data != null) {
      setState(() {
        userGoal = data['goal'] ?? "Keep Fit";
      });
    }
  }

  Future<void> openWorkout(String title) async {
    final workout = await service.getWorkoutByTitle(title);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WorkoutDetailPage(workout: workout)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color bg = Color(0xFF1E2328);
    const Color yellow = Color(0xFFF5C518);

    final List<Widget> pages = [_buildHomeUI(yellow), const ProfilePage()];

    return Scaffold(
      backgroundColor: bg,
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: bg,
        type: BottomNavigationBarType.fixed, // Added to prevent shifting
        selectedItemColor: yellow,
        unselectedItemColor: Colors.white54,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildHomeUI(Color yellow) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Hello!\nGood Morning 👋",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: yellow,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Daily\nChallenges",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Image.asset(
                    "assets/images/daily.png",
                    height: 80,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.fitness_center, size: 80),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Quick Challenges",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                _buildQuickBox("Squats", yellow),
                const SizedBox(width: 15),
                _buildQuickBox("Push Up", yellow),
              ],
            ),

            const SizedBox(height: 30),
            Text(
              "Because you want to: $userGoal",
              style: const TextStyle(
                color: Color(0xFFF5C518),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            _buildWorkoutTile("Plank", "15 min • Core focus"),
            const SizedBox(height: 10),
            _buildWorkoutTile("Lunges", "20 min • Leg focus"),
            const SizedBox(
              height: 40,
            ), // Added bottom padding to prevent overlap
          ],
        ),
      ),
    );
  }

  Widget _buildQuickBox(String title, Color yellow) {
    return Expanded(
      child: GestureDetector(
        onTap: () => openWorkout(title),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2F35),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: Text(title, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutTile(String title, String sub) {
    return ListTile(
      tileColor: const Color(0xFF2A2F35),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(sub, style: const TextStyle(color: Colors.white54)),
      trailing: const Icon(Icons.play_arrow, color: Colors.white),
      onTap: () => openWorkout(title),
    );
  }
}
