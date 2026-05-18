import 'package:hive/hive.dart';

import '../../makanan/model/detail_makanan.dart';
import '../../makanan/model/summary_makanan.dart';

class FavoriteMeal {
  const FavoriteMeal({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.category,
    required this.area,
    required this.source,
  });

  static const adapterTypeId = 1;

  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String area;
  final String source;

  factory FavoriteMeal.fromSummary(MealSummary meal) {
    return FavoriteMeal(
      id: meal.id,
      name: meal.name,
      thumbnailUrl: meal.thumbnailUrl,
      category: meal.category,
      area: meal.country,
      source: '',
    );
  }

  factory FavoriteMeal.fromDetail(MealDetail meal) {
    return FavoriteMeal(
      id: meal.id,
      name: meal.name,
      thumbnailUrl: meal.thumbnailUrl,
      category: meal.category,
      area: meal.area,
      source: meal.source,
    );
  }

  MealSummary toSummary() {
    return MealSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category,
      country: area,
    );
  }
}

class FavoriteMealAdapter extends TypeAdapter<FavoriteMeal> {
  @override
  int get typeId => FavoriteMeal.adapterTypeId;

  @override
  FavoriteMeal read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};

    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return FavoriteMeal(
      id: fields[0] as String? ?? '',
      name: fields[1] as String? ?? '',
      thumbnailUrl: fields[2] as String? ?? '',
      category: fields[3] as String? ?? '',
      area: fields[4] as String? ?? '',
      source: fields[5] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteMeal obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.thumbnailUrl)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.area)
      ..writeByte(5)
      ..write(obj.source);
  }
}
