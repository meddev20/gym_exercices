import os
import json

# Paths
json_path = 'assets/data/exercises_ar.json'
media_dir = 'gym_media'

# Translations and Logic (Ported from Dart)
translations = {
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
    'overhead': 'فوق الرأس'
}

def generate_arabic_name(file_name):
    name = file_name.replace('.mp4', '').replace('_', ' ')
    arabic_name = name
    
    # Sort keys by length descending to ensure specific terms are replaced before generic ones
    sorted_items = sorted(translations.items(), key=lambda x: len(x[0]), reverse=True)
    
    for key, value in sorted_items:
        if key in name:
            arabic_name = arabic_name.replace(key, value)
    
    english_name = ' '.join([word.capitalize() for word in name.split()])
    return f"{arabic_name} ({english_name})"

def generate_instructions(file_name):
    if 'press' in file_name:
        return [
            'ادفع الوزن بعيداً عن جسمك بتركيز.',
            'عد ببطء لوضع البداية.',
            'تأكد من ثبات قدميك على الأرض.'
        ]
    elif 'row' in file_name or 'pull' in file_name:
        return [
            'اسحب الوزن تجاه جسمك.',
            'ضم لوحي الكتف في الخلف عند السحب.',
            'حافظ على استقامة ظهرك طوال الحركة.'
        ]
    elif 'squat' in file_name or 'lunge' in file_name:
        return [
            'انزل بمؤخرتك للأسفل والخلف.',
            'حافظ على استقامة ظهرك وصدرك للأعلى.',
            'ادفع بكعبي قدميك للوقوف.'
        ]
    elif 'curl' in file_name:
        return [
            'اثنِ ذراعيك لرفع الوزن.',
            'انزله ببطء وتحكم.',
            'لا تحرك مرفقيك للأمام أو الخلف.'
        ]
    elif 'extension' in file_name:
        return [
            'مد ذراعيك أو رجليك بالكامل ضد المقاومة.',
            'عد ببطء لوضع البداية.',
            'حافظ على الثبات.'
        ]
    elif 'raise' in file_name:
        return [
            'ارفع الوزن ببطء وتحكم حتى مستوى الكتف.',
            'انزل ببطء للبداية.',
            'لا تستخدم قوة الدفع من الظهر.'
        ]
    elif 'ab' in file_name or 'crunch' in file_name:
        return [
            'استخدم عضلات بطنك لرفع جسمك.',
            'لا تسحب رقبتك بيدك.',
            'تنفس بانتظام.'
        ]
    return [
        'اتبع الحركة الموضحة في الفيديو بدقة.',
        'حافظ على تحكم كامل في الوزن طوال التمرين.'
    ]

def generate_advice(file_name):
    if 'dumbbell' in file_name:
        return ['تأكد من توازن الدمبلز في كلتا اليدين.']
    elif 'barbell' in file_name:
        return ['حافظ على توازن البار ولا تمِل لجهة واحدة.']
    elif 'cable' in file_name:
        return ['حافظ على توتر الكابل طوال الحركة.']
    return ['ركز على العضلة المستهدفة.', 'توقف إذا شعرت بألم غير طبيعي.']

# Main Logic
try:
    with open(json_path, 'r', encoding='utf-8') as f:
        data = json.load(f)
except FileNotFoundError:
    print("JSON file not found!")
    exit(1)

# Get all mp4 files
video_files = [f for f in os.listdir(media_dir) if f.endswith('.mp4')]
print(f"Found {len(video_files)} video files.")

updated_count = 0
for video in video_files:
    if video not in data:
        # print(f"Adding missing: {video}")
        data[video] = {
            'name': generate_arabic_name(video),
            'instructions': generate_instructions(video),
            'advice': generate_advice(video)
        }
        updated_count += 1

if updated_count > 0:
    # Sort keys
    sorted_data = dict(sorted(data.items()))
    
    with open(json_path, 'w', encoding='utf-8') as f:
        json.dump(sorted_data, f, ensure_ascii=False, indent=2)
    print(f"Updated {updated_count} exercises.")
else:
    print("No new exercises to add.")
