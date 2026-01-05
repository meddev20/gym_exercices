import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/exercise_manager.dart';
import '../models/exercise.dart';
import '../providers/favorites_provider.dart';
import 'exercise_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Exercise>> _allExercisesFuture;

  @override
  void initState() {
    super.initState();
    _allExercisesFuture = ExerciseManager.loadExercises().then((categories) {
      return categories.expand((c) => c.exercises).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'المفضلة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favoritesProvider, _) {
          if (favoritesProvider.favoriteIds.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'لا توجد تمارين مفضلة بعد',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return FutureBuilder<List<Exercise>>(
            future: _allExercisesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData) {
                return const SizedBox();
              }

              final favoriteExercises = snapshot.data!
                  .where((e) => favoritesProvider.isFavorite(e.id))
                  .toList();

              if (favoriteExercises.isEmpty) {
                return const Center(child: Text('لا توجد تمارين مفضلة'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favoriteExercises.length,
                itemBuilder: (context, index) {
                  final exercise = favoriteExercises[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: exercise.imagePath != null
                              ? Image.asset(exercise.imagePath!, fit: BoxFit.cover)
                              : const Icon(Icons.fitness_center, color: Colors.grey),
                        ),
                      ),
                      title: Text(
                        exercise.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Color(0xFF00BFA5)),
                        onPressed: () => favoritesProvider.toggleFavorite(exercise.id),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ExerciseDetailScreen(exercise: exercise),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
