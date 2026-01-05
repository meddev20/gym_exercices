import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../providers/user_stats_provider.dart';

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  // Local state initialized from provider in initState
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  bool _isKg = true;
  bool _isCm = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    _heightController = TextEditingController(text: stats.height.toStringAsFixed(0));
    _weightController = TextEditingController(text: stats.weight.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    double? rawHeight = double.tryParse(_heightController.text);
    double? rawWeight = double.tryParse(_weightController.text);

    if (rawHeight == null || rawWeight == null || rawHeight <= 0 || rawWeight <= 0) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال قيم صحيحة')),
      );
      return;
    }

    // Conversion
    double heightCm = _isCm ? rawHeight : rawHeight * 30.48;
    double weightKg = _isKg ? rawWeight : rawWeight * 0.453592;

    // Validation
    if (weightKg > 500) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الوزن غير منطقي (أكبر من 500 كجم)')),
      );
      return;
    }
     if (heightCm > 300) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الطول غير منطقي (أكبر من 300 سم)')),
      );
      return;
    }

    // Update stats
    stats.updateHeight(heightCm);
    stats.updateWeight(weightKg);

    // Calculate BMI
    double bmi = weightKg / pow(heightCm / 100, 2);
    stats.updateBMI(bmi);
    
    // Auto-scroll to results
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getResult(double bmi) {
    if (bmi == 0) return '';
    if (bmi < 18.5) return 'نحافة';
    if (bmi < 25) return 'وزن طبيعي';
    if (bmi < 30) return 'زيادة في الوزن';
    return 'سمنة';
  }

  String _getInterpretation(double bmi) {
    if (bmi == 0) return '';
    if (bmi < 18.5) return 'أنت تعاني من النحافة، حاول تناول المزيد من السعرات الحرارية.';
    if (bmi < 25) return 'وزنك طبيعي وصحي، حافظ عليه!';
    if (bmi < 30) return 'لديك زيادة بسيطة في الوزن، حاول ممارسة المزيد من الرياضة.';
    return 'أنت تعاني من السمنة، يُنصح باستشارة طبيب أو مدرب مختص.';
  }

  Color _getResultColor(double bmi) {
    if (bmi == 0) return Colors.black;
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return const Color(0xFF00BFA5);
    if (bmi < 30) return Colors.orangeAccent;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final stats = Provider.of<UserStatsProvider>(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('حاسبة BMI', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: _buildInputCard('الطول', _heightController, _isCm, (val) => setState(() => _isCm = val), ['سم', 'قدم'])),
                const SizedBox(width: 16),
                Expanded(child: _buildInputCard('الوزن', _weightController, _isKg, (val) => setState(() => _isKg = val), ['كغ', 'باوند'])),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculateBMI,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: const Color(0xFF00BFA5).withOpacity(0.4),
              ),
              child: const Text('احسب النتيجة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
            if (stats.bmi > 0)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BFA5).withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'مؤشر كتلة الجسم',
                      style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      stats.bmi.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 64, 
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(stats.bmi),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _getResultColor(stats.bmi).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getResult(stats.bmi),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _getResultColor(stats.bmi),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _getInterpretation(stats.bmi),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(String title, TextEditingController controller, bool isMetric, Function(bool) onUnitChanged, List<String> units) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 16, color: Colors.grey[500], fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => onUnitChanged(true),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)] : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        units[0],
                        style: TextStyle(
                          color: isMetric ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => onUnitChanged(false),
                    child: Container(
                      decoration: BoxDecoration(
                        color: !isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: !isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)] : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        units[1],
                        style: TextStyle(
                          color: !isMetric ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
