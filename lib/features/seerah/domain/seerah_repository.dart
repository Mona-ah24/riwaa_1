import 'seerah.dart';

abstract interface class SeerahRepository {
  Future<List<SeerahCategory>> categories();
  Future<SeerahCategory?> category(String id);
  Future<SeerahEvent?> event(String id);
  Future<SeerahResults> search(String query);
  Future<List<SeerahReferenceCategory>> library();
  Future<SeerahBook?> book(String id);
  Future<String> version();
}
