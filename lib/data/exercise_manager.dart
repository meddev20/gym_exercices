import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/exercise_category.dart';
import '../models/exercise.dart';
import '../models/exercise_detail.dart';

class ExerciseManager {
  static final String _baseImgPath = 'gym_media/gym_export_all/images';

  static final List<ExerciseCategory> categories = [
    ExerciseCategory(
      id: 'abs',
      name: 'عضلات البطن', // Abs
      imagePath: '$_baseImgPath/abs.png',
    ),
    ExerciseCategory(
      id: 'chest',
      name: 'الصدر', // Chest
      imagePath: '$_baseImgPath/chest_background.png',
    ),
    ExerciseCategory(
      id: 'back',
      name: 'الظهر', // Back
      imagePath: '$_baseImgPath/back_background.png',
    ),
    ExerciseCategory(
      id: 'legs',
      name: 'الأرجل', // Legs
      imagePath: '$_baseImgPath/legs_background.png',
    ),
    ExerciseCategory(
      id: 'shoulders',
      name: 'الأكتاف', // Shoulders
      imagePath: '$_baseImgPath/shoulders.png',
    ),
    ExerciseCategory(
      id: 'arms',
      name: 'الذراعين', // Arms
      imagePath: '$_baseImgPath/arms_background.png',
    ),
    ExerciseCategory(
      id: 'cardio',
      name: 'تمارين هوائية', // Cardio
      imagePath: '$_baseImgPath/cardio_background.png',
    ),
    ExerciseCategory(
      id: 'other',
      name: 'تمارين منزلية', // Home Exercises
      imagePath: '$_baseImgPath/home_exercices.png',
    ),
  ];

  static Future<List<ExerciseCategory>> loadExercises() async {
    try {
      // Load asset manifest
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);

      // Load exercises JSON
      Map<String, dynamic> jsonExercises = {};
      try {
        final jsonString = await rootBundle.loadString('assets/data/exercises_ar.json');
        jsonExercises = json.decode(jsonString);
      } catch (e) {
        debugPrint('Error loading exercises JSON: $e');
      }
      
      // Filter for gym_media
      final videoPaths = manifestMap.keys
          .where((String key) => key.contains('gym_media/') && (key.endsWith('.mp4') || key.endsWith('.mov')))
          .toList();

      // Distribute videos to categories
      Map<String, List<Exercise>> categorizedExercises = {
        'abs': [],
        'chest': [],
        'back': [],
        'legs': [],
        'shoulders': [],
        'arms': [],
        'cardio': [],
        'other': [],
      };

      for (var path in videoPaths) {
        final fileName = path.split('/').last.toLowerCase();
        
        // Get details from JSON or fallback
        ExerciseDetail detail;
        if (jsonExercises.containsKey(fileName)) {
          final data = jsonExercises[fileName];
          detail = ExerciseDetail(
            name: data['name'],
            instructions: List<String>.from(data['instructions'] ?? []),
            advice: List<String>.from(data['advice'] ?? []),
          );
        } else {
          // Fallback to generated details
          detail = _getDetailForFile(fileName);
        }
        
        String? imagePath;
        
        if (_isCardio(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'cardio').imagePath;
        } else if (_isAbs(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'abs').imagePath;
        } else if (_isChest(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'chest').imagePath;
        } else if (_isBack(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'back').imagePath;
        } else if (_isLegs(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'legs').imagePath;
        } else if (_isShoulders(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'shoulders').imagePath;
        } else if (_isArms(fileName)) {
          imagePath = categories.firstWhere((c) => c.id == 'arms').imagePath;
        } else {
          imagePath = categories.firstWhere((c) => c.id == 'other').imagePath;
        }

        final exercise = Exercise(
          id: fileName,
          name: detail.name,
          videoPath: path,
          instructions: detail.instructions,
          advice: detail.advice,
          imagePath: imagePath,
        );

        if (_isCardio(fileName)) {
          categorizedExercises['cardio']!.add(exercise);
        } else if (_isAbs(fileName)) {
          categorizedExercises['abs']!.add(exercise);
        } else if (_isChest(fileName)) {
          categorizedExercises['chest']!.add(exercise);
        } else if (_isBack(fileName)) {
          categorizedExercises['back']!.add(exercise);
        } else if (_isLegs(fileName)) {
          categorizedExercises['legs']!.add(exercise);
        } else if (_isShoulders(fileName)) {
          categorizedExercises['shoulders']!.add(exercise);
        } else if (_isArms(fileName)) {
          categorizedExercises['arms']!.add(exercise);
        } else {
          categorizedExercises['other']!.add(exercise);
        }
      }

      // Return new categories with videos
      return categories.map((cat) {
        return ExerciseCategory(
          id: cat.id,
          name: cat.name,
          imagePath: cat.imagePath,
          exercises: categorizedExercises[cat.id] ?? [],
        );
      }).where((cat) => cat.exercises.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Error in ExerciseManager.loadExercises: $e');
      return []; // Return empty list instead of crashing
    }
  }

