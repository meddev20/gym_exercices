import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserStatsProvider with ChangeNotifier {
  double _weight = 70.0;
  double _height = 170.0;
  double _bmi = 0.0;
  double _bodyFat = 0.0;
  int _dailyCalories = 0;
  int _waterGlasses = 0;
  String _waterDate = '';
  bool _isFirstTime = true;
  bool _isLoading = true;

  // Getters
  double get weight => _weight;
  double get height => _height;
  double get bmi => _bmi;
  double get bodyFat => _bodyFat;
  int get dailyCalories => _dailyCalories;
  int get waterGlasses => _waterGlasses;
  bool get isFirstTime => _isFirstTime;
  bool get isLoading => _isLoading;

  UserStatsProvider() {
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isFirstTime = prefs.getBool('is_first_time') ?? true;
      _weight = prefs.getDouble('user_weight') ?? 70.0;
      _height = prefs.getDouble('user_height') ?? 170.0;
      _bmi = prefs.getDouble('user_bmi') ?? 0.0;
      _bodyFat = prefs.getDouble('user_body_fat') ?? 0.0;
      _dailyCalories = prefs.getInt('user_daily_calories') ?? 0;
      
      // Water tracking
      _waterDate = prefs.getString('water_date') ?? '';
      final today = DateTime.now().toString().split(' ')[0];
      if (_waterDate != today) {
        _waterGlasses = 0;
        await prefs.setString('water_date', today);
        await prefs.setInt('water_glasses', 0);
      } else {
        _waterGlasses = prefs.getInt('water_glasses') ?? 0;
      }
    } catch (e) {
      debugPrint('Error loading stats: $e');
      // Fallback values or error handling
      _isFirstTime = true; 
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding(double weight, double height) async {
    final prefs = await SharedPreferences.getInstance();
    
    _weight = weight;
    _height = height;
    
    // Calculate BMI
    double heightInMeters = height / 100;
    _bmi = weight / (heightInMeters * heightInMeters);
    
    // Estimate Daily Calories (Simple formula: Weight * 30 for maintenance)
    _dailyCalories = (weight * 30).round();
    
    // Estimate Body Fat (Simple approximation based on BMI)
    // Body Fat % = (1.20 × BMI) + (0.23 × Age) - 10.8 (if male) - 5.4
    // Assuming age 25 and male for generic start (can be adjusted in tools)
    _bodyFat = (1.20 * _bmi) + (0.23 * 25) - 16.2; 
    if (_bodyFat < 0) _bodyFat = 0;

    _isFirstTime = false;

    await prefs.setDouble('user_weight', _weight);
    await prefs.setDouble('user_height', _height);
    await prefs.setDouble('user_bmi', _bmi);
    await prefs.setDouble('user_body_fat', _bodyFat);
    await prefs.setInt('user_daily_calories', _dailyCalories);
    await prefs.setBool('is_first_time', false);
    
    notifyListeners();
  }

  Future<void> updateWeight(double value) async {
    _weight = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_weight', value);
    notifyListeners();
  }

  Future<void> updateHeight(double value) async {
    _height = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_height', value);
    notifyListeners();
  }

  Future<void> updateBMI(double value) async {
    _bmi = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_bmi', value);
    notifyListeners();
  }

  Future<void> updateBodyFat(double value) async {
    _bodyFat = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('user_body_fat', value);
    notifyListeners();
  }

  Future<void> updateDailyCalories(int value) async {
    _dailyCalories = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_daily_calories', value);
    notifyListeners();
  }

  Future<void> addWaterGlass() async {
    _waterGlasses++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('water_glasses', _waterGlasses);
    await prefs.setString('water_date', DateTime.now().toString().split(' ')[0]);
    notifyListeners();
  }

  Future<void> removeWaterGlass() async {
    if (_waterGlasses > 0) {
      _waterGlasses--;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('water_glasses', _waterGlasses);
      notifyListeners();
    }
  }
}
