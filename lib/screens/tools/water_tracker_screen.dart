import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_stats_provider.dart';

class WaterTrackerScreen extends StatelessWidget {
  const WaterTrackerScreen({super.key});
  final int _target = 8;
  
  @override
  Widget build(BuildContext context) {
    return Consumer<UserStatsProvider>(
      builder: (context, stats, child) {
        int glasses = stats.waterGlasses;
        double progress = glasses / _target;
        if (progress > 1) progress = 1;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: const Text('تتبع شرب الماء', style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            foregroundColor: Colors.black,
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00BFA5).withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 15,
                          backgroundColor: Colors.grey[100],
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00BFA5)),
                        ),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.water_drop, size: 48, color: const Color(0xFF00BFA5).withOpacity(0.8)),
                              const SizedBox(height: 8),
                              Text(
                                '$glasses / $_target',
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const Text(
                                'أكواب',
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FloatingActionButton(
                        heroTag: 'remove',
                        onPressed: () => stats.removeWaterGlass(),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                        elevation: 2,
                        child: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 32),
                      FloatingActionButton.extended(
                        heroTag: 'add',
                        onPressed: () => stats.addWaterGlass(),
                        backgroundColor: const Color(0xFF00BFA5),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        icon: const Icon(Icons.add),
                        label: const Text('شربت كوباً', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  if (glasses >= _target)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'أحسنت! لقد حققت هدفك اليومي من الماء.',
                              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
