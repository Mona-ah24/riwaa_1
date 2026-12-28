import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/azkar_repository.dart';

class BundledAzkarRepository implements AzkarRepository {
  BundledAzkarRepository._(this._data);
  final Map<String, List<Dhikr>> _data;

  static Future<BundledAzkarRepository> load(AssetBundle bundle) async {
    final data =
        jsonDecode(await bundle.loadString('assets/azkar/azkar.json'))
            as Map<String, dynamic>;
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
    });
  }

  @override
  List<Dhikr> items({required String categoryId}) =>
      _data[categoryId] ?? const [];
}