  static ExerciseDetail _getDetailForFile(String fileName) {
    // Fallback logic based on keywords
    String cleanName = _generateArabicName(fileName);
    List<String> instructions = _generateInstructions(fileName);
    List<String> advice = _generateAdvice(fileName);

    return ExerciseDetail(
      name: cleanName,
      instructions: instructions,
      advice: advice,
    );
  }

  static String _generateArabicName(String fileName) {
    String name = fileName.replaceAll('.mp4', '').replaceAll('_', ' ');
    
    // Dictionary for translation
    Map<String, String> translations = {
      'dumbbell': 'دمبل',
      'barbell': 'بار',
      'cable': 'كابل',
      'band': 'حبل المقاومة',
      'bench press': 'ضغط بنش',
      'press': 'ضغط',
      'flys': 'تفتيح',
      'squat': 'قرفصاء',
      'lunge': 'طعن',
      'deadlift': 'رفعة مميتة',
      'row': 'تجديف',
      'pull up': 'عقلة',
      'chin up': 'عقلة مقلوبة',
      'curl': 'بايسيبس',
      'extension': 'ترايسيبس',
      'raise': 'رفرفة',
      'lateral': 'جانبي',
      'front': 'أمامي',
      'shrug': 'ترابيس',
      'calf': 'سمانة',
      'glute': 'أرداف',
      'ab': 'بطن',
      'crunch': 'طحن',
      'sit up': 'جلوس',
      'plank': 'بلانك',
      'push up': 'ضغط أرضي',
      'jump': 'قفز',
      'run': 'جري',
      'bike': 'دراجة',
      'kick': 'ركل',
      'twist': 'لف',
      'swing': 'أرجحة',
      'bridge': 'جسر',
      'dip': 'متوازي',
      'incline': 'مائل علوي',
      'decline': 'مائل سفلي',
      'close grip': 'قبضة ضيقة',
      'wide grip': 'قبضة واسعة',
      'one arm': 'يد واحدة',
      'seated': 'جالس',
      'standing': 'واقف',
      'bent over': 'منحني',
      'overhead': 'فوق الرأس',
    };

    String arabicName = name;
    // Replace known terms
    translations.forEach((key, value) {
      if (name.contains(key)) {
        arabicName = arabicName.replaceAll(key, value);
      }
    });
    
    // Capitalize generic name for display alongside Arabic
    String englishName = name.split(' ').map((str) => str.isNotEmpty ? '${str[0].toUpperCase()}${str.substring(1)}' : '').join(' ');
    
    return '$arabicName ($englishName)';
  }

