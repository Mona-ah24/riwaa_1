/// قارئ من قائمة المصدر. المعرّف هو معرّف مصدر Quran.com.
class Reciter {
  const Reciter({required this.id, required this.name, this.style});

  final int id;
  final String name;
  final String? style;

  /// نمط التلاوة بالعربي كما يظهر بجانب الاسم.
  String get styleLabel => switch (style) {
    'Murattal' || 'مرتل' => 'مرتّلة',
    'Mujawwad' || 'مجود' => 'مجوّدة',
    'Muallim' || 'معلم' => 'معلم',
    null => 'تلاوة',
    _ => 'تلاوة',
  };

  String get initial => name.isEmpty ? 'ق' : name.substring(0, 1);
}
