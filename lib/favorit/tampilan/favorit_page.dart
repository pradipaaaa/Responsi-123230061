import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../makanan/tampilan/detail_makanan_page.dart';
import '../../makanan/widget/card_makanan.dart';
import '../../widget/tampilan_status.dart';
import '../data/makanan_favorit.dart';
import '../data/penyimpanan_favorit.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = FavoriteMealStorage();

    return ValueListenableBuilder<Box<FavoriteMeal>>(
      valueListenable: storage.listenable(),
      builder: (context, _, _) {
        final favorites = storage.getAll();

        if (favorites.isEmpty) {
          return const EmptyState(
            title: 'Belum ada favorit',
            message: 'Makanan yang diberi tanda favorit akan muncul di sini.',
            icon: Icons.favorite_border,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(14),
          itemCount: favorites.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final favorite = favorites[index];

            return MealCard(
              meal: favorite.toSummary(),
              isFavorite: true,
              onFavoritePressed: () async {
                await storage.remove(favorite.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${favorite.name} dihapus dari favorit.'),
                  ),
                );
              },
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MealDetailPage(mealId: favorite.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
