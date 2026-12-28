import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/city.dart';

Future<List<City>> loadCities(AssetBundle bundle) async {
  final data =
      jsonDecode(await bundle.loadString('assets/data/cities.json')) as List;
  return List.unmodifiable(
    data.map((x) => City.fromJson(x as Map<String, dynamic>)),
  );
}
