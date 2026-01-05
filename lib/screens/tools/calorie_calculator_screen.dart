import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_stats_provider.dart';

class CalorieCalculatorScreen extends StatefulWidget {
  const CalorieCalculatorScreen({super.key});

  @override
  State<CalorieCalculatorScreen> createState() => _CalorieCalculatorScreenState();
}

class _CalorieCalculatorScreenState extends State<CalorieCalculatorScreen> {
  bool _isMale = true;
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  double _activityLevel = 1.2;
  int _dailyCalories = 0;
  int _bmr = 0;
  bool _isKg = true;
  bool _isCm = true;
  final ScrollController _scrollController = ScrollController();

  final Map<double, String> _activityLevels = {
    1.2: 'خامل (قليل أو معدوم النشاط)',
    1.375: 'نشاط خفيف (تمارين 1-3 أيام/أسبوع)',
    1.55: 'نشاط متوسط (تمارين 3-5 أيام/أسبوع)',
    1.725: 'نشاط عالي (تمارين 6-7 أيام/أسبوع)',
    1.9: 'نشاط شاق جداً (تمارين قوية يومياً)',
  };

  @override
  void initState() {
    super.initState();
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    _heightController.text = stats.height.toStringAsFixed(0);
    _weightController.text = stats.weight.toStringAsFixed(0);
    _ageController.text = '25'; // Default age as it's not in provider yet
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateCalories() {
    double? rawHeight = double.tryParse(_heightController.text);
    double? rawWeight = double.tryParse(_weightController.text);
    int? age = int.tryParse(_ageController.text);

    if (rawHeight == null || rawWeight == null || age == null || rawHeight <= 0 || rawWeight <= 0 || age <= 0) {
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

    // Update global stats
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    stats.updateHeight(heightCm);
    stats.updateWeight(weightKg);

    // Mifflin-St Jeor Equation
    double bmrVal;
    if (_isMale) {
      bmrVal = (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else {
      bmrVal = (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }

    setState(() {
      _bmr = bmrVal.round();
      _dailyCalories = (bmrVal * _activityLevel).round();
    });
    
    stats.updateDailyCalories(_dailyCalories);
    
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('السعرات والماكروز', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gender Selection
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isMale = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _isMale ? const Color(0xFF00BFA5) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'ذكر',
                            style: TextStyle(
                              color: _isMale ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isMale = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: !_isMale ? const Color(0xFF00BFA5) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'أنثى',
                            style: TextStyle(
                              color: !_isMale ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Inputs
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildInputField('العمر', _ageController, 'سنة'),
                  const SizedBox(height: 16),
                  _buildInputField('الطول', _heightController, 'سم', _isCm, (val) => setState(() => _isCm = val), ['سم', 'قدم']),
                  const SizedBox(height: 16),
                  _buildInputField('الوزن', _weightController, 'كغ', _isKg, (val) => setState(() => _isKg = val), ['كغ', 'باوند']),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Activity Level
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مستوى النشاط',
                    style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<double>(
                    value: _activityLevel,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                    ),
                    items: _activityLevels.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: SizedBox(
                          width: 250,
                          child: Text(entry.value, overflow: TextOverflow.ellipsis),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _activityLevel = val!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Calculate Button
            ElevatedButton(
              onPressed: _calculateCalories,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'احسب احتياجك',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),

            // Result
            if (_dailyCalories > 0)
              Column(
                children: [
                   Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00BFA5).withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'معدل الحرق الأساسي (BMR)',
                          style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$_bmr',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'الاحتياج اليومي الكلي (TDEE)',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$_dailyCalories',
                          style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
                        ),
                        const Text(
                          'سعرة حرارية',
                          style: TextStyle(fontSize: 18, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildMacroSection('للحفاظ على الوزن', _dailyCalories, color: const Color(0xFF00BFA5)),
                  const SizedBox(height: 16),
                  _buildMacroSection('لزيادة الوزن (تضخيم)', _dailyCalories + 500, color: Colors.green),
                  const SizedBox(height: 16),
                  _buildMacroSection('لإنقاص الوزن (تنشيف)', _dailyCalories - 500, color: Colors.orange),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String suffix, [bool? isMetric, Function(bool)? onUnitChanged, List<String>? units]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            if (isMetric != null && onUnitChanged != null && units != null)
              Container(
                width: 150,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onUnitChanged(true),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            units[0],
                            style: TextStyle(
                              color: isMetric ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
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
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: !isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            units[1],
                            style: TextStyle(
                              color: !isMetric ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            suffixText: isMetric != null ? (isMetric ? units![0] : units![1]) : suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroSection(String title, int calories, {Color color = Colors.blue}) {
    // Simple macro split: 30% Protein, 50% Carbs, 20% Fat
    final protein = (calories * 0.30 / 4).round();
    final carbs = (calories * 0.50 / 4).round();
    final fats = (calories * 0.20 / 9).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              Text('$calories سعرة', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroItem('بروتين', '${protein}g', const Color(0xFFE57373)),
              _buildMacroItem('كارب', '${carbs}g', const Color(0xFFFFB74D)),
              _buildMacroItem('دهون', '${fats}g', const Color(0xFF90A4AE)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}
