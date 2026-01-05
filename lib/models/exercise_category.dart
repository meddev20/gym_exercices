import 'exercise.dart';

class ExerciseCategory {
  final String id;
  final String name;
  final String? imagePath;
  final List<Exercise> exercises;

  ExerciseCategory({
    required this.id,
    required this.name,
    this.imagePath,
    this.exercises = const [],
  });
}
