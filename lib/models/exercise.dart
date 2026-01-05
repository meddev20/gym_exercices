class Exercise {
  final String id;
  final String name;
  final String videoPath;
  final List<String> instructions;
  final List<String> advice;
  final String? imagePath;

  Exercise({
    required this.id,
    required this.name,
    required this.videoPath,
    required this.instructions,
    required this.advice,
    this.imagePath,
  });
}
