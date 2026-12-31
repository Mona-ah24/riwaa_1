import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/azkar_repository.dart';

class BundledAzkarRepository implements AzkarRepository {
  BundledAzkarRepository._(this._data, this._categories);
  final Map<String, List<Dhikr>> _data;
  final List<AzkarCategory> _categories;

  static Future<BundledAzkarRepository> load(AssetBundle bundle) async {
    final data =
        jsonDecode(await bundle.loadString('assets/azkar/azkar.json'))
            as Map<String, dynamic>;
    final categories =
        jsonDecode(await bundle.loadString('assets/azkar/categories.json'))
            as List<dynamic>;
    return BundledAzkarRepository._({
      for (final item in data.entries)
        item.key: List.unmodifiable(
          (item.value as List).map(
            (x) => Dhikr(
              id: x['id'] as String,
              text: x['text'] as String,
              reference: x['reference'] as String,
              target: x['target'] as int?,
            ),
          ),
        ),
    }, [
      for (final item in categories)
        AzkarCategory.fromJson(item as Map<String, dynamic>),
    ]);
  }

  @override
  List<Dhikr> items({required String categoryId}) =>
      _data[categoryId] ?? const [];

  @override
  List<AzkarCategory> categories() => _categories;
}
