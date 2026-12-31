class Dhikr {
  const Dhikr({
    required this.id,
    required this.text,
    this.reference,
    this.target,
  });
  final String id;
  final String text;
  final String? reference;
  final int? target;
}

/// باب من أبواب حصن المسلم: مجموعة أذكار بعنوان وعدد.
class AzkarCategory {
  const AzkarCategory({
    required this.id,
    required this.title,
    required this.group,
    required this.count,
  });

  final String id;
  final String title;

  /// 'adhkar' أو 'dua' — يُستخدمان للتبويب.
  final String group;
  final int count;

  bool get isDua => group == 'dua';

  factory AzkarCategory.fromJson(Map<String, dynamic> x) => AzkarCategory(
    id: x['id'] as String,
    title: x['title'] as String,
    group: x['group'] as String? ?? 'adhkar',
    count: (x['count'] as num?)?.toInt() ?? 0,
  );
}

abstract interface class AzkarRepository {
  List<Dhikr> items({required String categoryId});

  /// كل الأبواب، بترتيب الكتاب.
  List<AzkarCategory> categories();
}
