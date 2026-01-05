import 'package:flutter/material.dart';
import 'tools/bmi_calculator_screen.dart';
import 'tools/calorie_calculator_screen.dart';
import 'tools/body_fat_calculator_screen.dart';
import 'tools/one_rep_max_screen.dart';
import 'tools/ideal_weight_screen.dart';
import 'tools/water_tracker_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('الأدوات والحاسبات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildToolCard(
            context,
            title: 'حاسبة BMI',
            subtitle: 'احسب مؤشر كتلة الجسم',
            icon: Icons.monitor_weight_outlined,
            color: const Color(0xFF00BFA5),
            destination: const BmiCalculatorScreen(),
          ),
          const SizedBox(height: 16),
          _buildToolCard(
            context,
            title: 'السعرات والماكروز (BMR/TDEE)',
            subtitle: 'حساب الاحتياج اليومي ونسب البروتين',
            icon: Icons.local_fire_department_outlined,
            color: const Color(0xFF00BFA5),
            destination: const CalorieCalculatorScreen(),
          ),
          const SizedBox(height: 16),
          _buildToolCard(
            context,
            title: 'نسبة الدهون (Navy Method)',
            subtitle: 'تقدير نسبة الدهون في الجسم',
            icon: Icons.pie_chart_outline,
            color: const Color(0xFF00BFA5),
            destination: const BodyFatCalculatorScreen(),
          ),
          const SizedBox(height: 16),
          _buildToolCard(
            context,
            title: 'أقصى وزن (1RM)',
            subtitle: 'حساب أقصى وزن لتكرار واحد',
            icon: Icons.fitness_center_outlined,
            color: const Color(0xFF00BFA5),
            destination: const OneRepMaxScreen(),
          ),
          const SizedBox(height: 16),
          _buildToolCard(
            context,
            title: 'الوزن المثالي',
            subtitle: 'تعرف على الوزن المناسب لطولك',
            icon: Icons.accessibility_new_outlined,
            color: const Color(0xFF00BFA5),
            destination: const IdealWeightScreen(),
          ),
          const SizedBox(height: 16),
          _buildToolCard(
            context,
            title: 'تتبع شرب الماء',
            subtitle: 'سجل استهلاكك اليومي من الماء',
            icon: Icons.water_drop_outlined,
            color: const Color(0xFF00BFA5),
            destination: const WaterTrackerScreen(),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget destination,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      },
      child: Container(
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
