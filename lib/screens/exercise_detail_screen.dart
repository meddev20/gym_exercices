import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../models/exercise.dart';
import '../providers/favorites_provider.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isError = false;
  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.asset(widget.exercise.videoPath);
      await _videoPlayerController.initialize();

      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          autoPlay: true,
          looping: true,
          aspectRatio: _videoPlayerController.value.aspectRatio,
          showControls: false,
          showControlsOnInitialize: false,
          allowFullScreen: false,
          allowMuting: false,
          customControls: const SizedBox(),
          materialProgressColors: ChewieProgressColors(
            playedColor: Colors.blueAccent,
            handleColor: Colors.blueAccent,
            backgroundColor: Colors.grey,
            bufferedColor: Colors.white,
          ),
          placeholder: const Center(child: CircularProgressIndicator()),
          errorBuilder: (context, errorMessage) {
            return const Center(
              child: Text(
                'خطأ في تشغيل الفيديو',
                style: TextStyle(color: Colors.white),
              ),
            );
          },
        );
      });
    } catch (e) {
      setState(() {
        _isError = true;
      });
    }
  }

  void _startTimer() {
    if (_remainingSeconds > 0) {
      _timer?.cancel();
      setState(() {
        _remainingSeconds = 0;
      });
      return;
    }
    
    setState(() {
      _remainingSeconds = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        if (_remainingSeconds > 0) {
          setState(() {
            _remainingSeconds--;
          });
        } else {
          timer.cancel();
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.exercise.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, favorites, _) {
              final isFav = favorites.isFavorite(widget.exercise.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? const Color(0xFF00BFA5) : Colors.black,
                ),
                onPressed: () => favorites.toggleFavorite(widget.exercise.id),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          children: [
            // Video Section
            Container(
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: _chewieController != null &&
                          _chewieController!.videoPlayerController.value.isInitialized
                      ? _chewieController!.videoPlayerController.value.aspectRatio
                      : 16 / 9,
                  child: Container(
                    color: Colors.black,
                    child: _isError
                        ? const Center(child: Text('تعذر تحميل الفيديو', style: TextStyle(color: Colors.white)))
                        : _chewieController != null &&
                                _chewieController!.videoPlayerController.value.isInitialized
                            ? IgnorePointer(
                                ignoring: true,
                                child: Chewie(controller: _chewieController!),
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (widget.exercise.imagePath != null)
                                    Image.asset(
                                      widget.exercise.imagePath!,
                                      fit: BoxFit.cover,
                                    ),
                                  const Center(child: CircularProgressIndicator(color: Colors.white)),
                                ],
                              ),
                  ),
                ),
              ),
            ),

            // Timer Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _startTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _remainingSeconds > 0 ? const Color(0xFF00BFA5) : Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                  shadowColor: Colors.black.withOpacity(0.3),
                ),
                icon: Icon(_remainingSeconds > 0 ? Icons.timer_off : Icons.timer, size: 24),
                label: Text(
                  _remainingSeconds > 0 
                      ? 'إيقاف الراحة ($_remainingSeconds ثانية)' 
                      : 'بدء وقت الراحة (60 ثانية)',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Instructions Section
            _buildSection(
              title: 'كيفية الأداء',
              icon: Icons.format_list_numbered,
              items: widget.exercise.instructions,
              isInstruction: true,
            ),

            // Advice Section
            _buildSection(
              title: 'نصائح هامة',
              icon: Icons.lightbulb_outline,
              items: widget.exercise.advice,
              isInstruction: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<String> items,
    required bool isInstruction,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isInstruction ? Colors.black.withOpacity(0.05) : const Color(0xFF00BFA5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: isInstruction ? Colors.black : const Color(0xFFFF6B00), size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final text = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isInstruction)
                    Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(left: 12, top: 2),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(left: 12, top: 4),
                      child: Icon(Icons.check_circle, size: 20, color: Color(0xFFFF6B00)),
                    ),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
