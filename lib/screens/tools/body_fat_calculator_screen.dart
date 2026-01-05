import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../../providers/user_stats_provider.dart';

class BodyFatCalculatorScreen extends StatefulWidget {
  const BodyFatCalculatorScreen({super.key});

  @override
  State<BodyFatCalculatorScreen> createState() => _BodyFatCalculatorScreenState();
}

class _BodyFatCalculatorScreenState extends State<BodyFatCalculatorScreen> {
  bool _isMale = true;
  bool _isMetric = true; // true = cm, false = ft/in
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _waistController = TextEditingController();
  final TextEditingController _neckController = TextEditingController();
  final TextEditingController _hipController = TextEditingController();
  double? _bodyFatPercentage;
  String _category = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    _heightController.text = stats.height.toStringAsFixed(0);
    // Initialize others with default values
    _waistController.text = '80';
    _neckController.text = '38';
    _hipController.text = '95';
  }

  @override
  void dispose() {
    _heightController.dispose();
    _waistController.dispose();
    _neckController.dispose();
    _hipController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateBodyFat() {
    double? rawHeight = double.tryParse(_heightController.text);
    double? rawWaist = double.tryParse(_waistController.text);
    double? rawNeck = double.tryParse(_neckController.text);
    double? rawHip = double.tryParse(_hipController.text);

    if (rawHeight == null || rawHeight <= 0 || rawWaist == null || rawWaist <= 0 || rawNeck == null || rawNeck <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال قيم صحيحة')),
      );
      return;
    }
    if (!_isMale && (rawHip == null || rawHip <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال محيط الورك')),
      );
      return;
    }

    // Convert to cm if Imperial
    // Height: ft -> cm (1 ft = 30.48 cm)
    // Girths: inch -> cm (1 inch = 2.54 cm)
    double height = _isMetric ? rawHeight : rawHeight * 30.48;
    double waist = _isMetric ? rawWaist : rawWaist * 2.54;
    double neck = _isMetric ? rawNeck : rawNeck * 2.54;
    double hip = _isMetric ? (rawHip ?? 0) : (rawHip ?? 0) * 2.54;

    // Validation (sanity check in cm)
    if (height > 300 || waist > 300 || neck > 100 || (_isMale == false && hip > 300)) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('القيم المدخلة غير منطقية، يرجى التأكد')),
      );
      return;
    }

    // Update global height (always in cm)
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    stats.updateHeight(height);

    // US Navy Method (requires cm for this implementation formula?)
    // The formula constants I used:
    // Men: 495 / (1.0324 - 0.19077 * log10(waist - neck) + 0.15456 * log10(height)) - 450
    // These constants are for CM.
    // waist-neck must be positive.
    if (waist - neck <= 0) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محيط الخصر يجب أن يكون أكبر من الرقبة')),
      );
      return;
    }
    
    double result;
    if (_isMale) {
      result = 495 / (1.0324 - 0.19077 * (log(waist - neck) / ln10) + 0.15456 * (log(height) / ln10)) - 450;
    } else {
      if (waist + hip - neck <= 0) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تأكد من قياسات الخصر والورك والرقبة')),
        );
        return;
      }
      result = 495 / (1.29579 - 0.35004 * (log(waist + hip - neck) / ln10) + 0.22100 * (log(height) / ln10)) - 450;
    }

    if (result < 0) result = 0; // Clamp negative result

    setState(() {
      _bodyFatPercentage = result;
      if (_isMale) {
        if (result < 6) {
          _category = 'دهون أساسية (Essential Fat)';
        } else if (result < 14) {
          _category = 'رياضي (Athletes)';
        } else if (result < 18) {
          _category = 'لائق (Fitness)';
        } else if (result < 25) {
          _category = 'متوسط (Average)';
        } else {
          _category = 'سمنة (Obese)';
        }
      } else {
        if (result < 14) {
          _category = 'دهون أساسية (Essential Fat)';
        } else if (result < 21) {
          _category = 'رياضي (Athletes)';
        } else if (result < 25) {
          _category = 'لائق (Fitness)';
        } else if (result < 32) {
          _category = 'متوسط (Average)';
        } else {
          _category = 'سمنة (Obese)';
        }
      }
    });

    stats.updateBodyFat(result);
    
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
        title: const Text('نسبة الدهون (Navy Method)', style: TextStyle(fontWeight: FontWeight.bold)),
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
                  // Unit Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text('الوحدة: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        width: 220,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isMetric = true),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: _isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'متري (سم)',
                                    style: TextStyle(
                                      color: _isMetric ? Colors.white : Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isMetric = false),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: !_isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: !_isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'إمبراطوري (قدم/إنش)',
                                    style: TextStyle(
                                      color: !_isMetric ? Colors.white : Colors.grey[600],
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
                  const SizedBox(height: 16),
                  
                  _buildInputField('الطول', _heightController, _isMetric ? 'سم' : 'قدم'),
                  const SizedBox(height: 16),
                  _buildInputField('محيط الرقبة', _neckController, _isMetric ? 'سم' : 'إنش'),
                  const SizedBox(height: 16),
                  _buildInputField('محيط الخصر (عند السرة)', _waistController, _isMetric ? 'سم' : 'إنش'),
                  if (!_isMale) ...[
                    const SizedBox(height: 16),
                    _buildInputField('محيط الورك', _hipController, _isMetric ? 'سم' : 'إنش'),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculateBodyFat,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('احسب النسبة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            if (_bodyFatPercentage != null) ...[
              const SizedBox(height: 24),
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
                      'نسبة الدهون المقدرة',
                      style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_bodyFatPercentage!.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00BFA5).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _category,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            suffixText: suffix,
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
}
