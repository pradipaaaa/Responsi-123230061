import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'makanan_favorit.dart';

class FavoriteMealStorage {
  static const boxName = 'favorite_meals';

  Box<FavoriteMeal> get _box => Hive.box<FavoriteMeal>(boxName);

  ValueListenable<Box<FavoriteMeal>> listenable() {
    return _box.listenable();
  }

  List<FavoriteMeal> getAll() {
    return _box.values.toList();
  }

  bool contains(String id) {
    return _box.containsKey(id);
  }

  Future<void> save(FavoriteMeal meal) async {
    await _box.put(meal.id, meal);
  }

  Future<void> remove(String id) async {
    await _box.delete(id);
  }
}
