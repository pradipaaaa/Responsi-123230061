import '../../util/json_utils.dart';

class MealDetail {
  const MealDetail({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.category,
    required this.area,
    required this.instructions,
    required this.source,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String area;
  final String instructions;
  final String source;

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    return MealDetail(
      id: readString(json, 'idMeal'),
      name: readString(json, 'strMeal'),
      thumbnailUrl: readString(json, 'strMealThumb'),
      category: readString(json, 'strCategory'),
      area: readString(json, 'strArea'),
      instructions: readString(json, 'strInstructions'),
      source: readString(json, 'strSource'),
    );
  }
}
