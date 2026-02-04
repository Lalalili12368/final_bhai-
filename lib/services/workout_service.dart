import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/workout.dart';

class WorkoutService {
  // 1. THE CONNECTION
  // This line gives us access to our Supabase database
  final SupabaseClient _client = Supabase.instance.client;

  // 2. THE FETCH FUNCTION
  // We give it a title (like "Push Ups"), and it returns all the info for that workout
  Future<Workout> getWorkoutByTitle(String title) async {
    // Talk to the 'workouts' table in Supabase
    final data = await _client
        .from('workouts')
        .select() // Select all columns
        .eq('title', title) // Where the 'title' matches the one we clicked
        .single(); // Just give us one result

    // Turn that raw database data into a 'Workout' object we can use
    return Workout.fromJson(data);
  }
}
