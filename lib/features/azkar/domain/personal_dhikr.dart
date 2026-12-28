/// ذكر كتبه المستخدم بنفسه، وليس من محتوى المصادر.
class PersonalDhikr {
  const PersonalDhikr({
    required this.id,
    required this.text,
    this.repeatCount,
    this.description = '',
    required this.createdAt,
    required this.updatedAt,
  });
  final String id;
  final String text;

  /// فارغ فقط للنصوص المحفوظة قبل إضافة عدد التكرار.
  final int? repeatCount;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'repeatCount': repeatCount,
    'description': description,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory PersonalDhikr.fromJson(Map<String, dynamic> x) => PersonalDhikr(
    id: x['id'] as String,
    text: x['text'] as String,
    repeatCount: x['repeatCount'] as int?,
    description: x['description'] as String? ?? '',
    createdAt: DateTime.parse(x['createdAt'] as String),
    updatedAt: DateTime.parse(x['updatedAt'] as String),
  );
}
