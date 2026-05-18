import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/meal_responsi_app.dart';
import 'favorit/data/makanan_favorit.dart';
import 'favorit/data/penyimpanan_favorit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(FavoriteMeal.adapterTypeId)) {
    Hive.registerAdapter(FavoriteMealAdapter());
  }
  await Hive.openBox<FavoriteMeal>(FavoriteMealStorage.boxName);

  runApp(const MealResponsiApp());
}
