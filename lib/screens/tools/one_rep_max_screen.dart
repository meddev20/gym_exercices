import 'package:flutter/material.dart';

class OneRepMaxScreen extends StatefulWidget {
  const OneRepMaxScreen({super.key});

  @override
  State<OneRepMaxScreen> createState() => _OneRepMaxScreenState();
}

class _OneRepMaxScreenState extends State<OneRepMaxScreen> {
  final TextEditingController _weightController = TextEditingController(text: '60');
  final TextEditingController _repsController = TextEditingController(text: '5');
  double? _oneRepMax;
  bool _isMetric = true; // true = kg, false = lbs
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculate1RM() {
    double weight = double.tryParse(_weightController.text) ?? 0;
    int reps = int.tryParse(_repsController.text) ?? 0;

    if (weight > 0 && reps > 0) {
      if (weight > 600) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الوزن المدخل غير واقعي')),
        );
        return;
      }
      setState(() {
        _oneRepMax = weight * (1 + reps / 30);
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال قيم صحيحة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text('حاسبة أقصى وزن (1RM)', style: TextStyle(fontWeight: FontWeight.bold)),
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
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('الوحدة: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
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
                          onTap: () => setState(() => _isMetric = true),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _isMetric ? const Color(0xFF00BFA5) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _isMetric ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 2)] : [],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'كغ',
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
                              'باوند',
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
            Row(
              children: [
                Expanded(child: _buildInputCard('الوزن المرفوع (${_isMetric ? 'كغ' : 'lbs'})', _weightController)),
                const SizedBox(width: 16),
                Expanded(child: _buildInputCard('التكرارات', _repsController)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculate1RM,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: const Color(0xFF00BFA5).withOpacity(0.4),
              ),
              child: const Text('احسب 1RM', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            if (_oneRepMax != null) ...[
              const SizedBox(height: 30),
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
                      'أقصى وزن (تقديري)',
                      style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_oneRepMax!.toStringAsFixed(1)} ${_isMetric ? 'كغ' : 'lbs'}',
                      style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('جدول النسب المئوية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildPercentageTable(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(String title, TextEditingController controller) {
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
            style: TextStyle(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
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

  Widget _buildPercentageTable() {
    final percentages = [95, 90, 85, 80, 75, 70, 65, 60, 50];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: percentages.asMap().entries.map((entry) {
          final p = entry.value;
          final weight = _oneRepMax! * (p / 100);
          final isLast = entry.key == percentages.length - 1;
          
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$p%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${weight.toStringAsFixed(1)} كغ', style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (!isLast) const Divider(height: 1, indent: 20, endIndent: 20),
            ],
          );
        }).toList(),
      ),
    );
  }
}
