import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../domain/nutrition_models.dart';

final nutritionEntriesProvider =
    NotifierProvider<NutritionEntriesController, List<NutritionEntry>>(
      NutritionEntriesController.new,
    );

class NutritionEntriesController extends Notifier<List<NutritionEntry>> {
  static const _key = 'eureka.nutrition.entries';
  final _uuid = const Uuid();

  @override
  List<NutritionEntry> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getStringList(_key) ?? const [];
    state = raw
        .map(
          (item) =>
              NutritionEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> add(FoodItem food, String meal) async {
    final entry = NutritionEntry(id: _uuid.v4(), meal: meal, food: food);
    state = [entry, ...state];
    await _save();
  }

  Future<void> remove(String id) async {
    state = state.where((entry) => entry.id != id).toList();
    await _save();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _key,
      state.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }
}

class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  List<FoodItem> _results = const [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = ref.watch(nutritionEntriesProvider);
    final calories = entries.fold<double>(
      0,
      (total, entry) => total + entry.food.calories,
    );
    final protein = entries.fold<double>(
      0,
      (total, entry) => total + entry.food.protein,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition'),
        leading: IconButton(
          tooltip: 'Back to Today',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Today’s nutrition', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: AppStatTile(
                    label: 'Calories',
                    value: calories.toStringAsFixed(0),
                    detail: 'of 2,200 kcal',
                    icon: Icons.local_fire_department,
                  ),
                ),
                Expanded(
                  child: AppStatTile(
                    label: 'Protein',
                    value: '${protein.toStringAsFixed(0)} g',
                    detail: 'logged',
                    icon: Icons.fitness_center,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              labelText: 'Search food',
              prefixIcon: Icon(Icons.search),
              suffixIcon: Icon(Icons.qr_code_scanner),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          if (_isSearching) const LinearProgressIndicator(),
          for (final food in _results) ...[
            AppCard(
              onTap: () => _addFood(food),
              padding: const EdgeInsets.all(AppSpacing.x2),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(food.name, style: theme.textTheme.titleMedium),
                        Text(
                          '${food.calories.toStringAsFixed(0)} kcal · '
                          '${food.protein.toStringAsFixed(0)} g protein',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.add),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x1),
          ],
          const SizedBox(height: AppSpacing.x2),
          Text('Food log', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.x1),
          if (entries.isEmpty)
            const AppEmptyState(
              icon: Icons.restaurant,
              title: 'No food logged',
              message: 'Search a food or add a saved meal.',
            ),
          for (final entry in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(entry.food.name),
              subtitle: Text(
                '${entry.meal} · ${entry.food.calories.toStringAsFixed(0)} kcal',
              ),
              trailing: IconButton(
                tooltip: 'Remove',
                onPressed: () => ref
                    .read(nutritionEntriesProvider.notifier)
                    .remove(entry.id),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          const SizedBox(height: AppSpacing.x2),
          Text(
            'Calorie targets are general guidance, not medical advice. '
            'Very low targets can be unsafe.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
        'search_terms': query,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '8',
      });
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final products = data['products'] as List<dynamic>? ?? const [];
        setState(() {
          _results = [
            for (final product in products)
              if (product is Map<String, dynamic>) _foodFromProduct(product),
          ];
        });
      } else {
        setState(() => _results = _mockResults(query));
      }
    } catch (_) {
      setState(() => _results = _mockResults(query));
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  FoodItem _foodFromProduct(Map<String, dynamic> product) {
    final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};
    double value(String key) =>
        (nutriments[key] is num) ? (nutriments[key] as num).toDouble() : 0;
    return FoodItem(
      id: (product['_id'] ?? product['code'] ?? const Uuid().v4()).toString(),
      name: (product['product_name'] as String?)?.trim().isNotEmpty == true
          ? product['product_name'] as String
          : 'Unnamed food',
      calories: value('energy-kcal_100g'),
      protein: value('proteins_100g'),
      carbs: value('carbohydrates_100g'),
      fat: value('fat_100g'),
    );
  }

  List<FoodItem> _mockResults(String query) => [
    FoodItem(
      id: 'mock-${query.hashCode}',
      name: '$query · sample',
      calories: 220,
      protein: 24,
      carbs: 12,
      fat: 8,
    ),
  ];

  Future<void> _addFood(FoodItem food) async {
    await ref.read(nutritionEntriesProvider.notifier).add(food, 'Meal');
  }
}
