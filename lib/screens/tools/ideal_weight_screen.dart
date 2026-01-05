import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_stats_provider.dart';

class IdealWeightScreen extends StatefulWidget {
  const IdealWeightScreen({super.key});

  @override
  State<IdealWeightScreen> createState() => _IdealWeightScreenState();
}

class _IdealWeightScreenState extends State<IdealWeightScreen> {
  bool _isMale = true;
  final TextEditingController _heightController = TextEditingController();
  double? _idealWeightRobinson;
  double? _idealWeightDevine;
  bool _isCm = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final stats = Provider.of<UserStatsProvider>(context, listen: false);
    _heightController.text = stats.height.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateIdealWeight() {
    double? rawHeight = double.tryParse(_heightController.text);

    if (rawHeight == null || rawHeight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال طول صحيح')),
      );
      return;
    }

    double heightCm = _isCm ? rawHeight : rawHeight * 30.48;

    if (heightCm > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الطول غير منطقي (أكبر من 300 سم)')),
      );
      return;
    }

    // Update global height
    Provider.of<UserStatsProvider>(context, listen: false).updateHeight(heightCm);

    // Height in inches over 5 feet
    double heightInInches = heightCm / 2.54;
    double inchesOver5Feet = heightInInches - 60;
    
    if (inchesOver5Feet < 0) inchesOver5Feet = 0;

    setState(() {
      if (_isMale) {
        // Robinson (1983)
        _idealWeightRobinson = 52 + 1.9 * inchesOver5Feet;
        // Devine (1974)
        _idealWeightDevine = 50.0 + 2.3 * inchesOver5Feet;
      } else {
        // Robinson (1983)
        _idealWeightRobinson = 49 + 1.7 * inchesOver5Feet;
        // Devine (1974)
        _idealWeightDevine = 45.5 + 2.3 * inchesOver5Feet;
      }
    });
    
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
        title: const Text('حاسبة الوزن المثالي', style: TextStyle(fontWeight: FontWeight.bold)),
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

            // Height Input
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الطول',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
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
                                onTap: () => setState(() => _isCm = true),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _isCm ? const Color(0xFF00BFA5) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: _isCm ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'سم',
                                    style: TextStyle(
                                      color: _isCm ? Colors.white : Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isCm = false),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: !_isCm ? const Color(0xFF00BFA5) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: !_isCm ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'قدم',
                                    style: TextStyle(
                                      color: !_isCm ? Colors.white : Colors.grey[600],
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
                    controller: _heightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      suffixText: _isCm ? 'سم' : 'قدم',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculateIdealWeight,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('احسب الوزن المثالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            if (_idealWeightRobinson != null) ...[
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
                      'الوزن المثالي المقترح',
                      style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_idealWeightRobinson!.toStringAsFixed(1)} - ${_idealWeightDevine!.toStringAsFixed(1)} كغ',
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'هذا النطاق مبني على معادلات علمية متعددة',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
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
}
