import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../favorit/data/makanan_favorit.dart';
import '../../favorit/data/penyimpanan_favorit.dart';
import '../../widget/tampilan_status.dart';
import '../data/makanan_api_service.dart';
import '../model/summary_makanan.dart';
import '../widget/card_makanan.dart';
import '../widget/kategori.dart';
import 'detail_makanan_page.dart';

const _kategoriMakanan = ['Beef', 'Chicken', 'Pork'];

class MealListPage extends StatefulWidget {
  const MealListPage({required this.username, super.key});

  final String username;

  @override
  State<MealListPage> createState() => _MealListPageState();
}

class _MealListPageState extends State<MealListPage> {
  final _apiService = MealApiService();
  final _favoriteStorage = FavoriteMealStorage();
  late String _selectedCategory;
  late Future<List<MealSummary>> _futureMeals;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _kategoriMakanan.first;
    _futureMeals = _apiService.fetchMealsByCategory(_selectedCategory);
  }

  void _selectCategory(String category) {
    if (category == _selectedCategory) return;

    setState(() {
      _selectedCategory = category;
      _futureMeals = _apiService.fetchMealsByCategory(category);
    });
  }

  Future<void> _refreshMeals() async {
    setState(() {
      _futureMeals = _apiService.fetchMealsByCategory(
        _selectedCategory,
        forceRefresh: true,
      );
    });
    await _futureMeals;
  }

  Future<void> _toggleFavorite(MealSummary meal) async {
    final isFavorite = _favoriteStorage.contains(meal.id);

    if (isFavorite) {
      await _favoriteStorage.remove(meal.id);
      _showMessage('${meal.name} dihapus dari favorit.');
      return;
    }

    await _favoriteStorage.save(FavoriteMeal.fromSummary(meal));
    _showMessage('${meal.name} ditambahkan ke favorit.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar makanan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Login sebagai ${widget.username}. Pilih kategori Beef, Chicken, atau Pork.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 14),
              CategorySelector(
                categories: _kategoriMakanan,
                selectedCategory: _selectedCategory,
                onSelected: _selectCategory,
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<MealSummary>>(
            future: _futureMeals,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingState(message: 'Memuat daftar makanan...');
              }

              if (snapshot.hasError) {
                return ErrorState(
                  message: snapshot.error.toString(),
                  onRetry: _refreshMeals,
                );
              }

              final meals = snapshot.data ?? const <MealSummary>[];
              if (meals.isEmpty) {
                return EmptyState(
                  title: 'Data kosong',
                  message:
                      'Tidak ada makanan untuk kategori $_selectedCategory.',
                  actionLabel: 'Refresh',
                  onAction: _refreshMeals,
                );
              }

              return ValueListenableBuilder<Box<FavoriteMeal>>(
                valueListenable: _favoriteStorage.listenable(),
                builder: (context, _, _) {
                  return RefreshIndicator(
                    onRefresh: _refreshMeals,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 18),
                      itemCount: meals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final meal = meals[index];

                        return MealCard(
                          meal: meal,
                          isFavorite: _favoriteStorage.contains(meal.id),
                          onFavoritePressed: () => _toggleFavorite(meal),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MealDetailPage(mealId: meal.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
