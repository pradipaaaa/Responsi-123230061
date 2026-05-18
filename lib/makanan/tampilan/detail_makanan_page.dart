import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../favorit/data/makanan_favorit.dart';
import '../../favorit/data/penyimpanan_favorit.dart';
import '../../widget/gambar_jaringan.dart';
import '../../widget/tampilan_status.dart';
import '../data/makanan_api_service.dart';
import '../model/detail_makanan.dart';

class MealDetailPage extends StatefulWidget {
  const MealDetailPage({required this.mealId, super.key});

  final String mealId;

  @override
  State<MealDetailPage> createState() => _MealDetailPageState();
}

class _MealDetailPageState extends State<MealDetailPage> {
  final _apiService = MealApiService();
  final _favoriteStorage = FavoriteMealStorage();
  late Future<MealDetail> _futureMeal;

  @override
  void initState() {
    super.initState();
    _futureMeal = _apiService.fetchMealDetail(widget.mealId);
  }

  void _reloadDetail() {
    setState(() {
      _futureMeal = _apiService.fetchMealDetail(widget.mealId);
    });
  }

  Future<void> _toggleFavorite(MealDetail meal) async {
    final isFavorite = _favoriteStorage.contains(meal.id);

    if (isFavorite) {
      await _favoriteStorage.remove(meal.id);
      _showMessage('${meal.name} dihapus dari favorit.');
      return;
    }

    await _favoriteStorage.save(FavoriteMeal.fromDetail(meal));
    _showMessage('${meal.name} ditambahkan ke favorit.');
  }

  Future<void> _openSource(String source) async {
    final uri = Uri.tryParse(source);

    if (uri == null || source.isEmpty) {
      _showMessage('Source makanan tidak tersedia.');
      return;
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      _showMessage('Gagal membuka source makanan.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MealDetail>(
      future: _futureMeal,
      builder: (context, snapshot) {
        final meal = snapshot.data;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Makanan'),
            actions: [
              if (meal != null)
                ValueListenableBuilder<Box<FavoriteMeal>>(
                  valueListenable: _favoriteStorage.listenable(),
                  builder: (context, _, _) {
                    final isFavorite = _favoriteStorage.contains(meal.id);

                    return IconButton(
                      tooltip: isFavorite ? 'Hapus favorit' : 'Tambah favorit',
                      onPressed: () => _toggleFavorite(meal),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.redAccent : null,
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingState(message: 'Memuat detail makanan...');
              }

              if (snapshot.hasError) {
                return ErrorState(
                  message: snapshot.error.toString(),
                  onRetry: _reloadDetail,
                );
              }

              if (meal == null) {
                return EmptyState(
                  title: 'Detail kosong',
                  message: 'Data detail makanan tidak ditemukan.',
                  actionLabel: 'Refresh',
                  onAction: _reloadDetail,
                );
              }

              return MealDetailBody(
                meal: meal,
                onOpenSource: () => _openSource(meal.source),
              );
            },
          ),
        );
      },
    );
  }
}

class MealDetailBody extends StatelessWidget {
  const MealDetailBody({
    required this.meal,
    required this.onOpenSource,
    super.key,
  });

  final MealDetail meal;
  final VoidCallback onOpenSource;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: RemoteImage(imageUrl: meal.thumbnailUrl),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          meal.name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Text(
              'Category: ${meal.category}'
            ),

            const SizedBox(height: 5),
            
            Text(
              'Area: ${meal.area}'
            ),
          ],
        ),
        const SizedBox(height: 18),
        _DetailSection(
          title: 'Instructions',
          child: Text(
            meal.instructions.isEmpty
                ? 'Instruksi tidak tersedia.'
                : meal.instructions,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
        const SizedBox(height: 14),
        _DetailSection(
          title: 'Source',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(
                meal.source.isEmpty ? 'Source tidak tersedia.' : meal.source,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: meal.source.isEmpty ? null : onOpenSource,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Buka Website Source'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
