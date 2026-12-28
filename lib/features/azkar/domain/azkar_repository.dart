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

abstract interface class AzkarRepository {
  List<Dhikr> items({required String categoryId});
}