  static List<String> _generateInstructions(String fileName) {
    if (fileName.contains('press')) {
      return [
        'ادفع الوزن بعيداً عن جسمك بتركيز.',
        'عد ببطء لوضع البداية.',
        'تأكد من ثبات قدميك على الأرض.'
      ];
    } else if (fileName.contains('row') || fileName.contains('pull')) {
      return [
        'اسحب الوزن تجاه جسمك.',
        'ضم لوحي الكتف في الخلف عند السحب.',
        'حافظ على استقامة ظهرك طوال الحركة.'
      ];
    } else if (fileName.contains('squat') || fileName.contains('lunge')) {
      return [
        'انزل بمؤخرتك للأسفل والخلف.',
        'حافظ على استقامة ظهرك وصدرك للأعلى.',
        'ادفع بكعبي قدميك للوقوف.'
      ];
    } else if (fileName.contains('curl')) {
      return [
        'اثنِ ذراعيك لرفع الوزن.',
        'انزله ببطء وتحكم.',
        'لا تحرك مرفقيك للأمام أو الخلف.'
      ];
    } else if (fileName.contains('extension')) {
      return [
        'مد ذراعيك أو رجليك بالكامل ضد المقاومة.',
        'عد ببطء لوضع البداية.',
        'حافظ على الثبات.'
      ];
    } else if (fileName.contains('raise')) {
      return [
        'ارفع الوزن ببطء وتحكم حتى مستوى الكتف.',
        'انزل ببطء للبداية.',
        'لا تستخدم قوة الدفع من الظهر.'
      ];
    } else if (fileName.contains('ab') || fileName.contains('crunch')) {
      return [
        'استخدم عضلات بطنك لرفع جسمك.',
        'لا تسحب رقبتك بيدك.',
        'تنفس بانتظام.'
      ];
    }
    return [
      'اتبع الحركة الموضحة في الفيديو بدقة.',
      'حافظ على تحكم كامل في الوزن طوال التمرين.'
    ];
  }

  static List<String> _generateAdvice(String fileName) {
    if (fileName.contains('dumbbell')) {
      return ['تأكد من توازن الدمبلز في كلتا اليدين.'];
    } else if (fileName.contains('barbell')) {
      return ['حافظ على توازن البار ولا تمِل لجهة واحدة.'];
    } else if (fileName.contains('cable')) {
      return ['حافظ على توتر الكابل طوال الحركة.'];
    }
    return ['ركز على العضلة المستهدفة.', 'توقف إذا شعرت بألم غير طبيعي.'];
  }

  // Categorization helpers
  static bool _isAbs(String name) => 
    (name.contains('ab') || name.contains('crunch') || name.contains('sit') || 
    name.contains('plank') || name.contains('twist') || name.contains('leg raise') || name.contains('flutter') || name.contains('roller')) && 
    !name.contains('cable') && !name.contains('stab') && !name.contains('barbell') && !name.contains('dumbbell');

  static bool _isChest(String name) => 
    name.contains('bench') || name.contains('chest') || name.contains('push up') || 
    name.contains('pec') || name.contains('fly') || (name.contains('press') && !name.contains('shoulder') && !name.contains('military') && !name.contains('leg') && !name.contains('overhead'));

  static bool _isBack(String name) => 
    name.contains('row') || name.contains('pull') || name.contains('chin') || 
    name.contains('lat') || name.contains('back') || name.contains('deadlift');

  static bool _isLegs(String name) => 
    name.contains('squat') || name.contains('lunge') || name.contains('leg') || 
    name.contains('calf') || name.contains('glute') || name.contains('step') || name.contains('bridge');

  static bool _isShoulders(String name) => 
    name.contains('shoulder') || name.contains('overhead') || name.contains('military') || 
    name.contains('lateral') || name.contains('front raise') || name.contains('shrug') || name.contains('press') && name.contains('overhead');

  static bool _isArms(String name) => 
    name.contains('curl') || name.contains('tricep') || name.contains('bicep') || 
    name.contains('extension') && !name.contains('leg') && !name.contains('back') || name.contains('dip') || name.contains('hammer');

  static bool _isCardio(String name) => 
    name.contains('run') || name.contains('jump') || name.contains('cardio') || 
    name.contains('bike') || name.contains('treadmill') || name.contains('elliptical') || name.contains('burpee');
}
