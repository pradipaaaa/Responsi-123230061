import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/detail_makanan.dart';
import '../model/summary_makanan.dart';

class MealApiService {
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static final Map<String, List<MealSummary>> _categoryCache = {};
  static final Map<String, MealDetail> _detailCache = {};

  Future<List<MealSummary>> fetchMealsByCategory(
    String category, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _categoryCache.containsKey(category)) {
      return _categoryCache[category]!;
    }

    final uri = Uri.parse(
      '$_baseUrl/filter.php?c=${Uri.encodeQueryComponent(category)}',
    );
    final data = await _getJson(uri);
    final mealsJson = data['meals'];

    if (mealsJson == null) return const [];
    if (mealsJson is! List) {
      throw const FormatException('Format daftar makanan tidak sesuai.');
    }

    final summaries = mealsJson
        .whereType<Map<String, dynamic>>()
        .map((json) => MealSummary.fromCategoryJson(json, category: category))
        .toList();

    final mealsWithCountry = await Future.wait(
      summaries.map(_attachCountryFromDetail),
    );
    _categoryCache[category] = mealsWithCountry;

    return mealsWithCountry;
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    if (_detailCache.containsKey(id)) return _detailCache[id]!;

    final uri = Uri.parse(
      '$_baseUrl/lookup.php?i=${Uri.encodeQueryComponent(id)}',
    );
    final data = await _getJson(uri);
    final mealsJson = data['meals'];

    if (mealsJson is! List || mealsJson.isEmpty) {
      throw const FormatException('Detail makanan tidak ditemukan.');
    }

    final firstMeal = mealsJson.first;
    if (firstMeal is! Map<String, dynamic>) {
      throw const FormatException('Format detail makanan tidak sesuai.');
    }

    final detail = MealDetail.fromJson(firstMeal);
    _detailCache[id] = detail;

    return detail;
  }

  Future<MealSummary> _attachCountryFromDetail(MealSummary meal) async {
    try {
      final detail = await fetchMealDetail(meal.id);
      return meal.copyWith(
        category: detail.category.isEmpty ? meal.category : detail.category,
        country: detail.area,
      );
    } catch (_) {
      return meal;
    }
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    late http.Response response;

    try {
      response = await http.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception('Koneksi ke MealDB terlalu lama.');
    } catch (_) {
      throw Exception('Tidak dapat menghubungi MealDB.');
    }

    if (response.statusCode != 200) {
      throw Exception('MealDB memberi status HTTP ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons API bukan object JSON.');
    }

    return decoded;
  }
}
