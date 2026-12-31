import '../domain/azkar_repository.dart';

class EmptyAzkarRepository implements AzkarRepository {
  const EmptyAzkarRepository();
  @override
  List<Dhikr> items({required String categoryId}) => const [];

  @override
  List<AzkarCategory> categories() => const [];
}
