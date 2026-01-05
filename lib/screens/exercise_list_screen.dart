import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exercise_category.dart';
import '../providers/favorites_provider.dart';
import 'exercise_detail_screen.dart';

class ExerciseListScreen extends StatelessWidget {
  final ExerciseCategory category;

  const ExerciseListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: category.exercises.isEmpty
          ? const Center(child: Text('لا توجد تمارين متاحة'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: category.exercises.length,
              itemBuilder: (context, index) {
                final exercise = category.exercises[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.withOpacity(0.1)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          image: exercise.imagePath != null
                              ? DecorationImage(
                                  image: AssetImage(exercise.imagePath!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: exercise.imagePath == null
                            ? const Icon(
                                Icons.fitness_center,
                                color: Color(0xFF00BFA5),
                                size: 30,
                              )
                            : null,
                      ),
                      title: Text(
                        exercise.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          'اضغط للتفاصيل',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ),
                      trailing: Consumer<FavoritesProvider>(
                        builder: (context, favorites, _) {
                          final isFav = favorites.isFavorite(exercise.id);
                          return IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? const Color(0xFF00BFA5) : Colors.grey,
                            ),
                            onPressed: () => favorites.toggleFavorite(exercise.id),
                          );
                        },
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
                  ),
                );
              },
            ),
    );
  }
}
