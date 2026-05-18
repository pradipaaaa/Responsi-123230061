import '../../util/json_utils.dart';

class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.category,
    required this.country,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String country;

  factory MealSummary.fromCategoryJson(
    Map<String, dynamic> json, {
    required String category,
  }) {
    return MealSummary(
      id: readString(json, 'idMeal'),
      name: readString(json, 'strMeal'),
      thumbnailUrl: readString(json, 'strMealThumb'),
      category: category,
      country: readString(json, 'strCountry'),
    );
  }

  MealSummary copyWith({String? category, String? country}) {
    return MealSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category ?? this.category,
      country: country ?? this.country,
    );
  }
}
